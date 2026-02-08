import 'dart:convert';

/// ERP User Profile Model
class ErpUser {
  final int userId;
  final String loginName;
  final String firstName;
  final String middleName;
  final String lastName;
  final String email;
  final String admissionNumber;
  final String rollNumber;
  final int courseId;
  final int batchId;
  final String? batchName;
  final String? sectionName;
  final int? semester;
  
  // Additional personal details
  final String? fatherName;
  final String? motherName;
  final String? gender;
  final String? dob;
  final String? address;
  final String? smsMobileNumber;
  final String? parentMobileNumber;
  final String? religion;
  final String? aadhaarNumber;
  final String? courseName;
  final List<ErpSubject>? subjects;

  ErpUser({
    required this.userId,
    required this.loginName,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.email,
    required this.admissionNumber,
    required this.rollNumber,
    required this.courseId,
    required this.batchId,
    this.batchName,
    this.sectionName,
    this.semester,
    this.fatherName,
    this.motherName,
    this.gender,
    this.dob,
    this.address,
    this.smsMobileNumber,
    this.parentMobileNumber,
    this.religion,
    this.aadhaarNumber,
    this.courseName,
    this.subjects,
  });

  String get fullName => '$firstName ${middleName.isEmpty ? '' : '$middleName '}$lastName'.trim();

  factory ErpUser.fromJson(Map<String, dynamic> json) {
    // Try to parse userDetails JSON string if it exists
    Map<String, dynamic>? userDetailsData;
    if (json['userDetails'] != null && json['userDetails'] is String) {
      try {
        userDetailsData = jsonDecode(json['userDetails'] as String);
      } catch (e) {
        print('Failed to parse userDetails: $e');
      }
    }
    
    return ErpUser(
      userId: json['userId'] ?? 0,
      loginName: json['loginName'] ?? '',
      firstName: json['firstName'] ?? '',
      middleName: json['middleName'] ?? '',
      lastName: json['lastName'] ?? '',
      email: json['email'] ?? '',
      admissionNumber: json['admissionNumber'] ?? '',
      rollNumber: json['rollNumber'] ?? '',
      courseId: json['courseId'] ?? 0,
      batchId: json['batchId'] ?? 0,
      batchName: json['batchName'],
      sectionName: json['sectionName'],
      semester: json['semester'] != null ? int.tryParse(json['semester'].toString()) : null,
      fatherName: json['fatherName'] ?? userDetailsData?['fatherName'],
      motherName: json['motherName'] ?? userDetailsData?['motherName'],
      gender: json['gender'] ?? userDetailsData?['gender'],
      dob: (json['dob']?.toString() ?? userDetailsData?['dob']?.toString())?.split('T').first,
      address: json['address'] ?? userDetailsData?['address'] ?? userDetailsData?['addressLine1'],
      smsMobileNumber: json['smsMobileNumber'] ?? userDetailsData?['smsMobileNumber'],
      parentMobileNumber: json['parentMobileNumber'] ?? userDetailsData?['parentMobileNumber'],
      religion: json['religion'] ?? userDetailsData?['religion'] ?? userDetailsData?['Religion'],
      aadhaarNumber: json['aadhaarNumber'] ?? userDetailsData?['aadhaarNumber'],
      courseName: json['courseName'] ?? userDetailsData?['selectedCourse'],
      subjects: json['stuSubjectList'] != null
          ? (json['stuSubjectList'] as List)
              .map((s) => ErpSubject.fromJson(s))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'loginName': loginName,
      'firstName': firstName,
      'middleName': middleName,
      'lastName': lastName,
      'email': email,
      'admissionNumber': admissionNumber,
      'rollNumber': rollNumber,
      'courseId': courseId,
      'batchId': batchId,
      'batchName': batchName,
      'sectionName': sectionName,
      'semester': semester,
      'fatherName': fatherName,
      'motherName': motherName,
      'gender': gender,
      'dob': dob,
      'address': address,
      'smsMobileNumber': smsMobileNumber,
      'parentMobileNumber': parentMobileNumber,
      'religion': religion,
      'aadhaarNumber': aadhaarNumber,
      'courseName': courseName,
      'subjects': subjects?.map((s) => s.toJson()).toList(),
    };
  }
}

/// ERP Batch/Semester Model
class ErpBatch {
  final int userId;
  final int batchId;
  final int courseId;
  final String batchName;
  final String courseName;
  final int semester;
  final int financialYear;
  final String admissionNumber;
  final bool userStatus;

  ErpBatch({
    required this.userId,
    required this.batchId,
    required this.courseId,
    required this.batchName,
    required this.courseName,
    required this.semester,
    required this.financialYear,
    required this.admissionNumber,
    required this.userStatus,
  });

  factory ErpBatch.fromJson(Map<String, dynamic> json) {
    return ErpBatch(
      userId: json['userId'] ?? 0,
      batchId: json['batchId'] ?? 0,
      courseId: json['courseId'] ?? 0,
      batchName: json['batchName'] ?? '',
      courseName: json['courseName'] ?? '',
      semester: json['semester'] ?? 0,
      financialYear: json['financialYear'] ?? 0,
      admissionNumber: json['admissionNumber'] ?? '',
      userStatus: json['userStatus'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'batchId': batchId,
      'courseId': courseId,
      'batchName': batchName,
      'courseName': courseName,
      'semester': semester,
      'financialYear': financialYear,
      'admissionNumber': admissionNumber,
      'userStatus': userStatus,
    };
  }
}

/// ERP Subject Attendance Model (when data is available)
class ErpSubjectAttendance {
  final String subjectCode;
  final String subjectName;
  final int totalClasses;
  final int attendedClasses;
  final int absentClasses;
  final double percentage;

