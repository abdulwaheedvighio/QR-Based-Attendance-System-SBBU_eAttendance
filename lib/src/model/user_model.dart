class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final String? rollNumber; // only for student
  final String? department; // only for student
  final String? semester; // only for student
  final String? qualification; // only for teacher
  final int? experience; // only for teacher
  final List<String>? subjects; // only for teacher
  final String? facultyMember; // only for teacher
  final String? phoneNumber;
  final String? address;
  final String? profileImage;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.rollNumber,
    this.department,
    this.semester,
    this.qualification,
    this.experience,
    this.subjects,
    this.facultyMember,
    this.phoneNumber,
    this.address,
    this.profileImage,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json["_id"]?.toString() ?? json["id"]?.toString() ?? "",
      name: json["name"] ??
          json["studentName"] ??
          json["teacherName"] ??
          json["adminName"] ??
          "",
      email: json["email"] ?? "",
      role: json["role"] ?? "",
      rollNumber: json["rollNumber"],
      department: json["department"],
      semester: json["semester"],
      qualification: json["qualification"],
      experience: json["experience"] is int
          ? json["experience"]
          : int.tryParse(json["experience"]?.toString() ?? ""),
      subjects: (json["subjects"] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      facultyMember: json["facultyMember"],
      phoneNumber: json["phoneNumber"],
      address: json["address"],
      profileImage: json["profileImage"],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "_id": id,
      "name": name,
      "email": email,
      "role": role,
      "rollNumber": rollNumber,
      "department": department,
      "semester": semester,
      "qualification": qualification,
      "experience": experience,
      "subjects": subjects,
      "facultyMember": facultyMember,
      "phoneNumber": phoneNumber,
      "address": address,
      "profileImage": profileImage,
    };
  }
}
