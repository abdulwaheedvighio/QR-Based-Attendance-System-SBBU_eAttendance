class SubjectModel {
  bool? success;
  int? total;
  List<Subjects>? subjects;

  SubjectModel({this.success, this.total, this.subjects});

  SubjectModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    total = json['total'];
    if (json['subjects'] != null) {
      subjects = <Subjects>[];
      json['subjects'].forEach((v) {
        subjects!.add(Subjects.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['success'] = success;
    data['total'] = total;
    if (subjects != null) {
      data['subjects'] = subjects!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Subjects {
  String? sId;
  String? name;
  String? code;
  Department? department;
  Semester? semester;
  AssignedTeacher? assignedTeacher;
  String? description;
  CreatedBy? createdBy;
  String? createdAt;
  String? updatedAt;
  int? iV;

  Subjects({
    this.sId,
    this.name,
    this.code,
    this.department,
    this.semester,
    this.assignedTeacher,
    this.description,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.iV,
  });

  Subjects.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    name = json['name'];
    code = json['code'];
    department = json['department'] != null ? Department.fromJson(json['department']) : null;
    semester = json['semester'] != null ? Semester.fromJson(json['semester']) : null;
    assignedTeacher = json['assignedTeacher'] != null ? AssignedTeacher.fromJson(json['assignedTeacher']) : null;
    description = json['description'];
    createdBy = json['createdBy'] != null ? CreatedBy.fromJson(json['createdBy']) : null;
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['_id'] = sId;
    data['name'] = name;
    data['code'] = code;
    if (department != null) data['department'] = department!.toJson();
    if (semester != null) data['semester'] = semester!.toJson();
    if (assignedTeacher != null) data['assignedTeacher'] = assignedTeacher!.toJson();
    data['description'] = description;
    if (createdBy != null) data['createdBy'] = createdBy!.toJson();
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = iV;
    return data;
  }
}

class Department {
  String? sId;
  String? name;
  String? code;

  Department({this.sId, this.name, this.code});

  Department.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    name = json['name'];
    code = json['code'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['_id'] = sId;
    data['name'] = name;
    data['code'] = code;
    return data;
  }
}

class Semester {
  String? sId;
  String? name;
  int? number;

  Semester({this.sId, this.name, this.number});

  Semester.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    name = json['name'];
    number = json['number'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['_id'] = sId;
    data['name'] = name;
    data['number'] = number;
    return data;
  }
}

class AssignedTeacher {
  String? sId;
  String? teacherName;
  String? email;

  AssignedTeacher({this.sId, this.teacherName, this.email});

  AssignedTeacher.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    teacherName = json['teacherName'];
    email = json['email'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['_id'] = sId;
    data['teacherName'] = teacherName;
    data['email'] = email;
    return data;
  }
}

class CreatedBy {
  String? sId;
  String? adminName;
  String? email;

  CreatedBy({this.sId, this.adminName, this.email});

  CreatedBy.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    adminName = json['adminName'];
    email = json['email'];
  }

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    data['_id'] = sId;
    data['adminName'] = adminName;
    data['email'] = email;
    return data;
  }
}
