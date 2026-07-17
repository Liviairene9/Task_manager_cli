import 'package:test/test.dart';

import 'package:task_manager_cli/models/task.dart';

void main() {
  group('NormalTask', () {
    test('describe() reflète le titre, la priorité et le statut', () {
      final task = NormalTask(id: '1', title: 'Faire les courses', priority: Priority.low);
      expect(task.describe(), contains('Faire les courses'));
      expect(task.describe(), contains('low'));
      expect(task.isDone, false);
    });

    test('markAsDone() passe isDone à true', () {
      final task = NormalTask(id: '1', title: 'Ranger', priority: Priority.medium);
      task.markAsDone();
      expect(task.isDone, true);
    });
  });

  group('UrgentTask', () {
    test('force toujours la priorité à high, quoi que l\'appelant demande', () {
      final task = UrgentTask(id: '2', title: 'Panne serveur');
      expect(task.priority, Priority.high);
    });

    test('describe() indique clairement le caractère urgent', () {
      final task = UrgentTask(id: '2', title: 'Panne serveur');
      expect(task.describe(), contains('URGENT'));
    });
  });

  group('RecurringTask', () {
    test('conserve son intervalle de répétition', () {
      final task = RecurringTask(
        id: '3',
        title: 'Arroser les plantes',
        priority: Priority.low,
        repeatEveryDays: 3,
      );
      expect(task.repeatEveryDays, 3);
      expect(task.describe(), contains('3 jour'));
    });
  });

  group('Task.compareTo (tri par priorité)', () {
    test('une tâche high est "avant" une tâche low', () {
      final high = NormalTask(id: '1', title: 'A', priority: Priority.high);
      final low = NormalTask(id: '2', title: 'B', priority: Priority.low);
      expect(high.compareTo(low), lessThan(0));
    });

    test('à priorité égale, la tâche avec l\'échéance la plus proche vient en premier', () {
      final soon = NormalTask(
        id: '1',
        title: 'A',
        priority: Priority.medium,
        deadline: DateTime(2026, 1, 1),
      );
      final later = NormalTask(
        id: '2',
        title: 'B',
        priority: Priority.medium,
        deadline: DateTime(2026, 6, 1),
      );
      expect(soon.compareTo(later), lessThan(0));
    });
  });

  group('Task.fromJson / toJson (sérialisation)', () {
    test('round-trip d\'une NormalTask conserve toutes les données', () {
      final original = NormalTask(
        id: '10',
        title: 'Réviser',
        priority: Priority.medium,
        deadline: DateTime(2026, 3, 15),
        isDone: true,
      );

      final restored = Task.fromJson(original.toJson());

      expect(restored, isA<NormalTask>());
      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.priority, original.priority);
      expect(restored.isDone, original.isDone);
    });

    test('round-trip d\'une UrgentTask reconstruit bien le bon type concret', () {
      final original = UrgentTask(id: '11', title: 'Incident critique');
      final restored = Task.fromJson(original.toJson());

      expect(restored, isA<UrgentTask>());
      expect(restored.priority, Priority.high);
    });

    test('round-trip d\'une RecurringTask conserve repeatEveryDays', () {
      final original = RecurringTask(
        id: '12',
        title: 'Backup hebdomadaire',
        priority: Priority.medium,
        repeatEveryDays: 7,
      );
      final restored = Task.fromJson(original.toJson());

      expect(restored, isA<RecurringTask>());
      expect((restored as RecurringTask).repeatEveryDays, 7);
    });
  });
}
