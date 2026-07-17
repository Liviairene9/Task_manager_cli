# Task Manager CLI

Application en ligne de commande de gestion de tâches, écrite en **Dart pur**
(sans Flutter), avec persistance locale au format JSON.

## Fonctionnalités

- Ajouter une tâche (titre, priorité `low`/`medium`/`high`, échéance optionnelle)
- Lister toutes les tâches, triées par priorité ou par date d'échéance
- Marquer une tâche comme terminée
- Supprimer une tâche
- Persistance automatique dans `tasks.json`

## Architecture

```
lib/
├── models/
│   └── task.dart          # Task (abstraite) -> NormalTask, UrgentTask, RecurringTask
├── repository/
│   ├── repository.dart          # interface générique Repository<T>
│   └── json_task_repository.dart # implémentation JSON de Repository<Task>
├── services/
│   └── task_manager.dart  # logique métier (dépend de l'abstraction Repository<T>)
└── exceptions/
    └── task_exceptions.dart # TaskNotFoundException, InvalidTaskException, RepositoryException

bin/
└── main.dart               # point d'entrée du CLI (menu interactif)

test/
├── models/task_test.dart
├── repository/in_memory_task_repository_test.dart
└── services/task_manager_test.dart
```

### Choix techniques

| Exigence | Implémentation |
|---|---|
| Classes abstraites + héritage | `Task` (abstraite, méthode `describe()` abstraite) → `NormalTask`, `UrgentTask`, `RecurringTask` (`extends`, `@override`) |
| Interface | `Identifiable` et `Repository<T>` déclarées avec `abstract interface class` (Dart 3) |
| Generics | `Repository<T extends Identifiable>`, implémenté concrètement par `JsonTaskRepository implements Repository<Task>` |
| Exceptions personnalisées | `TaskNotFoundException`, `InvalidTaskException`, `RepositoryException`, levées dans `TaskManager` et `JsonTaskRepository`, capturées dans `bin/main.dart` |
| Persistance JSON | `JsonTaskRepository` (lecture/écriture via `dart:io` + `dart:convert`) |

`TaskManager` ne dépend que de l'abstraction `Repository<Task>`, jamais de
`JsonTaskRepository` directement — ce qui permet de le tester avec un faux
repository en mémoire (`InMemoryTaskRepository`, voir `test/`).

## Prérequis

- [Dart SDK](https://dart.dev/get-dart) ≥ 3.0.0

## Installation

```bash
git clone https://github.com/TON-PSEUDO/task_manager_cli.git
cd task_manager_cli
dart pub get
```

## Lancer l'application

```bash
dart run bin/main.dart
```

Un menu interactif s'affiche :

```
=== Gestionnaire de tâches ===
1. Ajouter une tâche
2. Lister les tâches
3. Marquer une tâche comme terminée
4. Supprimer une tâche
5. Quitter
```

Les données sont automatiquement sauvegardées dans `tasks.json` à la racine
du projet, et rechargées au prochain lancement.

## Lancer les tests

```bash
dart test
```

Résultat attendu :

```
00:01 +12: All tests passed!
```

## Analyse statique

Le projet inclut un `analysis_options.yaml` basé sur `package:lints/recommended.yaml`.
Pour vérifier la qualité du code :

```bash
dart analyze
```

## Intégration continue

Un workflow GitHub Actions (`.github/workflows/dart.yml`) exécute
automatiquement `dart analyze` et `dart test` à chaque `push` et `pull request`.

## Licence

Projet académique, réalisé dans le cadre d'une certification Dart.
