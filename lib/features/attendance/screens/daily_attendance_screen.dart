import 'package:flutter/material.dart';
import 'package:notestack/core/models/attendance_response.dart';

class DailyAttendanceScreen extends StatelessWidget {
  final dynamic subject;
  final List<AttendanceDataRecord> attendanceRecords;
  final List<AttendanceDataRecord> extraLectureRecords;

  const DailyAttendanceScreen({
    super.key,
    required this.subject,
    required this.attendanceRecords,
    required this.extraLectureRecords,
  });

  @override
  Widget build(BuildContext context) {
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
      final dateKey =
          '${record.absentDate.day.toString().padLeft(2, '0')}-${record.absentDate.month.toString().padLeft(2, '0')}-${record.absentDate.year.toString().substring(2)}';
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
      dateEntry.value['absentCount'] =
          records.where((r) => r.isAbsent).length;
      dateEntry.value['presentCount'] =
          records.where((r) => !r.isAbsent).length;
    }

    final percentage = subject.percentageAttendance as double? ?? 0.0;
    final color = _getColorForPercentage(percentage);
    final totalLectures = subject.totalLeactures as int? ?? 0;
    final presentLectures = subject.presentLeactures as int? ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: Text('${subject.name} - Attendance'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Subject header card
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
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
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: color.withOpacity(0.3)),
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
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: totalLectures > 0
                          ? presentLectures / totalLectures
                          : 0,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '$presentLectures/$totalLectures classes attended',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Attendance Details Title
          Text(
            'Daily Attendance Records',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 12),
          // Attendance records
          if (recordsByDate.isEmpty)
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'No attendance records found',
                    style: TextStyle(color: Colors.grey[500]),
                  ),
                ),
              ),
            )
          else
            ...recordsByDate.entries.map((entry) {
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
              IconData statusIcon = Icons.check_circle;

              if (dualType == 'DUAL_ABSENT') {
                statusText = List.filled(absentCount, 'A').join();
                statusBgColor = Colors.red[100]!;
                statusTextColor = Colors.red[800]!;
                statusIcon = Icons.cancel;
              } else if (dualType == 'DUAL_PRESENT') {
                statusText = 'PP';
                statusBgColor = Colors.green[100]!;
                statusTextColor = Colors.green[800]!;
                statusIcon = Icons.check_circle;
              } else if (dualType == 'CONFLICT') {
                statusText = 'Conflict';
                statusBgColor = Colors.orange[100]!;
                statusTextColor = Colors.orange[900]!;
                statusIcon = Icons.warning_amber_rounded;
              } else if (hasAbsent) {
                statusText = absentCount > 1 ? '$absentCount A' : 'A';
                statusBgColor = Colors.red[50]!;
                statusTextColor = Colors.red[800]!;
                statusIcon = Icons.cancel;
              } else {
                statusText = presentCount > 1 ? '$presentCount P' : 'P';
                statusBgColor = Colors.green[50]!;
                statusTextColor = Colors.green[800]!;
                statusIcon = Icons.check_circle;
              }

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            dateStr,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            dualType != null
                                ? 'Dual Entry: $dualType'
                                : '',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: statusBgColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: statusTextColor.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              statusIcon,
                              size: 16,
                              color: statusTextColor,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              statusText,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: statusTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
        ],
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
}
