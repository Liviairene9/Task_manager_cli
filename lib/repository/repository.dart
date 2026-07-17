import '../models/task.dart';

/// Interface générique bornée (Dart 3 `interface class`) : T doit être
/// Identifiable (avoir un id). N'importe quelle entité future (pas
/// seulement Task) pourrait réutiliser ce contrat, tant qu'elle implémente
/// Identifiable. Toute classe qui veut fournir un stockage (JSON, mémoire,
/// base de données...) doit `implements Repository<T>` et fournir les 5
/// méthodes ci-dessous.
abstract interface class Repository<T extends Identifiable> {
  List<T> getAll();
  T? getById(String id);
  void add(T item);
  void update(T item);
  void delete(String id);
}
