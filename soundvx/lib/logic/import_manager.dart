import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:soundvx/data/database_service.dart';
import 'package:soundvx/data/library.dart';
import 'package:soundvx/data/sample.dart';
import 'package:soundvx/logic/smart_scanner.dart';
import 'package:soundvx/logic/waveform_generator.dart';
import 'package:path/path.dart' as p;

// State class for Import
class ImportState {
  final bool isScanning;
  final int filesFound;
  final int filesProcessed;
  final String? currentFile;

  ImportState({
    this.isScanning = false,
    this.filesFound = 0,
    this.filesProcessed = 0,
    this.currentFile,
  });

  ImportState copyWith({
    bool? isScanning,
    int? filesFound,
    int? filesProcessed,
    String? currentFile,
  }) {
    return ImportState(
      isScanning: isScanning ?? this.isScanning,
      filesFound: filesFound ?? this.filesFound,
      filesProcessed: filesProcessed ?? this.filesProcessed,
      currentFile: currentFile ?? this.currentFile,
    );
  }
}

final importProvider = StateNotifierProvider<ImportNotifier, ImportState>((ref) {
  final isar = ref.watch(isarProvider);
  return ImportNotifier(isar);
});

class ImportNotifier extends StateNotifier<ImportState> {
  final Isar _isar;
  final SmartScanner _scanner = SmartScanner();
  final WaveformGenerator _waveformGenerator = WaveformGenerator();

  ImportNotifier(this._isar) : super(ImportState());

  Future<void> importLibrary(String folderPath, {String? libraryName, String? genre}) async {
    state = state.copyWith(isScanning: true, filesFound: 0, filesProcessed: 0);

    final libName = libraryName ?? p.basename(folderPath);

    // Create Library Entry
    final library = Library()
      ..path = folderPath
      ..name = libName
      ..genre = genre
      ..createdAt = DateTime.now();

    // Save Library First to get ID
    await _isar.writeTxn(() async {
      await _isar.librarys.put(library);
    });

    // Scan
    final filesToProcess = <ScanResult>[];
    await for (final result in _scanner.scanDirectory(folderPath)) {
      filesToProcess.add(result);
      state = state.copyWith(filesFound: filesToProcess.length);
    }

    // Process Files
    // Ideally use Isolate for heavy lifting, doing here async for prototype simplicity.
    int processed = 0;

    // Chunk database writes for performance
    final chunk = <Sample>[];

    for (final scanResult in filesToProcess) {
      state = state.copyWith(currentFile: scanResult.filename);

      final waveform = await _waveformGenerator.generate(scanResult.path);

      final sample = Sample()
        ..path = scanResult.path
        ..filename = scanResult.filename
        ..libraryId = library.id
        ..category = scanResult.category.name // Storing enum as string
        ..waveformData = waveform.samples
        ..duration = waveform.duration
        ..addedAt = DateTime.now();

      chunk.add(sample);
      processed++;

      // Write every 50 items
      if (chunk.length >= 50) {
        await _isar.writeTxn(() async {
          await _isar.samples.putAll(chunk);
        });
        chunk.clear();
        state = state.copyWith(filesProcessed: processed);
      }
    }

    // Final Write
    if (chunk.isNotEmpty) {
      await _isar.writeTxn(() async {
        await _isar.samples.putAll(chunk);
      });
    }

    state = state.copyWith(isScanning: false, filesProcessed: processed, currentFile: null);
  }
}
