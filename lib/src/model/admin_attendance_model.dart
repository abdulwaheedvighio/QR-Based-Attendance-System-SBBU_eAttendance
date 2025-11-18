class AdminAttendanceModel {
  final String? studentId;
  final StudentData? student;        // Nested StudentData
  final DepartmentData? department;  // Nested DepartmentData (id + name)
  final SemesterData? semester;      // Nested SemesterData
  final SubjectData? subject;        // Nested SubjectData (optional)
  final int? totalClasses;
  final int? attended;
  final int? absent;
  final double? percentage;

  AdminAttendanceModel({
    this.studentId,
    this.student,
    this.department,
    this.semester,
    this.subject,
    this.totalClasses,
    this.attended,
    this.absent,
    this.percentage,
  });

  factory AdminAttendanceModel.fromJson(Map<String, dynamic> json) {
    return AdminAttendanceModel(
      studentId: json['studentId'],
      // ✅ Parse top-level studentName & rollNumber
      student: StudentData(
        id: json['studentId'],
        studentName: json['studentName'] ?? '',
        rollNumber: json['rollNumber'] ?? '',
      ),
      department: json['department'] != null
          ? DepartmentData.fromJson(json['department'])
          : null,
      semester: json['semester'] != null
          ? SemesterData.fromJson(json['semester'])
          : null,
      subject: json['subject'] != null
          ? SubjectData.fromJson(json['subject'])
          : (json['subjectName'] != null
          ? SubjectData(id: null, name: json['subjectName'])
          : null),
      totalClasses: json['totalClasses'] ?? 0,
      attended: json['attended'] ?? 0,
      absent: json['absent'] ?? 0,
      percentage: json['percentage'] != null
          ? double.tryParse(json['percentage'].toString())
          : 0.0,
    );
  }
}

// ✅ Nested Student model
class StudentData {
  final String? id;
  final String? studentName;
  final String? rollNumber;

  StudentData({this.id, this.studentName, this.rollNumber});
}

// ✅ Nested Semester model
class SemesterData {
  final String? id;
  final String? name;
  final int? number;
  final String? title;

  SemesterData({this.id, this.name, this.number, this.title});

  factory SemesterData.fromJson(Map<String, dynamic> json) {
    return SemesterData(
      id: json['_id'] ?? json['id'],
      name: json['name'],
      number: json['number'],
      title: json['title'],
    );
  }
}

// ✅ Nested Subject model
class SubjectData {
  final String? id;
  final String? name;
  final String? title;

  SubjectData({this.id, this.name, this.title});

  factory SubjectData.fromJson(Map<String, dynamic> json) {
    return SubjectData(
      id: json['_id'] ?? json['id'],
      name: json['name'] ?? json['subjectName'],
      title: json['title'],
    );
  }
}

// ✅ Minimal Department model
class DepartmentData {
  final String? id;
  final String? name;

  DepartmentData({this.id, this.name});

  factory DepartmentData.fromJson(Map<String, dynamic> json) {
    return DepartmentData(
      id: json['_id'] ?? json['id'],
      name: json['name'],
    );
  }
}
