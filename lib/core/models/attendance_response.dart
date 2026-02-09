/// Represents a single attendance record
class AttendanceDataRecord {
  final int attendanceID;
  final int attendeeUserID;
  final DateTime absentDate;
  final String subjectName;
  final int subjectId;
  final bool isAbsent;
  final String? comment;
  final int? markedBy;

  AttendanceDataRecord({
    required this.attendanceID,
    required this.attendeeUserID,
    required this.absentDate,
    required this.subjectName,
    required this.subjectId,
    required this.isAbsent,
    this.comment,
    this.markedBy,
  });

  factory AttendanceDataRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceDataRecord(
      attendanceID: json['attendanceID'] ?? 0,
      attendeeUserID: json['attendeeUserID'] ?? 0,
      absentDate: json['absentDate'] != null
          ? DateTime.parse(json['absentDate'].toString())
          : DateTime.now(),
      subjectName: json['subjectName'] ?? '',
      subjectId: json['subjectId'] ?? 0,
      isAbsent: json['isAbsent'] ?? false,
      comment: json['comment'],
      markedBy: json['markedBy'],
    );
  }

  Map<String, dynamic> toJson() => {
    'attendanceID': attendanceID,
    'attendeeUserID': attendeeUserID,
    'absentDate': absentDate.toIso8601String(),
    'subjectName': subjectName,
    'subjectId': subjectId,
    'isAbsent': isAbsent,
    'comment': comment,
    'markedBy': markedBy,
  };
}

/// Represents subject-wise attendance summary
class SubjectAttendanceSummary {
  final String code;
  final String name;
  final int totalLeactures;
  final int presentLeactures;
  final int absentLeactures;
  final int totalExtraLeactureForSubject;
  final int presentInExtraLeactureForSubject;
  final int absentInExtraLeactureForSubject;
  final double percentageAttendance;
  final int id;

  SubjectAttendanceSummary({
    required this.code,
    required this.name,
    required this.totalLeactures,
    required this.presentLeactures,
    required this.absentLeactures,
    required this.totalExtraLeactureForSubject,
    required this.presentInExtraLeactureForSubject,
    required this.absentInExtraLeactureForSubject,
    required this.percentageAttendance,
    required this.id,
  });

