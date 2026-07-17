import 'dart:convert';
import 'dart:io';

import '../exceptions/task_exceptions.dart';
import '../models/task.dart';
import 'repository.dart';

/// Implémentation concrète de Repository<Task> qui persiste les données
/// dans un fichier JSON local.
class JsonTaskRepository implements Repository<Task> {
  final String filePath;
  final List<Task> _tasks = [];

  JsonTaskRepository(this.filePath) {
    _load();
  }

  void _load() {
    final file = File(filePath);
    if (!file.existsSync()) {
      return; // pas de fichier encore -> liste vide, rien à charger
    }
    try {
      final content = file.readAsStringSync();
      if (content.trim().isEmpty) return;
      final List<dynamic> jsonList = jsonDecode(content) as List<dynamic>;
      _tasks
        ..clear()
        ..addAll(jsonList.map((e) => Task.fromJson(e as Map<String, dynamic>)));
    } catch (e) {
      throw RepositoryException('Impossible de lire "$filePath" : $e');
    }
  }

  void _save() {
    try {
      final file = File(filePath);
      final jsonList = _tasks.map((t) => t.toJson()).toList();
      file.writeAsStringSync(jsonEncode(jsonList));
    } catch (e) {
      throw RepositoryException('Impossible d\'écrire dans "$filePath" : $e');
    }
  }

  @override
  List<Task> getAll() => List.unmodifiable(_tasks);

  @override
  Task? getById(String id) {
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  @override
  void add(Task item) {
    _tasks.add(item);
    _save();
  }

  @override
  void update(Task item) {
    final index = _tasks.indexWhere((t) => t.id == item.id);
    if (index == -1) throw TaskNotFoundException(item.id);
    _tasks[index] = item;
    _save();
  }

  @override
  void delete(String id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) throw TaskNotFoundException(id);
    _tasks.removeAt(index);
    _save();
  }
}
