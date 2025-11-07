class StudentModel {
  bool? success;
  int? count;
  List<Students>? students;

  StudentModel({this.success, this.count, this.students});

  StudentModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    count = json['count'];
    if (json['students'] != null) {
      students = <Students>[];
      json['students'].forEach((v) {
        students!.add(Students.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['count'] = count;
    if (students != null) {
      data['students'] = students!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Students {
  String? sId;
  String? studentName;
  String? email;
  String? rollNumber;
  String? department; // Now always String (name only)
  String? semester;   // Now always String (name only)
  String? phoneNumber;
  String? address;
  String? profileImage;
  String? role;
  String? createdAt;
  String? updatedAt;
  int? iV;

  Students({
    this.sId,
    this.studentName,
    this.email,
    this.rollNumber,
    this.department,
    this.semester,
    this.phoneNumber,
    this.address,
    this.profileImage,
    this.role,
    this.createdAt,
    this.updatedAt,
    this.iV,
  });

  Students.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    studentName = json['studentName'];
    email = json['email'];
    rollNumber = json['rollNumber'];

    // ✅ smart parsing (only take department.name or semester.name)
    if (json['department'] is Map) {
      department = json['department']['name'] ?? 'N/A';
    } else {
      department = json['department']?.toString();
    }

    if (json['semester'] is Map) {
      semester = json['semester']['name'] ?? 'N/A';
    } else {
      semester = json['semester']?.toString();
    }

    phoneNumber = json['phoneNumber'];
    address = json['address'];
    profileImage = json['profileImage'];
    role = json['role'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['_id'] = sId;
    data['studentName'] = studentName;
    data['email'] = email;
    data['rollNumber'] = rollNumber;
    data['department'] = department;
    data['semester'] = semester;
    data['phoneNumber'] = phoneNumber;
    data['address'] = address;
    data['profileImage'] = profileImage;
    data['role'] = role;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    return data;
  }
}
