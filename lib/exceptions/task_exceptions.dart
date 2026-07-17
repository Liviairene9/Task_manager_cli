/// Levée quand on cherche une tâche par un id qui n'existe pas
/// (markAsDone, delete, update sur un id inconnu).
class TaskNotFoundException implements Exception {
  final String id;
  TaskNotFoundException(this.id);

  @override
  String toString() => 'TaskNotFoundException: aucune tâche trouvée avec l\'id "$id"';
}

/// Levée quand les données fournies pour créer/modifier une tâche sont invalides
/// (ex: titre vide).
class InvalidTaskException implements Exception {
  final String message;
  InvalidTaskException(this.message);

  @override
  String toString() => 'InvalidTaskException: $message';
}

/// Levée en cas de problème de lecture/écriture du fichier JSON.
class RepositoryException implements Exception {
  final String message;
  RepositoryException(this.message);

  @override
  String toString() => 'RepositoryException: $message';
}
