import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'library.dart';
import 'sample.dart';

final isarProvider = Provider<Isar>((ref) {
  throw UnimplementedError('Isar not initialized');
});

class DatabaseService {
  late Isar _isar;

  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      [LibrarySchema, SampleSchema],
      directory: dir.path,
    );
  }

  Isar get isar => _isar;
}
