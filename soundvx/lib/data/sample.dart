import 'package:isar/isar.dart';

part 'sample.g.dart';

@collection
class Sample {
  Id id = Isar.autoIncrement;

  @Index()
  late String path;

  late String filename;

  @Index()
  late int libraryId;

  @Index()
  String? category; // e.g., "Kicks", "Snares"

  String? key;
  int? bpm;

  double? duration; // In seconds

  List<int>? waveformData; // Scaled amplitude data for UI

  @Index()
  late DateTime addedAt;
}
