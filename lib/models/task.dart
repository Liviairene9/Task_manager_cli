/// Niveaux de priorité d'une tâche.
/// L'ordre déclaré (low, medium, high) donne l'index utilisé pour le tri.
enum Priority { low, medium, high }

/// Interface (Dart 3 `interface class`) : tout ce qui a un id peut être géré
/// par un Repository<T>. Contrairement à une classe abstraite classique,
/// `interface class` interdit d'être étendue via `extends` par du code hors
/// de cette librairie : elle ne peut être implémentée que via `implements`,
/// ce qui en fait un vrai contrat d'interface, pas une classe de base.
abstract interface class Identifiable {
  String get id;
}

/// Classe abstraite parente de toutes les tâches.
/// Implémente deux interfaces :
/// - Identifiable : pour être utilisable dans un Repository<T> générique
/// - Comparable<Task> : pour permettre le tri avec List.sort()
abstract class Task implements Identifiable, Comparable<Task> {
  @override
  final String id;
  final String title;
  final Priority priority;
  final DateTime? deadline;
  bool isDone;

  Task({
    required this.id,
    required this.title,
    required this.priority,
    this.deadline,
    this.isDone = false,
  });

  /// Méthode abstraite : chaque sous-classe doit fournir son propre affichage.
  String describe();

  void markAsDone() {
    isDone = true;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'priority': priority.name,
      'deadline': deadline?.toIso8601String(),
      'isDone': isDone,
      'type': runtimeType.toString(),
    };
  }

  /// Tri par priorité décroissante (high d'abord), puis par date la plus proche.
  @override
  int compareTo(Task other) {
    final priorityCompare = other.priority.index.compareTo(priority.index);
    if (priorityCompare != 0) return priorityCompare;
    if (deadline == null && other.deadline == null) return 0;
    if (deadline == null) return 1;
    if (other.deadline == null) return -1;
    return deadline!.compareTo(other.deadline!);
  }

  /// Factory qui reconstruit le bon type concret (UrgentTask ou NormalTask)
  /// à partir du JSON, grâce au champ "type" stocké par toJson().
  factory Task.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String;
    final id = json['id'] as String;
    final title = json['title'] as String;
    final priority = Priority.values.byName(json['priority'] as String);
    final deadline = json['deadline'] != null
        ? DateTime.parse(json['deadline'] as String)
        : null;
    final isDone = json['isDone'] as bool;

    if (type == 'UrgentTask') {
      return UrgentTask(id: id, title: title, deadline: deadline, isDone: isDone);
    }
    if (type == 'RecurringTask') {
      return RecurringTask(
        id: id,
        title: title,
        priority: priority,
        repeatEveryDays: json['repeatEveryDays'] as int,
        deadline: deadline,
        isDone: isDone,
      );
    }
    return NormalTask(
      id: id,
      title: title,
      priority: priority,
      deadline: deadline,
      isDone: isDone,
    );
  }
}

/// Tâche standard : la priorité est choisie librement par l'utilisateur.
class NormalTask extends Task {
  NormalTask({
    required super.id,
    required super.title,
    required super.priority,
    super.deadline,
    super.isDone,
  });

  @override
  String describe() {
    final status = isDone ? '✅' : '⬜';
    final due = deadline != null ? ' (échéance: ${deadline!.toLocal()})' : '';
    return '$status [$id] $title — priorité: ${priority.name}$due';
  }
}

/// Tâche urgente : toujours en priorité "high", quoi qu'il arrive.
/// `extends Task` + appel explicite à `super(...)` : exemple classique
/// d'héritage où la sous-classe impose ses propres règles (priorité forcée).
class UrgentTask extends Task {
  UrgentTask({
    required String id,
    required String title,
    DateTime? deadline,
    bool isDone = false,
  }) : super(
          id: id,
          title: title,
          priority: Priority.high,
          deadline: deadline,
          isDone: isDone,
        );

  @override
  String describe() {
    final status = isDone ? '✅' : '🔥';
    final due = deadline != null ? ' (échéance: ${deadline!.toLocal()})' : '';
    return '$status [$id] URGENT — $title$due';
  }
}

/// Tâche récurrente : porte en plus un intervalle de répétition (en jours).
/// Troisième sous-classe concrète de Task, pour illustrer que l'abstraction
/// peut être étendue par plusieurs variantes métier différentes.
class RecurringTask extends Task {
  final int repeatEveryDays;

  RecurringTask({
    required String id,
    required String title,
    required Priority priority,
    required this.repeatEveryDays,
    DateTime? deadline,
    bool isDone = false,
  }) : super(
          id: id,
          title: title,
          priority: priority,
          deadline: deadline,
          isDone: isDone,
        );

  @override
  String describe() {
    final status = isDone ? '✅' : '🔁';
    final due = deadline != null ? ' (échéance: ${deadline!.toLocal()})' : '';
    return '$status [$id] $title — priorité: ${priority.name}, '
        'répète tous les $repeatEveryDays jour(s)$due';
  }

  @override
  Map<String, dynamic> toJson() {
    final json = super.toJson();
    json['repeatEveryDays'] = repeatEveryDays;
    return json;
  }
}
