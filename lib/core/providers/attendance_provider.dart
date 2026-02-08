import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notestack/core/models/attendance.dart';
import 'package:notestack/core/models/erp_models.dart';
import 'package:notestack/shared/services/erp_api_service.dart';
import 'package:notestack/shared/services/erp_storage_service.dart';

// Attendance provider that fetches from ERP
final attendanceProvider = StateNotifierProvider<AttendanceNotifier, AsyncValue<OverallAttendance>>((ref) {
  final apiService = ref.watch(erpApiServiceProvider);
  return AttendanceNotifier(apiService, ref);
});

class AttendanceNotifier extends StateNotifier<AsyncValue<OverallAttendance>> {
  final ErpApiService _apiService;
  final Ref _ref;
  ErpUser? _currentUser;
  bool _hasAttendanceData = false;

  AttendanceNotifier(this._apiService, this._ref) 
      : super(const AsyncValue.loading()) {
    _initializeAndLoad();
  }

  bool get hasAttendanceData => _hasAttendanceData;
  ErpUser? get currentUser => _currentUser;

  Future<void> _initializeAndLoad() async {
    try {
      final storageService = await _ref.read(erpStorageServiceProvider.future);
      
      // Check if user is already logged in
      final credentials = await storageService.getCredentials();
      final userProfile = await storageService.getUserProfile();

      if (credentials != null && userProfile != null && credentials.bearerToken != null) {
        // Restore session
        _apiService.setAuthTokens(
          bearerToken: credentials.bearerToken!,
          userId: credentials.userId!,
          xToken: credentials.xToken,
          sessionId: credentials.sessionId,
          contextId: credentials.contextId,
        );
        _currentUser = userProfile;
        print('═══════════════════════════════════════════');
        print('🔄 SESSION RESTORED from storage');
        print('   User: ${_currentUser!.fullName}');
        print('   Batch/Section: ${_currentUser!.sectionName ?? "NULL"}');
        print('   Semester: ${_currentUser!.semester ?? "NULL"}');
        print('   Subjects: ${_currentUser!.subjects?.length ?? "NULL"}');
        print('═══════════════════════════════════════════');
        await loadAttendance();
      } else {
        // No saved session, show empty state
        print('ℹ️ No saved session found');
        state = AsyncValue.data(OverallAttendance.fromSubjects([]));
      }
    } catch (e, stack) {
      state = AsyncValue.error('Failed to initialize: $e', stack);
    }
  }

  Future<void> loadAttendance() async {
    if (!_apiService.isAuthenticated) {
      state = AsyncValue.data(OverallAttendance.fromSubjects([]));
      return;
    }

    state = const AsyncValue.loading();
    
    try {
      final userId = _apiService.userId!;
      
      // Fetch attendance from ERP
      final result = await _apiService.getOverallAttendance(userId);
      
      if (result['success'] == true) {
        _hasAttendanceData = result['hasAttendanceData'] ?? false;
        
        if (_hasAttendanceData && result['attendance'] != null) {
          // Parse actual attendance data
          final attendanceData = result['attendance'];
          final subjects = _parseAttendanceData(attendanceData);
          
          if (subjects.isNotEmpty) {
            final overall = OverallAttendance.fromSubjects(subjects);
            state = AsyncValue.data(overall);
          } else {
            // No subjects found
            state = AsyncValue.data(OverallAttendance.fromSubjects([]));
          }
        } else {
          // Attendance data not uploaded by teachers yet
          state = AsyncValue.data(OverallAttendance.fromSubjects([]));
        }
      } else {
        // Error fetching attendance
        state = AsyncValue.error(
          result['error'] ?? 'Failed to fetch attendance',
          StackTrace.current,
        );
      }
    } catch (e, stack) {
      state = AsyncValue.error('Error loading attendance: $e', stack);
    }
  }

  List<SubjectAttendance> _parseAttendanceData(dynamic attendanceData) {
    final subjects = <SubjectAttendance>[];
    
    try {
      if (attendanceData is List) {
        for (final item in attendanceData) {
          if (item is Map<String, dynamic>) {
            // Try to parse subject attendance from various possible formats
            final subjectCode = item['subjectCode'] ?? 
                               item['subject_code'] ?? 
                               item['SubjectCode'] ??
                               item['code'] ?? 
                               item['Code'] ??
                               'UNKNOWN';
            final subjectName = item['subjectName'] ?? 
                               item['subject_name'] ?? 
                               item['SubjectName'] ??
                               item['name'] ?? 
                               item['Name'] ??
                               'Unknown Subject';
            final totalClasses = _parseIntSafely(item['totalClasses'] ?? 
                                                 item['total_classes'] ?? 
                                                 item['TotalClasses'] ??
                                                 item['total'] ?? 
                                                 item['Total'] ??
                                                 item['totalLectures'] ??
                                                 item['TotalLectures'] ??
                                                 0);
            final attendedClasses = _parseIntSafely(item['attendedClasses'] ?? 
                                                    item['attended_classes'] ?? 
                                                    item['AttendedClasses'] ??
                                                    item['present'] ?? 
                                                    item['Present'] ??
                                                    item['attendedLectures'] ??
                                                    item['AttendedLectures'] ??
                                                    0);
            
            if (totalClasses > 0 || attendedClasses > 0) {
              subjects.add(SubjectAttendance(
                subjectCode: subjectCode,
                subjectName: subjectName,
                totalClasses: totalClasses,
                attendedClasses: attendedClasses,
              ));
            }
          }
        }
      } else if (attendanceData is Map<String, dynamic>) {
        // Handle if it's a single subject or nested structure
        final subjectsData = attendanceData['subjects'] ?? 
                           attendanceData['Subjects'] ??
                           attendanceData['data'] ?? 
                           attendanceData['Data'] ??
                           attendanceData['subjectAttendance'] ??
                           attendanceData['SubjectAttendance'] ??
                           [attendanceData];
        return _parseAttendanceData(subjectsData);
      }
    } catch (e) {
      print('❌ Failed to parse attendance data: $e');
    }
    
    return subjects;
  }

