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

  void _logParsedData() {
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('📦 FINAL PARSED ErpUser Object:');
    print('   Name: $fullName');
    print('   Batch/Section: ${sectionName ?? "NULL"}');
    print('   Semester: ${semester ?? "NULL"}');
    print('   BatchName: ${batchName ?? "NULL"}');
    print('   Subjects: ${subjects?.length ?? "NULL"} items');
    if (subjects != null && subjects!.isNotEmpty) {
      print('   First subject: ${subjects![0].name}');
    }
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  }

  ErpUser copyWith({
    int? userId,
    String? loginName,
    String? firstName,
    String? middleName,
    String? lastName,
    String? email,
    String? admissionNumber,
    String? rollNumber,
    int? courseId,
    int? batchId,
    String? batchName,
    String? sectionName,
    int? semester,
    String? fatherName,
    String? motherName,
    String? gender,
    String? dob,
    String? address,
    String? smsMobileNumber,
    String? parentMobileNumber,
    String? religion,
    String? aadhaarNumber,
    String? courseName,
    List<ErpSubject>? subjects,
  }) {
    return ErpUser(
      userId: userId ?? this.userId,
      loginName: loginName ?? this.loginName,
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      admissionNumber: admissionNumber ?? this.admissionNumber,
      rollNumber: rollNumber ?? this.rollNumber,
      courseId: courseId ?? this.courseId,
      batchId: batchId ?? this.batchId,
      batchName: batchName ?? this.batchName,
      sectionName: sectionName ?? this.sectionName,
      semester: semester ?? this.semester,
      fatherName: fatherName ?? this.fatherName,
      motherName: motherName ?? this.motherName,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      address: address ?? this.address,
      smsMobileNumber: smsMobileNumber ?? this.smsMobileNumber,
      parentMobileNumber: parentMobileNumber ?? this.parentMobileNumber,
      religion: religion ?? this.religion,
      aadhaarNumber: aadhaarNumber ?? this.aadhaarNumber,
      courseName: courseName ?? this.courseName,
      subjects: subjects ?? this.subjects,
    );
  }

  factory ErpUser.fromJson(Map<String, dynamic> json) {
    print('📥 Deserializing ErpUser from JSON');
    print('   Keys in JSON: ${json.keys.take(15).toList()}');
    
    // Try to parse userDetails JSON string if it exists
    Map<String, dynamic>? userDetailsData;
    if (json['userDetails'] != null && json['userDetails'] is String) {
      try {
        userDetailsData = jsonDecode(json['userDetails'] as String);
        print('📋 Parsed userDetails JSON string');
      } catch (e) {
        print('Failed to parse userDetails: $e');
      }
    }
    
    // Get full batch string (e.g., "2ND Year_III Sem_ CS & IT-2 [2024-28]_ODD")
    String? fullBatch;
    if (userDetailsData?['selectedBatch'] != null) {
      fullBatch = userDetailsData!['selectedBatch'].toString();
      print('   📊 API DATA - selectedBatch: "$fullBatch"');
    } else {
      print('   ⚠️ No selectedBatch in userDetails');
    }
    
    // Extract semester from selectedSemester (e.g., "Sem-3")
    int? extractedSemester;
    if (userDetailsData?['selectedSemester'] != null) {
      final semStr = userDetailsData!['selectedSemester'].toString();
      print('   📊 API DATA - selectedSemester: "$semStr"');
      final match = RegExp(r'(\d+)').firstMatch(semStr);
      if (match != null) {
        extractedSemester = int.tryParse(match.group(0)!);
        print('   ✅ EXTRACTED semester: $extractedSemester');
      } else {
        print('   ❌ Could not extract semester number');
      }
    } else {
      print('   ⚠️ No selectedSemester in userDetails');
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
      batchName: json['batchName'] ?? fullBatch,
      sectionName: json['sectionName'] ?? fullBatch,
      semester: json['semester'] != null ? int.tryParse(json['semester'].toString()) : extractedSemester,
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
      subjects: _parseSubjects(json),
    ).._logParsedData();
  }
  
  static List<ErpSubject>? _parseSubjects(Map<String, dynamic> json) {
    // Try multiple possible field names
    final possibleFields = ['stuSubjectList', 'normalSubjectsList', 'subjectList', 'subjects'];
    
    print('🔍 Checking for subjects in API response...');
    print('   Available top-level keys sample: ${json.keys.take(10).toList()}');
    
    for (final field in possibleFields) {
      if (json[field] != null) {
        print('   Found field: $field (${json[field].runtimeType})');
        if (json[field] is List) {
          final list = json[field] as List;
          print('✅ Parsing $field with ${list.length} items');
          final subjects = list
              .map((s) {
                final subjectName = s['name'] ?? s['subjectName'] ?? 'Unknown';
                final subjectCode = s['code'] ?? s['subjectCode'] ?? '?';
                print('   📚 Subject: $subjectName ($subjectCode)');
                return ErpSubject.fromJson(s);
              })
              .toList();
          print('✅ Successfully parsed ${subjects.length} subjects');
          return subjects;
        } else {
          print('   ⚠️ Field $field exists but is not a List: ${json[field].runtimeType}');
        }
      }
    }
    
    print('⚠️ No subjects found in any expected field');
    return null;
  }

  Map<String, dynamic> toJson() {
    final json = {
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
      'stuSubjectList': subjects?.map((s) => s.toJson()).toList(),
    };
    print('💾 Serializing user to JSON:');
    print('   Name: $firstName $lastName');
    print('   Subjects count: ${subjects?.length ?? 0}');
    return json;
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
