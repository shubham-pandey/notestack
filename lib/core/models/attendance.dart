class AttendanceRecord {
  final String id;
  final String subjectCode;
  final String subjectName;
  final DateTime date;
  final bool isPresent;
  final String? remark;

  AttendanceRecord({
    required this.id,
    required this.subjectCode,
    required this.subjectName,
    required this.date,
    required this.isPresent,
    this.remark,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'].toString(),
      subjectCode: json['subject_code'] ?? '',
      subjectName: json['subject_name'] ?? '',
      date: DateTime.parse(json['date']),
      isPresent: json['is_present'] ?? false,
      remark: json['remark'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subject_code': subjectCode,
      'subject_name': subjectName,
      'date': date.toIso8601String(),
      'is_present': isPresent,
      'remark': remark,
    };
  }
}

class SubjectAttendance {
  final String subjectCode;
  final String subjectName;
  final int totalClasses;
  final int attendedClasses;
  final double percentage;
  final int requiredToMaintain75;
  final int canSkipToMaintain75;

  SubjectAttendance({
    required this.subjectCode,
    required this.subjectName,
    required this.totalClasses,
    required this.attendedClasses,
  })  : percentage = totalClasses > 0 
            ? (attendedClasses / totalClasses * 100) 
            : 0,
        requiredToMaintain75 = _calculateRequiredClasses(
          totalClasses,
          attendedClasses,
        ),
        canSkipToMaintain75 = _calculateSkippableClasses(
          totalClasses,
          attendedClasses,
        );

  static int _calculateRequiredClasses(int total, int attended) {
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

  static int _calculateSkippableClasses(int total, int attended) {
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

  factory SubjectAttendance.fromJson(Map<String, dynamic> json) {
    return SubjectAttendance(
      subjectCode: json['subject_code'] ?? '',
      subjectName: json['subject_name'] ?? '',
      totalClasses: json['total_classes'] ?? 0,
      attendedClasses: json['attended_classes'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subject_code': subjectCode,
      'subject_name': subjectName,
      'total_classes': totalClasses,
      'attended_classes': attendedClasses,
      'percentage': percentage,
      'required_to_maintain_75': requiredToMaintain75,
      'can_skip_to_maintain_75': canSkipToMaintain75,
    };
  }
}

class OverallAttendance {
  final int totalClasses;
  final int attendedClasses;
  final double percentage;
  final List<SubjectAttendance> subjects;

  OverallAttendance({
    required this.totalClasses,
    required this.attendedClasses,
    required this.subjects,
  }) : percentage = totalClasses > 0 
          ? (attendedClasses / totalClasses * 100) 
          : 0;

  factory OverallAttendance.fromSubjects(List<SubjectAttendance> subjects) {
    final totalClasses = subjects.fold(0, (sum, s) => sum + s.totalClasses);
    final attendedClasses = subjects.fold(0, (sum, s) => sum + s.attendedClasses);
    
    return OverallAttendance(
      totalClasses: totalClasses,
      attendedClasses: attendedClasses,
      subjects: subjects,
    );
  }
}