  factory SubjectAttendanceSummary.fromJson(Map<String, dynamic> json) {
    return SubjectAttendanceSummary(
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      totalLeactures: json['totalLeactures'] ?? 0,
      presentLeactures: json['presentLeactures'] ?? 0,
      absentLeactures: json['absentLeactures'] ?? 0,
      totalExtraLeactureForSubject: json['totalExtraLeactureForSubject'] ?? 0,
      presentInExtraLeactureForSubject: json['presentInExtraLeactureForSubject'] ?? 0,
      absentInExtraLeactureForSubject: json['absentInExtraLeactureForSubject'] ?? 0,
      percentageAttendance: (json['percentageAttendance'] ?? 0).toDouble(),
      id: json['id'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'code': code,
    'name': name,
    'totalLeactures': totalLeactures,
    'presentLeactures': presentLeactures,
    'absentLeactures': absentLeactures,
    'totalExtraLeactureForSubject': totalExtraLeactureForSubject,
    'presentInExtraLeactureForSubject': presentInExtraLeactureForSubject,
    'absentInExtraLeactureForSubject': absentInExtraLeactureForSubject,
    'percentageAttendance': percentageAttendance,
    'id': id,
  };

  /// Calculate classes needed to maintain 75% attendance
  int calculateRequiredToMaintain75() {
    if (totalLeactures == 0) return 0;
    final currentPercentage = (presentLeactures / totalLeactures * 100);
    if (currentPercentage >= 75) return 0;

    // (presentLeactures + x) / (totalLeactures + x) = 0.75
    // presentLeactures + x = 0.75 * (totalLeactures + x)
    // presentLeactures + x = 0.75 * totalLeactures + 0.75 * x
    // x - 0.75x = 0.75 * totalLeactures - presentLeactures
    // 0.25x = 0.75 * totalLeactures - presentLeactures
    // x = (0.75 * totalLeactures - presentLeactures) / 0.25

    final required =
        ((0.75 * totalLeactures - presentLeactures) / 0.25).ceil();
    return required > 0 ? required : 0;
  }

  /// Calculate classes that can be skipped while maintaining 75% attendance
  int calculateCanSkip() {
    if (totalLeactures == 0) return 0;
    final currentPercentage = (presentLeactures / totalLeactures * 100);
    if (currentPercentage < 75) return 0;

    // presentLeactures / (totalLeactures + x) = 0.75
    // presentLeactures = 0.75 * (totalLeactures + x)
    // presentLeactures = 0.75 * totalLeactures + 0.75 * x
    // presentLeactures - 0.75 * totalLeactures = 0.75 * x
    // x = (presentLeactures - 0.75 * totalLeactures) / 0.75

    final skippable =
        ((presentLeactures - 0.75 * totalLeactures) / 0.75).floor();
    return skippable > 0 ? skippable : 0;
  }
}

/// Overall attendance statistics
class OverallAttendanceStats {
  final double overallPercentage;
  final double overallPresent;
  final double overallLecture;
  final double overallRemidialClass;
  final double overallRemidialTotalClass;

  OverallAttendanceStats({
    required this.overallPercentage,
    required this.overallPresent,
    required this.overallLecture,
    required this.overallRemidialClass,
    required this.overallRemidialTotalClass,
  });

  factory OverallAttendanceStats.fromJson(Map<String, dynamic> json) {
    return OverallAttendanceStats(
      overallPercentage: (json['overallPercentage'] ?? 0).toDouble(),
      overallPresent: (json['overallPresent'] ?? 0).toDouble(),
      overallLecture: (json['overallLecture'] ?? 0).toDouble(),
      overallRemidialClass: (json['overallRemidialClass'] ?? 0).toDouble(),
      overallRemidialTotalClass: (json['overallRemidialTotalClass'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'overallPercentage': overallPercentage,
    'overallPresent': overallPresent,
    'overallLecture': overallLecture,
    'overallRemidialClass': overallRemidialClass,
    'overallRemidialTotalClass': overallRemidialTotalClass,
  };
}

/// Student subject attendance details
class StudentSubAtdDetails {
  final String studentName;
  final String rollNumber;
  final String email;
  final String? mobileNumber;
  final List<SubjectAttendanceSummary> subjects;
  final double overallPercentage;
  final double overallPresent;
  final double overallLecture;

  StudentSubAtdDetails({
    required this.studentName,
    required this.rollNumber,
    required this.email,
    this.mobileNumber,
    required this.subjects,
    required this.overallPercentage,
    required this.overallPresent,
    required this.overallLecture,
  });

  factory StudentSubAtdDetails.fromJson(Map<String, dynamic> json) {
    print('═══════════════════════════════════════════');
    print('📋 StudentSubAtdDetails.fromJson: Parsing');
    
    final studentSubjectAttendance =
        json['studentSubjectAttendance'] as List? ?? [];
    
    print('   studentSubjectAttendance length: ${studentSubjectAttendance.length}');
    
    // Parse subjects - try top-level subjects array first
    List<SubjectAttendanceSummary> subjects = [];
    
    // First, try to get subjects from top-level 'subjects' key
    if (json.containsKey('subjects') && json['subjects'] is List) {
      final topLevelSubjects = json['subjects'] as List;
      print('   ✅ Found top-level subjects array with ${topLevelSubjects.length} items');
      
      subjects = topLevelSubjects
          .map((s) {
            print('      Processing subject: ${s is Map ? s['name'] ?? 'Unknown' : s}');
            return SubjectAttendanceSummary.fromJson(s);
          })
          .toList();
          
      print('   Successfully parsed ${subjects.length} subjects from top-level array');
      for (int i = 0; i < subjects.length; i++) {
        final subj = subjects[i];
        print('      [$i] ${subj.name} (${subj.code})');
        print('          Total: ${subj.totalLeactures}, Present: ${subj.presentLeactures}, %: ${subj.percentageAttendance}');
      }
    } 
    // Fallback: try to get subjects from nested studentSubjectAttendance[0].subjects
    else if (studentSubjectAttendance.isNotEmpty) {
      print('   Top-level subjects not found, trying nested structure...');
      final studentData = studentSubjectAttendance[0];
      
      if (studentData is Map<String, dynamic>) {
        final studentMap = studentData;
        
        if (studentMap.containsKey('subjects') && studentMap['subjects'] is List) {
          final nestedSubjects = studentMap['subjects'] as List;
          print('   ✅ Found nested subjects in studentSubjectAttendance[0] with ${nestedSubjects.length} items');
          
          subjects = nestedSubjects
              .map((s) => SubjectAttendanceSummary.fromJson(s))
              .toList();
              
          print('   Successfully parsed ${subjects.length} subjects from nested array');
          for (int i = 0; i < subjects.length; i++) {
            final subj = subjects[i];
            print('      [$i] ${subj.name} (${subj.code})');
            print('          Total: ${subj.totalLeactures}, Present: ${subj.presentLeactures}, %: ${subj.percentageAttendance}');
          }
        } else {
          print('   ❌ subjects key not found in studentSubjectAttendance[0]');
        }
      }
    } else {
      print('   ⚠️ No subjects found in either location');
    }

    print('   Final subjects count: ${subjects.length}');
    print('   Overall: ${json['overallPercentage']}% (${json['overallPresent']}/${json['overallLecture']})');
    print('═══════════════════════════════════════════');

    return StudentSubAtdDetails(
      studentName: json['studentSubjectAttendance']?[0]?['firstName'] ?? '',
      rollNumber: json['studentSubjectAttendance']?[0]?['rollNumber'] ?? '',
      email: json['studentSubjectAttendance']?[0]?['email'] ?? '',
      mobileNumber: json['studentSubjectAttendance']?[0]?['smsMobileNumber'],
      subjects: subjects,
      overallPercentage: (json['overallPercentage'] ?? 0).toDouble(),
      overallPresent: (json['overallPresent'] ?? 0).toDouble(),
      overallLecture: (json['overallLecture'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'studentName': studentName,
    'rollNumber': rollNumber,
    'email': email,
    'mobileNumber': mobileNumber,
    'subjects': subjects.map((s) => s.toJson()).toList(),
    'overallPercentage': overallPercentage,
    'overallPresent': overallPresent,
    'overallLecture': overallLecture,
  };
}

/// Complete attendance response from API
class AttendanceResponse {
  final List<AttendanceDataRecord> attendanceData;
  final List<AttendanceDataRecord> extraLectures;
  final OverallAttendanceStats stats;
  final StudentSubAtdDetails? stdSubAtdDetails;

  AttendanceResponse({
    required this.attendanceData,
    required this.extraLectures,
    required this.stats,
    this.stdSubAtdDetails,
  });

  factory AttendanceResponse.fromJson(Map<String, dynamic> json) {
    print('═══════════════════════════════════════════════════');
    print('🔄 CUSTOM MODEL PARSING - AttendanceResponse.fromJson');
    print('═══════════════════════════════════════════════════');
    print('Input JSON Keys: ${json.keys.toList()}');
    
    final attendanceDataList = json['attendanceData'] as List? ?? [];
    final extraLecturesList = json['extraLectures'] as List? ?? [];

    print('');
    print('📊 PARSED ATTENDANCE DATA:');
    print('  • attendanceData records: ${attendanceDataList.length}');
    print('  • extraLectures records: ${extraLecturesList.length}');
    
    // Parse stats
    final stats = OverallAttendanceStats.fromJson(json);
    print('  • Overall percentage: ${stats.overallPercentage}%');
    print('  • Overall present: ${stats.overallPresent}');
    print('  • Overall lecture: ${stats.overallLecture}');

    // Parse student attendances
    print('');
    print('📌 PARSING stdSubAtdDetails:');
    final stdSubAtdDetails = json['stdSubAtdDetails'] != null
        ? StudentSubAtdDetails.fromJson(json['stdSubAtdDetails'])
        : null;
        
    print('');
    print('📦 FINAL CUSTOM MODEL STATE:');
    print('  • stdSubAtdDetails exists: ${stdSubAtdDetails != null}');
    if (stdSubAtdDetails != null) {
      print('  • Student: ${stdSubAtdDetails.studentName}');
      print('  • Subjects in model: ${stdSubAtdDetails.subjects.length}');
      for (int i = 0; i < stdSubAtdDetails.subjects.length; i++) {
        final subj = stdSubAtdDetails.subjects[i];
        print('      [$i] ${subj.name}');
        print('          Code: ${subj.code}');
        print('          Total: ${subj.totalLeactures}, Present: ${subj.presentLeactures}, Absent: ${subj.absentLeactures}');
        print('          %: ${subj.percentageAttendance}%');
      }
    }
    print('═══════════════════════════════════════════════════');
    print('');

    return AttendanceResponse(
      attendanceData: attendanceDataList
          .map((record) => AttendanceDataRecord.fromJson(record))
          .toList(),
      extraLectures: extraLecturesList
          .map((record) => AttendanceDataRecord.fromJson(record))
          .toList(),
      stats: stats,
      stdSubAtdDetails: stdSubAtdDetails,
    );
  }

  Map<String, dynamic> toJson() => {
    'attendanceData': attendanceData.map((r) => r.toJson()).toList(),
    'extraLectures': extraLectures.map((r) => r.toJson()).toList(),
    ...stats.toJson(),
    'stdSubAtdDetails': stdSubAtdDetails?.toJson(),
  };
}
