import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';
import 'fake_task_repository.dart';

void main() {
  test('lista vacía después de cargar cero tareas', () async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await model.loadTasks();
    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
  });

  test('expone errorMessage cuando getTasks lanza TaskFailure', () async {
    final repo = FakeTaskRepository(
      [],
      failureToThrow: const TaskFailure('Revisa tu conexión a internet.'),
    );
    final model = TasksViewModel(repo);
    await model.loadTasks();
    expect(model.tasks, isEmpty);
    expect(model.errorMessage, 'Revisa tu conexión a internet.');
  });

  test('filtra por título y estado pendiente sin perder la lista original',
      () async {
    final model = TasksViewModel(
      FakeTaskRepository([
        const Task(
          id: 1,
          title: 'Preparar demo',
          description: '',
          priority: 'Alta',
          isCompleted: false,
          userId: 1,
        ),
        const Task(
          id: 2,
          title: 'Demo finalizada',
          description: '',
          priority: 'Media',
          isCompleted: true,
          userId: 1,
        ),
      ]),
    );
    await model.loadTasks();

    model.setQuery('DEMO');
    expect(model.visibleTasks.length, 2);

    model.setOnlyPending(true);
    expect(model.visibleTasks.length, 1);
    expect(model.visibleTasks.first.id, 1);

    model.clearFilters();
    expect(model.visibleTasks.length, 2);
  });
}