  int _parseIntSafely(dynamic value) {
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  Future<Map<String, dynamic>> login(String username, String password, {bool rememberMe = false}) async {
    try {
      // Attempt login
      final result = await _apiService.login(username, password);
      
      if (result['success'] == true) {
        final userId = result['userId'];
        final userProfile = result['userProfile'];
        
        // Parse user profile
        if (userProfile != null) {
          print('═══════════════════════════════════════════');
          print('🔐 LOGIN - Creating ErpUser from API response');
          _currentUser = ErpUser.fromJson(userProfile);
          print('═══════════════════════════════════════════');
          
          // Save credentials
          final storageService = await _ref.read(erpStorageServiceProvider.future);
          final credentials = ErpCredentials(
            username: username,
            password: password,
            bearerToken: _apiService.bearerToken,
            xToken: _apiService.xToken,
            sessionId: _apiService.sessionId,
            userId: userId,
            contextId: _apiService.contextId,
            lastLogin: DateTime.now(),
          );
          
          await storageService.saveCredentials(credentials, rememberMe: rememberMe);
          await storageService.saveUserProfile(_currentUser!);
        }
        
        // Load attendance
        await loadAttendance();
        
        // Refresh semester and section with fresh data
        await refreshSemesterAndSection();
        
        return {'success': true, 'user': _currentUser};
      }
      
      return result;
    } catch (e) {
      return {
        'success': false,
        'error': 'Login failed: $e',
      };
    }
  }

  Future<void> logout() async {
    print('═══════════════════════════════════════════');
    print('🔐 LOGOUT - Clearing all local data');
    
    _apiService.logout();
    _currentUser = null;
    _hasAttendanceData = false;
    
    final storageService = await _ref.read(erpStorageServiceProvider.future);
    await storageService.clearAll();
    
    print('✅ All local data cleared');
    print('   Secure storage: Cleared');
    print('   SharedPreferences: Cleared');
    print('   Current user: Nullified');
    print('═══════════════════════════════════════════');
    
    state = AsyncValue.data(OverallAttendance.fromSubjects([]));
  }

  Future<void> refreshAttendance() async {
    await loadAttendance();
  }

  Future<void> refreshSemesterAndSection() async {
    try {
      if (!_apiService.isAuthenticated || _currentUser == null) {
        print('❌ Cannot refresh semester/section: Not authenticated');
        return;
      }

      final userId = _apiService.userId!;
      final result = await _apiService.getLatestSemesterAndSection(userId);

      if (result['success'] == true) {
        // Parse semester safely (API returns it as String)
        int? parsedSemester;
        if (result['semester'] != null) {
          parsedSemester = _parseIntSafely(result['semester']);
        }

        // Update current user with fresh semester and section using copyWith
        _currentUser = _currentUser!.copyWith(
          sectionName: result['sectionName'],
          semester: parsedSemester,
        );

        // Save updated profile
        final storageService = await _ref.read(erpStorageServiceProvider.future);
        await storageService.saveUserProfile(_currentUser!);
        
        print('✅ Semester/Section refreshed successfully');
        print('   New sectionName: ${_currentUser!.sectionName}');
        print('   New semester: ${_currentUser!.semester}');
      } else {
        print('❌ Failed to refresh semester/section: ${result['error']}');
      }
    } catch (e) {
      print('❌ Error refreshing semester/section: $e');
    }
  }
}

// Provider for individual subject attendance
final subjectAttendanceProvider = Provider.family<SubjectAttendance?, String>((ref, subjectCode) {
  final attendance = ref.watch(attendanceProvider);
  return attendance.whenOrNull(
    data: (overall) => overall.subjects.firstWhere(
      (s) => s.subjectCode == subjectCode,
      orElse: () => SubjectAttendance(
        subjectCode: subjectCode,
        subjectName: 'Unknown',
        totalClasses: 0,
        attendedClasses: 0,
      ),
    ),
  );
});
