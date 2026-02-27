import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ErpApiService {
  final Dio _dio;
  static const String baseUrl = 'https://erp.akgec.ac.in';
  
  String? _bearerToken;
  String? _xToken;
  String? _sessionId;
  int? _userId;
  int? _contextId;

  String _redactToken(String? token, {int visible = 4}) {
    if (token == null || token.isEmpty) return 'null';
    if (token.length <= visible) return '*' * token.length;
    return '${token.substring(0, visible)}***';
  }

  // Getters for token access
  String? get bearerToken => _bearerToken;
  String? get xToken => _xToken;
  String? get sessionId => _sessionId;
  int? get contextId => _contextId;

  ErpApiService() : _dio = Dio(BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    headers: {
      'Accept': 'application/json, text/plain, */*',
      'User-Agent': 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36',
    },
  ));

  bool get isAuthenticated => _bearerToken != null && _userId != null;

  /// Login to ERP and get authentication tokens
  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      print('🔐 Attempting login for user: $username');
      
      // Step 1: Get token from /Token endpoint
      final tokenResponse = await _dio.post(
        '/Token',
        data: {
          'grant_type': 'password',
          'username': username,
          'password': password,
        },
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          headers: {
            'Accept': '*/*',
            'X-Requested-With': 'XMLHttpRequest',
          },
        ),
      );

      print('📡 Token response status: ${tokenResponse.statusCode}');

      if (tokenResponse.statusCode == 200) {
        final tokenData = tokenResponse.data;
        print('✅ Token received, parsing data...');
        
        _bearerToken = tokenData['access_token'];
        
        // Parse userId from X-UserId field
        _userId = int.tryParse(tokenData['X-UserId']?.toString() ?? '');
        
        // Extract additional tokens from response
        _xToken = tokenData['X_Token'];
        _sessionId = tokenData['SessionId'];
        _contextId = int.tryParse(tokenData['X-ContextId']?.toString() ?? '194');

        print('👤 User ID: $_userId');
        print('🔑 Bearer Token: ${_redactToken(_bearerToken)}');
        print('🎫 X_Token: ${_redactToken(_xToken)}');
        print('🆔 Session ID: ${_redactToken(_sessionId)}');
        print('📍 Context ID: $_contextId');

        // Step 2: Get user profile to get complete session info
        if (_userId != null) {
          print('📥 Fetching user profile for user ID: $_userId...');
          final userProfile = await getUserProfile(_userId!);
          print('✅ Profile fetched successfully');
          
          return {
            'success': true,
            'userId': _userId,
            'userProfile': userProfile,
          };
        }

        return {
          'success': true,
          'userId': _userId,
        };
      }

      print('❌ Login failed with status: ${tokenResponse.statusCode}');
      return {
        'success': false,
        'error': 'Login failed with status ${tokenResponse.statusCode}',
      };
    } on DioException catch (e) {
      print('❌ DioException during login:');
      print('   Type: ${e.type}');
      print('   Message: ${e.message}');
      print('   Response: ${e.response?.data}');
      print('   Status Code: ${e.response?.statusCode}');
      
      String errorMessage = 'Login failed. Please check your credentials.';
      
      // Check for server errors (5xx)
      if (e.response?.statusCode != null && e.response!.statusCode! >= 500) {
        errorMessage = 'The ERP server is temporarily unavailable. Please try again later.';
      }
      // Check for client errors (4xx)
      else if (e.response?.statusCode != null && e.response!.statusCode! >= 400 && e.response!.statusCode! < 500) {
        errorMessage = 'Invalid username or password. Please check your credentials.';
      }
      // Check for connection errors
      else if (e.type == DioExceptionType.connectionTimeout || 
               e.type == DioExceptionType.receiveTimeout) {
        errorMessage = 'Connection timeout. Please check your internet connection.';
      } else if (e.type == DioExceptionType.connectionError) {
        errorMessage = 'Cannot connect to ERP server. Please check your internet connection.';
      }
      // Fall back to API error message if available
      else if (e.response?.data != null) {
        if (e.response!.data is Map && e.response!.data['error_description'] != null) {
          errorMessage = e.response!.data['error_description'];
        } else if (e.response!.data is Map && e.response!.data['error'] != null) {
          errorMessage = e.response!.data['error'];
        }
      }
      
      return {
        'success': false,
        'error': errorMessage,
      };
    } catch (e, stackTrace) {
      print('❌ Unexpected error during login: $e');
      print('Stack trace: $stackTrace');
      
      return {
        'success': false,
        'error': 'An unexpected error occurred: $e',
      };
    }
  }

  /// Get user profile information (includes subjects)
  Future<Map<String, dynamic>> getUserProfile(int userId) async {
    try {
      final response = await _dio.get(
        '/api/User',
        queryParameters: {
          'Id': userId,
          'val': '0',
          'val1': '0',
          'val2': '0',
          'val3': '0',
        },
        options: Options(
          headers: _buildAuthHeaders(),
        ),
      );

      if (response.statusCode == 200) {
        print('═══════════════════════════════════════');
        print('📡 API RESPONSE - /api/User');
        print('   Name: ${response.data['firstName']} ${response.data['lastName']}');
        print('   API sectionName field: \"${response.data['sectionName'] ?? "NULL"}\"');
        print('   API semester field: \"${response.data['semester'] ?? "NULL"}\"');
        print('   API batchName field: \"${response.data['batchName'] ?? "NULL"}\"');
        print('   API courseName field: \"${response.data['courseName'] ?? "NULL"}\"');
        print('   stuSubjectList: ${response.data['stuSubjectList']?.runtimeType} with ${response.data['stuSubjectList']?.length ?? 0} items');
        print('   normalSubjectsList: ${response.data['normalSubjectsList']?.runtimeType} with ${response.data['normalSubjectsList']?.length ?? 0} items');
        print('═══════════════════════════════════════');
        
        return response.data;
      }

      throw Exception('Failed to fetch user profile');
    } catch (e) {
      print('❌ Error fetching user profile: $e');
      throw Exception('Failed to fetch user profile: $e');
    }
  }

  /// Get student batches/semesters
  Future<List<dynamic>> getBatches(int userId) async {
    try {
      final response = await _dio.get(
        '/api/SubjectAttendance',
        queryParameters: {
          'userFromClient': '0',
          'userId': userId.toString(),
        },
        options: Options(
          headers: _buildAuthHeaders(),
        ),
      );

      if (response.statusCode == 200) {
        return response.data as List<dynamic>;
      }

      return [];
    } catch (e) {
      print('❌ Error fetching batches: $e');
      throw Exception('Failed to fetch batches: $e');
    }
  }

  /// Get attendance for a specific batch
  Future<Map<String, dynamic>> getAttendanceByBatch(int batchId, int userId) async {
    try {
      final response = await _dio.get(
        '/api/StudentAttendance',
        queryParameters: {
          'batchId': batchId.toString(),
          'userId': userId.toString(),
        },
        options: Options(
          headers: _buildAuthHeaders(),
        ),
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data,
        };
      }

      return {
        'success': false,
        'error': 'No attendance data available',
      };
    } catch (e) {
      // Attendance might not be available yet
      return {
        'success': false,
        'error': 'Attendance data not available yet',
        'data': null,
      };
    }
  }

  /// Get detailed subject-wise attendance (present-absent per lecture)
  /// This fetches from: /api/SubjectAttendance/GetPresentAbsentStudent
  Future<Map<String, dynamic>> getDetailedSubjectAttendance(
    int userId, {
    bool isDateWise = false,
    int termId = 0,
    int y = 0,
  }) async {
    try {
      print('📊 Fetching detailed subject attendance for user: $userId');
      print('   URL: /api/SubjectAttendance/GetPresentAbsentStudent');
      print('   Query Params: isDateWise=$isDateWise, termId=$termId, userId=$userId, y=$y');
      
      final response = await _dio.get(
        '/api/SubjectAttendance/GetPresentAbsentStudent',
        queryParameters: {
          'isDateWise': isDateWise,
          'termId': termId,
          'userId': userId,
          'y': y,
        },
        options: Options(
          headers: _buildAuthHeaders(),
        ),
      );

      print('📡 Response Status: ${response.statusCode}');
      print('📦 Response Data Type: ${response.data.runtimeType}');
      
      if (response.statusCode == 200) {
        print('✅ Detailed attendance fetched successfully');
        
        // Log the full response structure
        if (response.data is Map<String, dynamic>) {
          final responseMap = response.data as Map<String, dynamic>;
          print('');
          print('═══════════════════════════════════════════════════');
          print('📋 FULL API RESPONSE STRUCTURE:');
          print('═══════════════════════════════════════════════════');
          print('Top-level keys: ${responseMap.keys.toList()}');
          print('');
          print('🔍 KEY DETAILS:');
          print('  • attendance: ${responseMap['attendance']}');
          print('  • businessDays: ${responseMap['businessDays']}');
          print('  • attendanceData length: ${(responseMap['attendanceData'] as List?)?.length ?? 0}');
          print('  • extraLectures length: ${(responseMap['extraLectures'] as List?)?.length ?? 0}');
          print('  • stdSubAtdDetails exists: ${responseMap['stdSubAtdDetails'] != null}');
          
          if (responseMap['stdSubAtdDetails'] is Map<String, dynamic>) {
            final stdSubAtd = responseMap['stdSubAtdDetails'] as Map<String, dynamic>;
            print('');
            print('📌 stdSubAtdDetails keys: ${stdSubAtd.keys.toList()}');
            print('');
            print('   • subjects (top-level) length: ${(stdSubAtd['subjects'] as List?)?.length ?? 0}');
            if (stdSubAtd['subjects'] != null) {
              final subjects = stdSubAtd['subjects'] as List;
              print('');
              print('   📚 SUBJECT LIST FROM API:');
              for (int i = 0; i < subjects.length; i++) {
                final subj = subjects[i];
                if (subj is Map<String, dynamic>) {
                  print('      [$i] ${subj['name']} (${subj['code']})');
                  print('          - totalLeactures: ${subj['totalLeactures']}');
                  print('          - presentLeactures: ${subj['presentLeactures']}');
                  print('          - absentLeactures: ${subj['absentLeactures']}');
                  print('          - percentageAttendance: ${subj['percentageAttendance']}');
                }
              }
            }
            
            print('');
            print('   • studentSubjectAttendance (nested) length: ${(stdSubAtd['studentSubjectAttendance'] as List?)?.length ?? 0}');
            print('   • overallPercentage: ${stdSubAtd['overallPercentage']}');
            print('   • overallPresent: ${stdSubAtd['overallPresent']}');
            print('   • overallLecture: ${stdSubAtd['overallLecture']}');
          }
          print('═══════════════════════════════════════════════════');
          print('');
        }
        
        return {
          'success': true,
          'data': response.data,
        };
      }

      print('⚠️ Status Code Not 200: ${response.statusCode}');
      return {
        'success': false,
        'error': 'Failed to fetch detailed attendance - Status ${response.statusCode}',
      };
    } on DioException catch (e) {
      print('❌ DioException fetching detailed attendance');
      print('   Type: ${e.type}');
      print('   Message: ${e.message}');
      print('   Status Code: ${e.response?.statusCode}');
      return {
        'success': false,
        'error': 'DioException: ${e.message}',
      };
    } catch (e) {
      print('❌ Error fetching detailed attendance: $e');
      return {
        'success': false,
        'error': 'Failed to fetch detailed attendance: $e',
      };
    }
  }

  /// Get overall attendance summary
  Future<Map<String, dynamic>> getOverallAttendance(int userId) async {
    try {
      // First get batches
      final batches = await getBatches(userId);
      
      if (batches.isEmpty) {
        return {
          'success': false,
          'error': 'No batches found',
        };
      }

      // Get current semester (highest semester number)
      batches.sort((a, b) => (b['semester'] ?? 0).compareTo(a['semester'] ?? 0));
      final currentBatch = batches.first;
      final batchId = currentBatch['batchId'];

      // Get attendance for current batch
      final attendanceResult = await getAttendanceByBatch(batchId, userId);
      
      return {
        'success': true,
        'batchInfo': currentBatch,
        'attendance': attendanceResult['data'],
        'hasAttendanceData': attendanceResult['success'],
      };
    } catch (e) {
      return {
        'success': false,
        'error': 'Failed to fetch attendance: $e',
      };
    }
  }

  /// Set authentication tokens manually (for session restoration)
  void setAuthTokens({
    required String bearerToken,
    required int userId,
    String? xToken,
    String? sessionId,
    int? contextId,
  }) {
    _bearerToken = bearerToken;
    _userId = userId;
    _xToken = xToken;
    _sessionId = sessionId;
    _contextId = contextId ?? 194;
  }

  /// Clear authentication
  void logout() {
    _bearerToken = null;
    _xToken = null;
    _sessionId = null;
    _userId = null;
    _contextId = null;
  }

  /// Build authentication headers
  Map<String, dynamic> _buildAuthHeaders() {
    final headers = <String, dynamic>{};
    
    if (_bearerToken != null) {
      headers['Authorization'] = 'Bearer $_bearerToken';
    }
    if (_xToken != null) {
      headers['X_Token'] = _xToken;
    }
    if (_sessionId != null) {
      headers['SessionId'] = _sessionId;
    }
    if (_userId != null) {
      headers['X-UserId'] = _userId.toString();
    }
    if (_contextId != null) {
      headers['X-ContextId'] = _contextId.toString();
    }
    
    headers['X-WB'] = '1';
    headers['X-RX'] = '1';
    
    return headers;
  }

  /// Get current user ID
  int? get userId => _userId;

  /// Get fresh semester and section data for the user
  /// Uses the endpoint: /api/User/GetByUserId/{userId}?y=0
  Future<Map<String, dynamic>> getLatestSemesterAndSection(int userId) async {
    try {
      final response = await _dio.get(
        '/api/User/GetByUserId/$userId',
        queryParameters: {
          'y': '0',
        },
        options: Options(
          headers: _buildAuthHeaders(),
        ),
      );

      if (response.statusCode == 200) {
        print('═══════════════════════════════════════');
        print('📡 FRESH DATA - /api/User/GetByUserId');
        print('   Name: ${response.data['firstName']} ${response.data['lastName']}');
        print('   sectionName: \"${response.data['sectionName'] ?? "NULL"}\"');
        print('   semester: \"${response.data['semester'] ?? "NULL"}\"');
        print('═══════════════════════════════════════');
        
        return {
          'success': true,
          'sectionName': response.data['sectionName'],
          'semester': response.data['semester'],
          'data': response.data,
        };
      }

      return {
        'success': false,
        'error': 'Failed to fetch latest semester/section',
      };
    } catch (e) {
      print('❌ Error fetching latest semester/section: $e');
      return {
        'success': false,
        'error': 'Failed to fetch latest semester/section: $e',
      };
    }
  }
}

// Provider for ERP API service
final erpApiServiceProvider = Provider<ErpApiService>((ref) {
  return ErpApiService();
});
