import '../exceptions/task_exceptions.dart';
import '../models/task.dart';
import '../repository/repository.dart';

enum SortBy { priority, deadline }

/// Logique métier de l'application. Dépend de l'abstraction Repository<Task>,
/// pas d'une implémentation concrète : on pourrait lui donner un
/// JsonTaskRepository en production et un faux repository en mémoire en test.
class TaskManager {
  final Repository<Task> _repository;

  TaskManager(this._repository);

  Task addTask({
    required String title,
    required Priority priority,
    DateTime? deadline,
    bool urgent = false,
  }) {
    if (title.trim().isEmpty) {
      throw InvalidTaskException('Le titre ne peut pas être vide');
    }

    // Id basé sur l'horloge : reste unique même entre deux lancements du CLI.
    final id = DateTime.now().microsecondsSinceEpoch.toString();

    final task = urgent
        ? UrgentTask(id: id, title: title, deadline: deadline)
        : NormalTask(id: id, title: title, priority: priority, deadline: deadline);

    _repository.add(task);
    return task;
  }

  List<Task> listTasks({SortBy sortBy = SortBy.priority}) {
    final tasks = _repository.getAll().toList();

    if (sortBy == SortBy.priority) {
      tasks.sort(); // utilise Task.compareTo() -> high d'abord
    } else {
      tasks.sort((a, b) {
        if (a.deadline == null && b.deadline == null) return 0;
        if (a.deadline == null) return 1;
        if (b.deadline == null) return -1;
        return a.deadline!.compareTo(b.deadline!);
      });
    }
    return tasks;
  }

  void markAsDone(String id) {
    final task = _repository.getById(id);
    if (task == null) throw TaskNotFoundException(id);
    task.markAsDone();
    _repository.update(task);
  }

  void deleteTask(String id) {
    // JsonTaskRepository.delete() lève déjà TaskNotFoundException si absent.
    _repository.delete(id);
  }
}
