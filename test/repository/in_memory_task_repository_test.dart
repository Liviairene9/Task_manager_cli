import 'package:test/test.dart';

import 'package:task_manager_cli/exceptions/task_exceptions.dart';
import 'package:task_manager_cli/models/task.dart';

import '../helpers/in_memory_task_repository.dart';

void main() {
  late InMemoryTaskRepository repository;

  setUp(() {
    repository = InMemoryTaskRepository();
  });

  test('add() puis getAll() retourne bien la tâche ajoutée', () {
    final task = NormalTask(id: '1', title: 'Test', priority: Priority.low);
    repository.add(task);

    expect(repository.getAll().length, 1);
    expect(repository.getAll().first.id, '1');
  });

  test('getById() retourne null si l\'id n\'existe pas', () {
    expect(repository.getById('inconnu'), isNull);
  });

  test('update() sur un id inexistant lève TaskNotFoundException', () {
    final task = NormalTask(id: '404', title: 'Fantôme', priority: Priority.low);
    expect(() => repository.update(task), throwsA(isA<TaskNotFoundException>()));
  });

  test('delete() sur un id inexistant lève TaskNotFoundException', () {
    expect(() => repository.delete('404'), throwsA(isA<TaskNotFoundException>()));
  });

  test('TaskNotFoundException expose l\'id recherché dans son message', () {
    try {
      repository.delete('abc123');
      fail('Une exception aurait dû être levée');
    } on TaskNotFoundException catch (e) {
      expect(e.id, 'abc123');
      expect(e.toString(), contains('abc123'));
    }
  });

  test('getAll() retourne une liste non modifiable de l\'extérieur', () {
    repository.add(NormalTask(id: '1', title: 'Test', priority: Priority.low));
    expect(() => repository.getAll().add(
          NormalTask(id: '2', title: 'Intrus', priority: Priority.low),
        ), throwsUnsupportedError);
  });
}
