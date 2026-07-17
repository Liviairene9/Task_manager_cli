import 'package:task_manager_cli/exceptions/task_exceptions.dart';
import 'package:task_manager_cli/models/task.dart';
import 'package:task_manager_cli/repository/repository.dart';

/// Faux repository en mémoire, utilisé uniquement par les tests.
/// Implémente la même interface générique `Repository<Task>` que
/// `JsonTaskRepository`, ce qui permet de tester toute la logique métier
/// (TaskManager) sans jamais toucher au disque.
class InMemoryTaskRepository implements Repository<Task> {
  final List<Task> _tasks = [];

  @override
  List<Task> getAll() => List.unmodifiable(_tasks);

  @override
  Task? getById(String id) {
    for (final t in _tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  @override
  void add(Task item) => _tasks.add(item);

  @override
  void update(Task item) {
    final index = _tasks.indexWhere((t) => t.id == item.id);
    if (index == -1) throw TaskNotFoundException(item.id);
    _tasks[index] = item;
  }

  @override
  void delete(String id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) throw TaskNotFoundException(id);
    _tasks.removeAt(index);
  }
}
