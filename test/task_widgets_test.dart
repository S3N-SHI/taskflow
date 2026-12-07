import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/core/user_preferences.dart';
import 'package:taskflow/features/tasks/presentation/task_form_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';
import 'fake_task_repository.dart';

class FakeUserPreferences implements UserPreferences {
  String _name = 'Estudiante';

  @override
  Future<String> readName() async => _name;

  @override
  Future<void> saveName(String name) async {
    _name = name.trim();
  }
}

void main() {
  testWidgets('formulario pide un título obligatorio', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TaskFormScreen()));
    await tester.tap(find.text('Guardar'));
    await tester.pump();
    expect(find.text('El título es obligatorio.'), findsOneWidget);
  });

  testWidgets('lista muestra estado vacío y estado de error sin red',
      (tester) async {
    final emptyModel = TasksViewModel(FakeTaskRepository([]));
    await emptyModel.loadTasks();
    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: emptyModel,
        child: MaterialApp(
          home: TaskListScreen(preferences: FakeUserPreferences()),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Todavía no hay tareas para mostrar.'), findsOneWidget);

    final errorModel = TasksViewModel(
      FakeTaskRepository(
        [],
        failureToThrow: const TaskFailure('Revisa tu conexión a internet.'),
      ),
    );
    await errorModel.loadTasks();
    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: errorModel,
        child: MaterialApp(
          home: TaskListScreen(preferences: FakeUserPreferences()),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Revisa tu conexión a internet.'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });
}
