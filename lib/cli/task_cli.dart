import 'dart:io';

import '../exceptions/task_exceptions.dart';
import '../models/task.dart';
import '../services/task_manager.dart';

/// Encapsule toute la boucle d'interaction du CLI. `bin/main.dart` ne fait
/// plus que construire les dépendances et appeler `TaskCli(...).run()`.
class TaskCli {
  final TaskManager _manager;

  TaskCli(this._manager);

  void run() {
    var running = true;
    while (running) {
      _printMenu();
      final choice = stdin.readLineSync()?.trim();

      switch (choice) {
        case '1':
          _addTask();
          break;
        case '2':
          _listTasks();
          break;
        case '3':
          _markDone();
          break;
        case '4':
          _deleteTask();
          break;
        case '5':
          running = false;
          print('Au revoir !');
          break;
        default:
          print('Choix invalide.\n');
      }
    }
  }

  void _printMenu() {
    print('''
=== Gestionnaire de tâches ===
1. Ajouter une tâche
2. Lister les tâches
3. Marquer une tâche comme terminée
4. Supprimer une tâche
5. Quitter
Choix :''');
  }

  void _addTask() {
    stdout.write('Titre : ');
    final title = stdin.readLineSync() ?? '';

    stdout.write('Urgente ? (o/n) : ');
    final isUrgent = (stdin.readLineSync() ?? '').trim().toLowerCase() == 'o';

    var priority = Priority.medium;
    if (!isUrgent) {
      stdout.write('Priorité (low/medium/high) : ');
      final input = (stdin.readLineSync() ?? 'medium').trim().toLowerCase();
      priority = Priority.values.firstWhere(
        (p) => p.name == input,
        orElse: () => Priority.medium,
      );
    }

    stdout.write('Échéance (AAAA-MM-JJ, ou vide) : ');
    final dateInput = (stdin.readLineSync() ?? '').trim();
    DateTime? deadline;
    if (dateInput.isNotEmpty) {
      try {
        deadline = DateTime.parse(dateInput);
      } catch (_) {
        print('Date invalide, ignorée.');
      }
    }

    try {
      final task = _manager.addTask(
        title: title,
        priority: priority,
        deadline: deadline,
        urgent: isUrgent,
      );
      print('Tâche ajoutée : ${task.describe()}\n');
    } on InvalidTaskException catch (e) {
      print('Erreur : $e\n');
    }
  }

  void _listTasks() {
    stdout.write('Trier par (priority/deadline) : ');
    final input = (stdin.readLineSync() ?? 'priority').trim().toLowerCase();
    final sortBy = input == 'deadline' ? SortBy.deadline : SortBy.priority;

    final tasks = _manager.listTasks(sortBy: sortBy);
    if (tasks.isEmpty) {
      print('Aucune tâche pour le moment.\n');
      return;
    }
    print('--- Tâches (triées par $input) ---');
    for (final task in tasks) {
      print(task.describe());
    }
    print('');
  }

  void _markDone() {
    stdout.write('Id de la tâche à marquer comme terminée : ');
    final id = (stdin.readLineSync() ?? '').trim();
    try {
      _manager.markAsDone(id);
      print('Tâche marquée comme terminée.\n');
    } on TaskNotFoundException catch (e) {
      print('Erreur : $e\n');
    }
  }

  void _deleteTask() {
    stdout.write('Id de la tâche à supprimer : ');
    final id = (stdin.readLineSync() ?? '').trim();
    try {
      _manager.deleteTask(id);
      print('Tâche supprimée.\n');
    } on TaskNotFoundException catch (e) {
      print('Erreur : $e\n');
    }
  }
}
