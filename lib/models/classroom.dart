class Classroom {
  final String id;
  final String name;
  final String teacherId;
  final String teacherName;
  final String code;
  final List<String> students;
  final DateTime createdAt;

  Classroom({
    required this.id,
    required this.name,
    required this.teacherId,
    required this.teacherName,
    required this.code,
    this.students = const [],
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'teacherId': teacherId,
    'teacherName': teacherName,
    'code': code,
    'students': students,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Classroom.fromJson(Map<String, dynamic> json) => Classroom(
    id: json['id'],
    name: json['name'],
    teacherId: json['teacherId'],
    teacherName: json['teacherName'],
    code: json['code'],
    students: List<String>.from(json['students']),
    createdAt: DateTime.parse(json['createdAt']),
  );
}
