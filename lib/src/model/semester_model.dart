class SemesterModel {
  bool? success;
  List<Semesters>? semesters;

  SemesterModel({this.success, this.semesters});

  SemesterModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['semesters'] != null) {
      semesters = <Semesters>[];
      json['semesters'].forEach((v) {
        semesters!.add(new Semesters.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['success'] = this.success;
    if (this.semesters != null) {
      data['semesters'] = this.semesters!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Semesters {
  String? sId;
  String? name;
  int? number;
  Department? department;
  CreatedBy? createdBy;
  String? createdAt;
  String? updatedAt;
  int? iV;

  Semesters(
      {this.sId,
        this.name,
        this.number,
        this.department,
        this.createdBy,
        this.createdAt,
        this.updatedAt,
        this.iV});

  Semesters.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    name = json['name'];
    number = json['number'];
    department = json['department'] != null
        ? new Department.fromJson(json['department'])
        : null;
    createdBy = json['createdBy'] != null
        ? new CreatedBy.fromJson(json['createdBy'])
        : null;
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    data['name'] = this.name;
    data['number'] = this.number;
    if (this.department != null) {
      data['department'] = this.department!.toJson();
    }
    if (this.createdBy != null) {
      data['createdBy'] = this.createdBy!.toJson();
    }
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['__v'] = this.iV;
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
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    data['name'] = this.name;
    data['code'] = this.code;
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
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    data['adminName'] = this.adminName;
    data['email'] = this.email;
    return data;
  }
}
