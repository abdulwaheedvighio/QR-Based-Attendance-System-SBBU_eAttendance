class TeacherModel {
  bool? success;
  int? count;
  List<Teachers>? teachers;

  TeacherModel({this.success, this.count, this.teachers});

  TeacherModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    count = json['count'];
    if (json['teachers'] != null) {
      teachers = <Teachers>[];
      json['teachers'].forEach((v) {
        teachers!.add(new Teachers.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['success'] = this.success;
    data['count'] = this.count;
    if (this.teachers != null) {
      data['teachers'] = this.teachers!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Teachers {
  String? sId;
  String? teacherName;
  String? email;
  String? facultyMember;
  String? phoneNumber;
  String? address;
  String? profileImage;
  String? qualification;
  List<String>? subjects;
  String? role;
  String? createdAt;
  String? updatedAt;
  int? iV;

  Teachers(
      {this.sId,
        this.teacherName,
        this.email,
        this.facultyMember,
        this.phoneNumber,
        this.address,
        this.profileImage,
        this.qualification,
        this.subjects,
        this.role,
        this.createdAt,
        this.updatedAt,
        this.iV});

  Teachers.fromJson(Map<String, dynamic> json) {
    sId = json['_id'];
    teacherName = json['teacherName'];
    email = json['email'];
    facultyMember = json['facultyMember'];
    phoneNumber = json['phoneNumber'];
    address = json['address'];
    profileImage = json['profileImage'];
    qualification = json['qualification'];
    subjects = json['subjects'].cast<String>();
    role = json['role'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    iV = json['__v'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['_id'] = this.sId;
    data['teacherName'] = this.teacherName;
    data['email'] = this.email;
    data['facultyMember'] = this.facultyMember;
    data['phoneNumber'] = this.phoneNumber;
    data['address'] = this.address;
    data['profileImage'] = this.profileImage;
    data['qualification'] = this.qualification;
    data['subjects'] = this.subjects;
    data['role'] = this.role;
    data['createdAt'] = this.createdAt;
    data['updatedAt'] = this.updatedAt;
    data['__v'] = this.iV;
    return data;
  }
}
