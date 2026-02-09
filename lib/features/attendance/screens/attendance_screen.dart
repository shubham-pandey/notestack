import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notestack/core/providers/attendance_provider.dart';
import 'package:notestack/core/models/attendance.dart';
import 'package:notestack/core/models/attendance_response.dart';
import 'package:notestack/features/attendance/screens/subject_attendance_detail_screen.dart';
import 'package:notestack/features/attendance/screens/erp_login_screen.dart';

// Provider to manage expanded subject ID
final expandedSubjectProvider = StateProvider<String?>((ref) => null);

class AttendanceScreen extends ConsumerWidget {
  const AttendanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attendanceAsync = ref.watch(attendanceProvider);
    final attendanceNotifier = ref.read(attendanceProvider.notifier);
    final detailedAttendance = ref.watch(detailedAttendanceProvider);
    final expandedSubjectId = ref.watch(expandedSubjectProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text('Attendance'),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (attendanceNotifier.currentUser != null)
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Logout'),
                    content: const Text('Are you sure you want to logout?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Logout'),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await attendanceNotifier.logout();
                }
              },
            ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              attendanceNotifier.refreshAttendance();
            },
          ),
        ],
      ),
      body: attendanceAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  attendanceNotifier.refreshAttendance();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (overall) {
          // Get fresh current user value inside data callback
          final currentUser = attendanceNotifier.currentUser;
          
          print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
          print('🖥️  UI DISPLAY DATA:');
          print('   User: ${currentUser?.fullName ?? "NULL"}');
          print('   Batch/Section showing: "${currentUser?.sectionName ?? "NULL"}"');
          print('   Semester showing: ${currentUser?.semester ?? "NULL"}');
          print('   BatchName: ${currentUser?.batchName ?? "NULL"}');
          print('   Subjects available: ${currentUser?.subjects?.length ?? "NULL"}');
          print('   Attendance subjects: ${overall.subjects.length}');
          print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
          
          // Check if user is not logged in
          if (currentUser == null) {
            return _buildLoginPrompt(context, ref);
          }
          
          // Check if we have NO data from either source
          final hasOverallAttendance = overall.subjects.isNotEmpty;
          final isDetailedLoading = detailedAttendance.isLoading;
          final hasDetailedData = detailedAttendance.whenOrNull(
            data: (attendance) => attendance?.stdSubAtdDetails?.subjects.isNotEmpty ?? false,
          ) ?? false;
          
          // Only show no data message if both sources have no data AND detailed is not loading
          if (!hasOverallAttendance && !hasDetailedData && !isDetailedLoading) {
            print('   ℹ️ No attendance data from any source - showing empty state');
            return _buildNoAttendanceState(context, ref, currentUser);
          }
          
          print('   ✅ Showing attendance data');
          // Show attendance data
          return RefreshIndicator(
            onRefresh: () => attendanceNotifier.refreshAttendance(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Show detailed attendance FIRST (if available)
                detailedAttendance.when(
                  data: (attendance) {
                    if (attendance == null ||
                        attendance.stdSubAtdDetails == null ||
                        attendance.stdSubAtdDetails!.subjects.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.blue.shade400, Colors.blue.shade600],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const Text(
                                'Overall Attendance',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 24),
                              // Circular progress indicator
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 140,
                                    height: 140,
                                    child: CircularProgressIndicator(
                                      value: attendance.stdSubAtdDetails!.overallPercentage / 100,
                                      strokeWidth: 10,
                                      backgroundColor: Colors.white.withOpacity(0.3),
                                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  ),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${attendance.stdSubAtdDetails!.overallPercentage.toStringAsFixed(1)}%',
                                        style: const TextStyle(
                                          fontSize: 42,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${attendance.stdSubAtdDetails!.overallPresent.toInt()}/${attendance.stdSubAtdDetails!.overallLecture.toInt()}',
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: Colors.white.withOpacity(0.9),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              // Required classes info
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                                ),
                                child: attendance.stdSubAtdDetails!.overallPercentage >= 75
                                    ? Row(
                                        children: [
                                          Icon(Icons.check_circle, color: Colors.white, size: 20),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Maintaining 75%',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.white.withOpacity(0.9),
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  'Can skip ${_calculateSkippableClasses(attendance.stdSubAtdDetails!.overallLecture.toInt(), attendance.stdSubAtdDetails!.overallPresent.toInt())} classes',
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      )
                                    : Row(
                                        children: [
                                          Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'To reach 75%',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.white.withOpacity(0.9),
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  'Attend ${_calculateRequiredClasses(attendance.stdSubAtdDetails!.overallLecture.toInt(), attendance.stdSubAtdDetails!.overallPresent.toInt())} more classes',
                                                  style: const TextStyle(
                                                    fontSize: 14,
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        ...attendance.stdSubAtdDetails!.subjects
                            .map((subject) => _buildDetailedSubjectCard(
                                  context: context,
                                  subject: subject,
                                  attendanceRecords: attendance.attendanceData,
                                  extraLectureRecords: attendance.extraLectures,
                                  isExpanded: expandedSubjectId == subject.code,
                                  onTap: () {
                                    ref.read(expandedSubjectProvider.notifier).state = 
                                      expandedSubjectId == subject.code ? null : subject.code;
                                  },
                                )),
                        const SizedBox(height: 24),
                      ],
                    );
                  },
                  loading: () => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader('📊 ERP Subject-wise Attendance'),
                      const SizedBox(height: 12),
                      const Center(child: CircularProgressIndicator()),
                      const SizedBox(height: 24),
                    ],
                  ),
                  error: (error, stack) => const SizedBox.shrink(),
                ),
                
                // Show overall attendance card if available
                if (hasOverallAttendance) ...[
                  _buildOverallAttendanceCard(context, overall),
                  const SizedBox(height: 24),
                  _buildSectionHeader('Subject-wise Attendance'),
                  const SizedBox(height: 12),
                  ...overall.subjects.map((subject) => _buildSubjectCard(
                    context,
                    subject,
                  )),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoginPrompt(BuildContext context, WidgetRef ref) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person_outline,
                size: 60,
                color: Colors.blue.shade700,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Not Logged In',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Login with your AKGEC ERP credentials to view your attendance.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ErpLoginScreen(),
                    ),
                  );
                  if (result == true) {
                    // Login successful, data will refresh automatically
                  }
                },
                icon: const Icon(Icons.login),
                label: const Text('Login to ERP'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoAttendanceState(BuildContext context, WidgetRef ref, dynamic currentUser) {
    return RefreshIndicator(
      onRefresh: () => ref.read(attendanceProvider.notifier).refreshAttendance(),
      child: ListView(
        padding: const EdgeInsets.all(32),
        children: [
          _buildUserInfoCard(context, currentUser),
          const SizedBox(height: 32),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.event_busy,
                  size: 60,
                  color: Colors.orange.shade700,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'No Attendance Data',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Attendance has not been uploaded by teachers yet. Please check back later or contact your faculty.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue.shade700, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Attendance data will appear here once your instructors upload it to the ERP system.',
                        style: TextStyle(
                          color: Colors.blue.shade900,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUserInfoCard(BuildContext context, dynamic user) {
    return InkWell(
      onTap: () => _showUserProfileDialog(context, user),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.blue.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.person,
                color: Colors.blue.shade700,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.fullName ?? 'Student',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${user.admissionNumber ?? ''} • ${user.sectionName ?? 'N/A'}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  void _showUserProfileDialog(BuildContext context, dynamic user) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.blue.shade400, Colors.blue.shade700],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.fullName ?? 'Student',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.courseName ?? 'Student',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Divider(height: 1),
                const SizedBox(height: 16),
                
                // Profile Details
                _buildProfileSection('Academic Information', [
                  _buildProfileRow('Admission Number', user.admissionNumber ?? '-'),
                  _buildProfileRow('Roll Number', user.rollNumber ?? '-'),
                  _buildProfileRow('Section', user.sectionName ?? '-'),
                  _buildProfileRow('Semester', user.semester?.toString() ?? '-'),
                ]),
                
                const SizedBox(height: 16),
                
                _buildProfileSection('Personal Information', [
                  _buildProfileRow('Gender', user.gender ?? '-'),
                  _buildProfileRow('Date of Birth', user.dob ?? '-'),
                  _buildProfileRow('Religion', user.religion ?? '-'),
                  _buildProfileRow('Aadhaar Number', user.aadhaarNumber != null 
                      ? '${user.aadhaarNumber!.substring(0, 4)} XXXX ${user.aadhaarNumber!.substring(8)}'
                      : '-'),
                ]),
                
                const SizedBox(height: 16),
                
                _buildProfileSection('Family Information', [
                  _buildProfileRow('Father\'s Name', user.fatherName ?? '-'),
                  _buildProfileRow('Mother\'s Name', user.motherName ?? '-'),
                  _buildProfileRow('Parent Mobile', user.parentMobileNumber ?? '-'),
                ]),
                
                const SizedBox(height: 16),
                
                _buildProfileSection('Contact Information', [
                  _buildProfileRow('Email', user.email ?? '-'),
                  _buildProfileRow('Mobile', user.smsMobileNumber ?? '-'),
                  _buildProfileRow('Address', user.address ?? '-', maxLines: 3),
                ]),
                
                const SizedBox(height: 24),
                
                // Close Button
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildProfileRow(String label, String value, {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1F2937),
              ),
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverallAttendanceCard(BuildContext context, OverallAttendance overall) {
    final percentage = overall.percentage;
    final color = _getColorForPercentage(percentage);
    
    // Calculate required/skippable classes for overall attendance
    final requiredClasses = _calculateRequiredClasses(overall.totalClasses, overall.attendedClasses);
    final skippableClasses = _calculateSkippableClasses(overall.totalClasses, overall.attendedClasses);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.8), color],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'Overall Attendance',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 160,
                height: 160,
                child: CircularProgressIndicator(
                  value: percentage / 100,
                  strokeWidth: 12,
                  backgroundColor: Colors.white.withOpacity(0.3),
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              Column(
                children: [
                  Text(
                    '${percentage.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${overall.attendedClasses}/${overall.totalClasses}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem('Total', overall.totalClasses.toString()),
                Container(width: 1, height: 30, color: Colors.white.withOpacity(0.3)),
                _buildStatItem('Present', overall.attendedClasses.toString()),
                Container(width: 1, height: 30, color: Colors.white.withOpacity(0.3)),
                _buildStatItem('Absent', (overall.totalClasses - overall.attendedClasses).toString()),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Add required/skippable classes info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: percentage < 75
                ? Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'To reach 75%',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Attend $requiredClasses more classes',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: Colors.white,
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Maintaining 75%',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Can skip $skippableClasses classes',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildSubjectCard(BuildContext context, SubjectAttendance subject) {
    final percentage = subject.percentage;
    final color = _getColorForPercentage(percentage);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SubjectAttendanceDetailScreen(
                subjectCode: subject.subjectCode,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          subject.subjectName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subject.subjectCode,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: color.withOpacity(0.3)),
                    ),
                    child: Text(
                      '${percentage.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: percentage / 100,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${subject.attendedClasses}/${subject.totalClasses} classes',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                  if (percentage < 75)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.warning_amber_rounded, size: 14, color: Colors.orange[700]),
                          const SizedBox(width: 4),
                          Text(
                            'Attend ${subject.requiredToMaintain75} more',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.orange[700],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_circle, size: 14, color: Colors.green[700]),
                          const SizedBox(width: 4),
                          Text(
                            'Can skip ${subject.canSkipToMaintain75} classes',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.green[700],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailedSubjectCard({
    required BuildContext context,
    required dynamic subject,
    required List<AttendanceDataRecord> attendanceRecords,
    required List<AttendanceDataRecord> extraLectureRecords,
    required bool isExpanded,
    required VoidCallback onTap,
  }) {
    final percentage = subject.percentageAttendance as double? ?? 0.0;
    final color = _getColorForPercentage(percentage);
    final totalLectures = subject.totalLeactures as int? ?? 0;
    final presentLectures = subject.presentLeactures as int? ?? 0;

    // Combine both attendance and extra lecture records
    final allRecords = [...attendanceRecords, ...extraLectureRecords];
    
    // Filter attendance records for this subject by subjectId
    final subjectId = subject.id as int?;
    final subjectRecords = allRecords
        .where((record) => record.subjectId == subjectId)
        .toList();
    
    // Group by date and detect dual attendance
    final Map<String, Map<String, dynamic>> recordsByDate = {};
    for (final record in subjectRecords) {
      final dateKey = '${record.absentDate.day.toString().padLeft(2, '0')}-${record.absentDate.month.toString().padLeft(2, '0')}-${record.absentDate.year.toString().substring(2)}';
      if (!recordsByDate.containsKey(dateKey)) {
        recordsByDate[dateKey] = {
          'records': <AttendanceDataRecord>[],
        };
      }
      recordsByDate[dateKey]!['records'].add(record);
    }

    // Classify dual attendance types
    for (final dateEntry in recordsByDate.entries) {
      final records = dateEntry.value['records'] as List<AttendanceDataRecord>;
      
      if (records.length > 1) {
        // This is a duplicate entry
        final absentCount = records.where((r) => r.isAbsent).length;
        final presentCount = records.where((r) => !r.isAbsent).length;
        
        if (absentCount > 0 && presentCount > 0) {
          dateEntry.value['dualType'] = 'CONFLICT';
        } else if (absentCount > 1) {
          dateEntry.value['dualType'] = 'DUAL_ABSENT';
        } else if (presentCount > 1) {
          dateEntry.value['dualType'] = 'DUAL_PRESENT';
        }
      }
      
      // Store counts
      dateEntry.value['absentCount'] = records.where((r) => r.isAbsent).length;
      dateEntry.value['presentCount'] = records.where((r) => !r.isAbsent).length;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with subject name and percentage
              Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            subject.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1F2937),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            subject.code,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[500],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: color.withOpacity(0.3)),
                          ),
                          child: Text(
                            '${percentage.toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Icon(
                          isExpanded ? Icons.expand_less : Icons.expand_more,
                          color: Colors.grey[600],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              if (!isExpanded) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: totalLectures > 0 ? presentLectures / totalLectures : 0,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                      minHeight: 6,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        '$presentLectures/$totalLectures classes',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (percentage < 75)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.orange[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.orange.withOpacity(0.4)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.warning_amber_rounded, size: 14, color: Colors.orange[700]),
                              const SizedBox(width: 4),
                              Text(
                                'Need ${subject.calculateRequiredToMaintain75()}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.orange[700],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.green.withOpacity(0.4)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle, size: 14, color: Colors.green[700]),
                              const SizedBox(width: 4),
                              Text(
                                'Can skip ${subject.calculateCanSkip()}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.green[700],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
              ] else ...[
                Divider(height: 1, color: Colors.grey[200]),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Attendance Details',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[800],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (recordsByDate.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Text(
                              'No attendance records found',
                              style: TextStyle(color: Colors.grey[500]),
                            ),
                          ),
                        )
                      else
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columnSpacing: 20,
                            headingRowColor: MaterialStateProperty.all(Colors.grey[100]),
                            columns: const [
                              DataColumn(
                                label: Text(
                                  'Date',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'Status',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                              ),
                            ],
                            rows: recordsByDate.entries.map((entry) {
                              final dateStr = entry.key;
                              final dateData = entry.value;
                              final absentCount = (dateData['absentCount'] as int?) ?? 0;
                              final presentCount = (dateData['presentCount'] as int?) ?? 0;
                              final dualType = dateData['dualType'] as String?;
                              final hasAbsent = absentCount > 0;
                              
                              // Determine display text based on dual attendance classification
                              String statusText = '';
                              Color statusBgColor = Colors.white;
                              Color statusTextColor = Colors.black;
                              
                              if (dualType == 'DUAL_ABSENT') {
                                statusText = List.filled(absentCount, 'A').join();
                                statusBgColor = Colors.red[100]!;
                                statusTextColor = Colors.red[800]!;
                              } else if (dualType == 'DUAL_PRESENT') {
                                statusText = 'PP';
                                statusBgColor = Colors.green[100]!;
                                statusTextColor = Colors.green[800]!;
                              } else if (dualType == 'CONFLICT') {
                                statusText = 'Conflict';
                                statusBgColor = Colors.orange[100]!;
                                statusTextColor = Colors.orange[900]!;
                              } else if (hasAbsent) {
                                statusText = '$absentCount A';
                                statusBgColor = Colors.red[50]!;
                                statusTextColor = Colors.red[800]!;
                              } else {
                                statusText = presentCount > 1 ? '$presentCount P' : 'P';
                                statusBgColor = Colors.green[50]!;
                                statusTextColor = Colors.green[800]!;
                              }
                              
                              return DataRow(
                                cells: [
                                  DataCell(
                                    Text(
                                      dateStr,
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                  ),
                                  DataCell(
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: statusBgColor,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: statusTextColor.withOpacity(0.3),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            statusText,
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: statusTextColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getColorForPercentage(double percentage) {
    if (percentage >= 90) {
      return Colors.green;
    } else if (percentage >= 75) {
      return Colors.blue;
    } else if (percentage >= 60) {
      return Colors.amber;
    } else {
      return Colors.red;
    }
  }

  int _calculateRequiredClasses(int total, int attended) {
    if (total == 0) return 0;
    final percentage = (attended / total * 100);
    if (percentage >= 75) return 0;
    
    // Calculate classes needed to reach 75%
    // (attended + x) / (total + x) = 0.75
    // attended + x = 0.75 * (total + x)
    // attended + x = 0.75 * total + 0.75 * x
    // x - 0.75x = 0.75 * total - attended
    // 0.25x = 0.75 * total - attended
    // x = (0.75 * total - attended) / 0.25
    
    final required = ((0.75 * total - attended) / 0.25).ceil();
    return required > 0 ? required : 0;
  }

  int _calculateSkippableClasses(int total, int attended) {
    if (total == 0) return 0;
    final percentage = (attended / total * 100);
    if (percentage < 75) return 0;
    
    // Calculate classes that can be skipped while maintaining 75%
    // attended / (total + x) = 0.75
    // attended = 0.75 * (total + x)
    // attended = 0.75 * total + 0.75 * x
    // attended - 0.75 * total = 0.75 * x
    // x = (attended - 0.75 * total) / 0.75
    
    final skippable = ((attended - 0.75 * total) / 0.75).floor();
    return skippable > 0 ? skippable : 0;
  }
}
