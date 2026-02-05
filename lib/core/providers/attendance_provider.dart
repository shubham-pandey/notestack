import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notestack/core/models/attendance.dart';

// Mock data for now - later this can be connected to Supabase
final attendanceProvider = StateNotifierProvider<AttendanceNotifier, AsyncValue<OverallAttendance>>((ref) {
  return AttendanceNotifier();
});

class AttendanceNotifier extends StateNotifier<AsyncValue<OverallAttendance>> {
  AttendanceNotifier() : super(const AsyncValue.loading()) {
    loadAttendance();
  }

  Future<void> loadAttendance() async {
    state = const AsyncValue.loading();
    
    try {
      // Simulate API call delay
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Mock data showing all color ranges - replace with actual Supabase call
      // Green (≥90%), Blue (75-89%), Yellow (60-74%), Red (<60%)
      final subjects = [
        SubjectAttendance(
          subjectCode: 'CS101',
          subjectName: 'Data Structures',
          totalClasses: 50,
          attendedClasses: 48, // 96.0% - GREEN
        ),
        SubjectAttendance(
          subjectCode: 'CS102',
          subjectName: 'Operating Systems',
          totalClasses: 45,
          attendedClasses: 38, // 84.4% - BLUE
        ),
        SubjectAttendance(
          subjectCode: 'CS103',
          subjectName: 'Database Management',
          totalClasses: 40,
          attendedClasses: 27, // 67.5% - YELLOW
        ),
        SubjectAttendance(
          subjectCode: 'CS104',
          subjectName: 'Computer Networks',
          totalClasses: 42,
          attendedClasses: 23, // 54.8% - RED
        ),
        SubjectAttendance(
          subjectCode: 'CS105',
          subjectName: 'Software Engineering',
          totalClasses: 35,
          attendedClasses: 27, // 77.1% - BLUE
        ),
      ];
      
      final overall = OverallAttendance.fromSubjects(subjects);
      state = AsyncValue.data(overall);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> refreshAttendance() async {
    await loadAttendance();
  }

  Future<void> markAttendance({
    required String subjectCode,
    required bool isPresent,
  }) async {
    // This would update attendance in Supabase
    // For now, just refresh
    await loadAttendance();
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
