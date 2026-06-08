import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../widgets/class_card.dart';

class StudentHome extends StatefulWidget {
  const StudentHome({super.key});

  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {
  final _classCodeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final currentUser = authService.currentUser;
    if (currentUser == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => Navigator.pushReplacementNamed(context, '/'));
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final enrolledClasses = authService.getStudentClasses(currentUser.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Clases'),
        backgroundColor: Colors.blue.shade700,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              authService.logout();
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade50, Colors.white],
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        '¡Bienvenido, ${currentUser.name}!',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Únete a una clase usando el código',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 15),
                      ElevatedButton.icon(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (dialogContext) {
                              return AlertDialog(
                                title: const Text('Unirse a Clase'),
                                content: TextField(
                                  controller: _classCodeController,
                                  decoration: const InputDecoration(
                                    labelText: 'Código de la clase',
                                    hintText: 'Ej: ABC123',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(dialogContext);
                                    },
                                    child: const Text('Cancelar'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () async {
                                      final code = _classCodeController.text.toUpperCase();
                                      if (code.isEmpty) return;

                                      final navigator = Navigator.of(dialogContext);
                                      final messenger = ScaffoldMessenger.of(context);

                                      try {
                                        final success = await authService.joinClass(code, currentUser.id);
                                        if (success) {
                                          navigator.pop();
                                          _classCodeController.clear();
                                          if (mounted) setState(() {});
                                          messenger.showSnackBar(
                                            const SnackBar(content: Text('¡Te has unido a la clase exitosamente!')),
                                          );
                                        } else {
                                          messenger.showSnackBar(
                                            const SnackBar(content: Text('No se pudo unir a la clase')),
                                          );
                                        }
                                      } catch (e) {
                                        messenger.showSnackBar(
                                          const SnackBar(content: Text('Error: Código inválido')),
                                        );
                                      }
                                    },
                                    child: const Text('Unirse'),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        icon: const Icon(Icons.add_circle),
                        label: const Text('Unirse a Clase'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: enrolledClasses.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.class_, size: 80, color: Colors.grey),
                          const SizedBox(height: 16),
                          const Text(
                            'No estás inscrito en ninguna clase',
                            style: TextStyle(fontSize: 18, color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Usa el código para unirte a una clase',
                            style: TextStyle(color: Colors.grey.shade500),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: enrolledClasses.length,
                      itemBuilder: (context, index) {
                        final classroom = enrolledClasses[index];
                        return ClassCard(
                          classroom: classroom,
                          userType: 'student',
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(classroom.name),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Profesor: ${classroom.teacherName}'),
                                    const SizedBox(height: 8),
                                    Text('Código: ${classroom.code}'),
                                    const SizedBox(height: 8),
                                    Text('Creada: ${classroom.createdAt.day}/${classroom.createdAt.month}/${classroom.createdAt.year}'),
                                    const SizedBox(height: 8),
                                    Text('Estudiantes: ${classroom.students.length}'),
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cerrar'),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
