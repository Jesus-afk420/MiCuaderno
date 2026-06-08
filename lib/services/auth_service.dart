import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import '../models/user.dart';
import '../models/classroom.dart';

class AuthService extends ChangeNotifier {
  
  final List<User> _users = [];
  final List<Classroom> _classes = [];
  User? _currentUser;

  AuthService() {
    _loadData();
  }

  Future<void> _loadData() async {
    // Intentar cargar datos iniciales desde assets si existen.
    try {
      await rootBundle.loadString('assets/users.json');
      // Por ahora no parseamos el JSON; se mantiene en memoria.
    } catch (_) {
      // Ignorar si no existe el asset en este entorno.
    }
  }

  Future<bool> register(String email, String name, UserType type) async {
    // Verificar si el email ya existe
    if (_users.any((user) => user.email == email)) {
      return false;
    }

    final newUser = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      email: email,
      name: name,
      type: type,
    );

    _users.add(newUser);
    _currentUser = newUser;
    notifyListeners();
    return true;
  }

  Future<bool> login(String email) async {
    final user = _users.firstWhere(
      (user) => user.email == email,
      orElse: () => throw Exception('Usuario no encontrado'),
    );
    
    _currentUser = user;
    notifyListeners();
    return true;
  }

  User? get currentUser => _currentUser;

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  Future<String> createClass(String name, String teacherId, String teacherName) async {
    final code = _generateCode();
    final newClass = Classroom(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      teacherId: teacherId,
      teacherName: teacherName,
      code: code,
      createdAt: DateTime.now(),
    );

    _classes.add(newClass);
    notifyListeners();
    
    // Actualizar el usuario profesor
    final teacherIndex = _users.indexWhere((u) => u.id == teacherId);
    if (teacherIndex != -1) {
      _users[teacherIndex].createdClasses.add(newClass.id);
    }
    
    return code;
  }

  String _generateCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    String code = '';
    for (int i = 0; i < 6; i++) {
      code += chars[DateTime.now().millisecondsSinceEpoch % chars.length];
    }
    return code;
  }

  Future<bool> joinClass(String code, String studentId) async {
    final classroom = _classes.firstWhere(
      (c) => c.code == code,
      orElse: () => throw Exception('Clase no encontrada'),
    );

    if (!classroom.students.contains(studentId)) {
      classroom.students.add(studentId);
      notifyListeners();
      
      // Actualizar usuario estudiante
      final studentIndex = _users.indexWhere((u) => u.id == studentId);
      if (studentIndex != -1) {
        _users[studentIndex].enrolledClasses.add(classroom.id);
      }
      
      return true;
    }
    
    return false;
  }

  List<Classroom> getTeacherClasses(String teacherId) {
    return _classes.where((c) => c.teacherId == teacherId).toList();
  }

  List<Classroom> getStudentClasses(String studentId) {
    final studentIndex = _users.indexWhere((u) => u.id == studentId);
    if (studentIndex == -1) return [];
    final student = _users[studentIndex];
    return _classes.where((c) => student.enrolledClasses.contains(c.id)).toList();
  }

  Classroom? getClassById(String id) {
    try {
      return _classes.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }
}
