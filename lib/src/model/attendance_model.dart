class AttendanceModel {
  final String? id;
  final StudentData? student;
  final TeacherData? teacher;
  final SubjectData? subject;
  final SemesterData? semester; // ✅ Add this
  final String? name;
  final String? rollNumber;
  final String? department;
  final String? status;
  final String? date;
  final String? time;
  final String? remarks;
  final String? selfieImageUrl;
  final String? qrCodeToken;
  final double? percentage;

  AttendanceModel({
    this.id,
    this.student,
    this.teacher,
    this.subject,
    this.semester, // ✅ include in constructor
    this.name,
    this.rollNumber,
    this.department,
    this.status,
    this.date,
    this.time,
    this.remarks,
    this.selfieImageUrl,
    this.qrCodeToken,
    this.percentage,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['_id'],
      student: json['student'] != null
          ? StudentData.fromJson(json['student'])
          : null,
      teacher: json['teacher'] != null
          ? TeacherData.fromJson(json['teacher'])
          : null,
      subject: json['subject'] is Map
          ? SubjectData.fromJson(json['subject'])
          : SubjectData(
        id: json['subject'],
        name: json['subjectName'],
      ),
      semester: json['semester'] != null // ✅ Parse semester
          ? SemesterData.fromJson(json['semester'])
          : null,
      name: json['name'] ?? json['studentName'],
      rollNumber: json['rollNumber'],
      department: json['department'],
      status: json['status'],
      date: json['date'],
      time: json['time'],
      remarks: json['remarks'],
      selfieImageUrl: json['selfieImageUrl'],
      qrCodeToken: json['qrCodeToken'],
      percentage: json['percentage'] != null
          ? (json['percentage'] as num).toDouble()
          : null,
    );
  }
}

class StudentData {
  final String? id;
  final String? studentName;
  final String? rollNumber;

  StudentData({this.id, this.studentName, this.rollNumber});

  factory StudentData.fromJson(Map<String, dynamic> json) {
    return StudentData(
      id: json['_id'],
      studentName: json['studentName'] ?? json['name'],
      rollNumber: json['rollNumber'],
    );
  }
}

class TeacherData {
  final String? id;
  final String? teacherName;
  final String? email;
  final String? facultyMember;

  TeacherData({this.id, this.teacherName, this.email, this.facultyMember});

  factory TeacherData.fromJson(Map<String, dynamic> json) {
    return TeacherData(
      id: json['_id'],
      teacherName: json['teacherName'] ?? json['name'],
      email: json['email'],
      facultyMember: json['facultyMember'],
    );
  }
}

class SubjectData {
  final String? id;
  final String? title;
  final String? name;

  SubjectData({this.id, this.title, this.name});

  factory SubjectData.fromJson(Map<String, dynamic> json) {
    return SubjectData(
      id: json['_id'] ?? json['id'],
      title: json['title'],
      name: json['name'] ?? json['subjectName'], // ✅ fallback support
    );
  }
}


class SemesterData {
  final String? id;
  final String? name;
  final int? number;
  final String? title;

  SemesterData({this.id, this.name, this.number, this.title});

  factory SemesterData.fromJson(Map<String, dynamic> json) {
    return SemesterData(
      id: json['_id'],
      name: json['name'],
      number: json['number'],
      title: json['title'],
    );
  }
}
