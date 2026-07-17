import 'package:task_manager_cli/cli/task_cli.dart';
import 'package:task_manager_cli/repository/json_task_repository.dart';
import 'package:task_manager_cli/services/task_manager.dart';

/// Point d'entrée du CLI : construit les dépendances concrètes
/// (JsonTaskRepository, TaskManager) et délègue toute l'interaction à TaskCli.
void main() {
  final repository = JsonTaskRepository('tasks.json');
  final manager = TaskManager(repository);
  TaskCli(manager).run();
}
