class User {
  final String id;
  final String email;
  final String name;
  final UserType type;
  final List<String> enrolledClasses;
  final List<String> createdClasses;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.type,
    this.enrolledClasses = const [],
    this.createdClasses = const [],
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'name': name,
    'type': type.toString(),
    'enrolledClasses': enrolledClasses,
    'createdClasses': createdClasses,
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    email: json['email'],
    name: json['name'],
    type: json['type'] == 'UserType.student' ? UserType.student : UserType.teacher,
    enrolledClasses: List<String>.from(json['enrolledClasses'] ?? []),
    createdClasses: List<String>.from(json['createdClasses'] ?? []),
  );
}

enum UserType {
  student,
  teacher,
}