  ErpSubjectAttendance({
    required this.subjectCode,
    required this.subjectName,
    required this.totalClasses,
    required this.attendedClasses,
    required this.absentClasses,
  }) : percentage = totalClasses > 0 ? (attendedClasses / totalClasses * 100) : 0.0;

  factory ErpSubjectAttendance.fromJson(Map<String, dynamic> json) {
    final totalClasses = json['totalClasses'] ?? json['total_classes'] ?? 0;
    final attendedClasses = json['attendedClasses'] ?? json['attended_classes'] ?? json['present'] ?? 0;
    final absentClasses = json['absentClasses'] ?? json['absent_classes'] ?? json['absent'] ?? 0;

    return ErpSubjectAttendance(
      subjectCode: json['subjectCode'] ?? json['subject_code'] ?? '',
      subjectName: json['subjectName'] ?? json['subject_name'] ?? '',
      totalClasses: totalClasses,
      attendedClasses: attendedClasses,
      absentClasses: absentClasses,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subjectCode': subjectCode,
      'subjectName': subjectName,
      'totalClasses': totalClasses,
      'attendedClasses': attendedClasses,
      'absentClasses': absentClasses,
      'percentage': percentage,
    };
  }
}

/// ERP Session/Credentials Storage Model
class ErpCredentials {
  final String username;
  final String password;
  final String? bearerToken;
  final String? xToken;
  final String? sessionId;
  final int? userId;
  final int? contextId;
  final DateTime? lastLogin;

  ErpCredentials({
    required this.username,
    required this.password,
    this.bearerToken,
    this.xToken,
    this.sessionId,
    this.userId,
    this.contextId,
    this.lastLogin,
  });

  factory ErpCredentials.fromJson(Map<String, dynamic> json) {
    return ErpCredentials(
      username: json['username'] ?? '',
      password: json['password'] ?? '',
      bearerToken: json['bearerToken'],
      xToken: json['xToken'],
      sessionId: json['sessionId'],
      userId: json['userId'],
      contextId: json['contextId'],
      lastLogin: json['lastLogin'] != null 
          ? DateTime.parse(json['lastLogin']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
      'bearerToken': bearerToken,
      'xToken': xToken,
      'sessionId': sessionId,
      'userId': userId,
      'contextId': contextId,
      'lastLogin': lastLogin?.toIso8601String(),
    };
  }

  ErpCredentials copyWith({
    String? username,
    String? password,
    String? bearerToken,
    String? xToken,
    String? sessionId,
    int? userId,
    int? contextId,
    DateTime? lastLogin,
  }) {
    return ErpCredentials(
      username: username ?? this.username,
      password: password ?? this.password,
      bearerToken: bearerToken ?? this.bearerToken,
      xToken: xToken ?? this.xToken,
      sessionId: sessionId ?? this.sessionId,
      userId: userId ?? this.userId,
      contextId: contextId ?? this.contextId,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }
}

/// ERP Subject Model
class ErpSubject {
  final int id;
  final int subjectGroupId;
  final String name;
  final String code;
  final int maxWeeklyClass;
  final int? subjectType; // null = theory, 1 = lab
  final List<ErpSubSubject>? subSubject;

  ErpSubject({
    required this.id,
    required this.subjectGroupId,
    required this.name,
    required this.code,
    required this.maxWeeklyClass,
    this.subjectType,
    this.subSubject,
  });

  bool get isLab => subjectType == 1;
  bool get hasSubSections => subSubject != null && subSubject!.isNotEmpty;

  factory ErpSubject.fromJson(Map<String, dynamic> json) {
    return ErpSubject(
      id: json['id'] ?? 0,
      subjectGroupId: json['subjectGroupId'] ?? 0,
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      maxWeeklyClass: json['maxWeeklyClass'] ?? 0,
      subjectType: json['subjectType'],
      subSubject: json['subSubject'] != null
          ? (json['subSubject'] as List)
              .map((s) => ErpSubSubject.fromJson(s))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subjectGroupId': subjectGroupId,
      'name': name,
      'code': code,
      'maxWeeklyClass': maxWeeklyClass,
      'subjectType': subjectType,
      'subSubject': subSubject?.map((s) => s.toJson()).toList(),
    };
  }
}

/// ERP Sub-Subject Model (for lab sections)
class ErpSubSubject {
  final int subSubjectId;
  final int subjectId;
  final String subjectBreakName;
  final String subjectBreakCode;

  ErpSubSubject({
    required this.subSubjectId,
    required this.subjectId,
    required this.subjectBreakName,
    required this.subjectBreakCode,
  });

  factory ErpSubSubject.fromJson(Map<String, dynamic> json) {
    return ErpSubSubject(
      subSubjectId: json['subSubjectId'] ?? 0,
      subjectId: json['subjectId'] ?? 0,
      subjectBreakName: json['subjectBreakName'] ?? '',
      subjectBreakCode: json['subjectBreakCode'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'subSubjectId': subSubjectId,
      'subjectId': subjectId,
      'subjectBreakName': subjectBreakName,
      'subjectBreakCode': subjectBreakCode,
    };
  }
}
