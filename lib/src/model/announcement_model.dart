class AnnouncementModel {
  final String id;
  final String title;
  final String message;
  final String targetType; // 'All' or 'Teacher'
  final List<String> targetTeacherIds; // For specific teachers
  final CreatedBy? createdBy;
  final DateTime createdAt;

  AnnouncementModel({
    required this.id,
    required this.title,
    required this.message,
    required this.targetType,
    required this.targetTeacherIds,
    this.createdBy,
    required this.createdAt,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['_id'] ?? "",
      title: json['title'] ?? "",
      message: json['message'] ?? "",
      targetType: json['targetType'] ?? "All",
      targetTeacherIds: json['targetTeacherIds'] != null
          ? List<String>.from(json['targetTeacherIds'].map((e) => e.toString()))
          : [],
      createdBy: json['createdBy'] != null
          ? CreatedBy.fromJson(json['createdBy'])
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "title": title,
      "message": message,
      "targetType": targetType,
      "targetTeacherIds": targetTeacherIds,
      "createdBy": createdBy?.toJson(),
      "createdAt": createdAt.toIso8601String(),
    };
  }
}

class CreatedBy {
  final String id;
  final String name;
  final String email;
  final String role;

  CreatedBy({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory CreatedBy.fromJson(Map<String, dynamic> json) {
    return CreatedBy(
      id: json['_id'] ?? "",
      name: json['name'] ?? "",
      email: json['email'] ?? "",
      role: json['role'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "name": name,
      "email": email,
      "role": role,
    };
  }
}
