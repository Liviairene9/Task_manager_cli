import 'package:test/test.dart';

import 'package:task_manager_cli/exceptions/task_exceptions.dart';
import 'package:task_manager_cli/models/task.dart';
import 'package:task_manager_cli/services/task_manager.dart';

import '../helpers/in_memory_task_repository.dart';

void main() {
  late TaskManager manager;

  setUp(() {
    manager = TaskManager(InMemoryTaskRepository());
  });

  test('addTask crée une NormalTask avec les bonnes valeurs', () {
    final task = manager.addTask(title: 'Réviser Dart', priority: Priority.medium);

    expect(task.title, 'Réviser Dart');
    expect(task.priority, Priority.medium);
    expect(task.isDone, false);
    expect(task, isA<NormalTask>());
  });

  test('addTask avec urgent: true crée une UrgentTask forcée en priorité high', () {
    final task = manager.addTask(
      title: 'Serveur en panne',
      priority: Priority.low, // ignoré car urgent
      urgent: true,
    );

    expect(task, isA<UrgentTask>());
    expect(task.priority, Priority.high);
  });

  test('addTask avec un titre vide lève InvalidTaskException', () {
    expect(
      () => manager.addTask(title: '   ', priority: Priority.low),
      throwsA(isA<InvalidTaskException>()),
    );
  });

  test('markAsDone marque bien la tâche comme terminée', () {
    final task = manager.addTask(title: 'Lire un livre', priority: Priority.low);
    manager.markAsDone(task.id);

    final updated = manager.listTasks().firstWhere((t) => t.id == task.id);
    expect(updated.isDone, true);
  });

  test('markAsDone sur un id inconnu lève TaskNotFoundException', () {
    expect(
      () => manager.markAsDone('id_inexistant'),
      throwsA(isA<TaskNotFoundException>()),
    );
  });

  test('deleteTask retire bien la tâche du repository', () {
    final task = manager.addTask(title: 'À supprimer', priority: Priority.medium);
    manager.deleteTask(task.id);

    expect(manager.listTasks().any((t) => t.id == task.id), false);
  });

  test('listTasks trie par priorité décroissante (high, medium, low)', () {
    manager.addTask(title: 'Basse', priority: Priority.low);
    manager.addTask(title: 'Haute', priority: Priority.high);
    manager.addTask(title: 'Moyenne', priority: Priority.medium);

    final sorted = manager.listTasks(sortBy: SortBy.priority);

    expect(sorted[0].priority, Priority.high);
    expect(sorted[1].priority, Priority.medium);
    expect(sorted[2].priority, Priority.low);
  });
}
