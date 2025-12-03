import 'package:isar/isar.dart';

part 'library.g.dart';

@collection
class Library {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late String path;

  late String name;

  String? genre;

  DateTime? createdAt;
}
