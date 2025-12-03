import 'dart:io';
import 'package:path/path.dart' as p;

enum SoundCategory {
  kick,
  snare,
  clap,
  hihat,
  percussion,
  bass,
  synth,
  fx,
  vocal,
  loop,
  other
}

class ScanResult {
  final String path;
  final String filename;
  final SoundCategory category;
  final String parentFolder;

  ScanResult({
    required this.path,
    required this.filename,
    required this.category,
    required this.parentFolder,
  });
}

class SmartScanner {
  // Keyword mappings for categorization
  // Higher priority keywords should be checked first or weighted.
  // Folder names are given high priority.

  static const Map<SoundCategory, List<String>> _keywords = {
    SoundCategory.kick: ['kick', 'bd', 'bassdrum', '808'],
    SoundCategory.snare: ['snare', 'sd', 'rim', 'stick'],
    SoundCategory.clap: ['clap', 'cp', 'snap'],
    SoundCategory.hihat: ['hat', 'hh', 'cymbal', 'ride', 'crash', 'open', 'closed'],
    SoundCategory.percussion: ['perc', 'tom', 'bongo', 'conga', 'shaker', 'tamb'],
    SoundCategory.bass: ['bass', 'sub', 'reese', '808'], // 808 can be kick or bass, context matters
    SoundCategory.synth: ['synth', 'lead', 'pluck', 'pad', 'chord', 'stab'],
    SoundCategory.fx: ['fx', 'rise', 'fall', 'sweep', 'impact', 'noise', 'uplifter', 'downlifter'],
    SoundCategory.vocal: ['vocal', 'vox', 'acapella', 'chant', 'shout'],
    SoundCategory.loop: ['loop', 'top loop', 'drum loop'],
  };

  // Extensions to scan
  static const Set<String> _audioExtensions = {'.wav', '.mp3', '.aiff', '.flac', '.ogg', '.m4a'};

  /// Scans a directory recursively and returns a stream of [ScanResult].
  Stream<ScanResult> scanDirectory(String rootPath) async* {
    final rootDir = Directory(rootPath);
    if (!await rootDir.exists()) {
      return;
    }

    // Use a stream to yield results as they are found
    await for (final entity in rootDir.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        final extension = p.extension(entity.path).toLowerCase();
        if (_audioExtensions.contains(extension)) {
          yield categorizeFile(entity.path);
        }
      }
    }
  }

  ScanResult categorizeFile(String filePath) {
    final filename = p.basename(filePath).toLowerCase();
    final parent = p.basename(p.dirname(filePath)).toLowerCase();

    // Also consider grandparent for better context if needed, but requirements said "Folder names".
    // Let's use parent folder as primary context.

    // Heuristic Logic:
    // 1. Check folder name for strong category indicators.
    // 2. Check filename for indicators.
    // 3. Combine scores or prioritize folder.

    // A simple approach:
    // If folder name matches a category keyword strongly, use it.
    // Else, check filename.

    SoundCategory category = SoundCategory.other;

    // Special case: 'Loops' folder often contains various things, but if filename is 'kick_loop', it is a loop.
    // If folder is 'Kicks', it is definitely a kick.

    // Let's iterate categories and find the first match in Folder Name.
    // We prioritize specific categories.

    bool folderMatchFound = false;

    for (final entry in _keywords.entries) {
      if (_matches(parent, entry.value)) {
        category = entry.key;
        folderMatchFound = true;
        break;
      }
    }

    if (!folderMatchFound) {
      // Check filename
       for (final entry in _keywords.entries) {
        if (_matches(filename, entry.value)) {
          category = entry.key;
          break;
        }
      }
    } else {
      // Refine: If folder is "Loops", check filename for specific instrument loop?
      // Or if folder is generic like "Samples", ignore it?
      // The current list doesn't have "Samples".

      // Conflict resolution:
      // If folder is "Drums" (too generic, not in map), we fall through to filename.
      // If folder is "Kicks", we set Kick.

      // Additional logic for "Loops":
      // If filename contains "loop" or BPM info like "128bpm", it might be a loop regardless of folder.
      if (filename.contains('loop') || RegExp(r'\d+bpm').hasMatch(filename)) {
        // Only override if the folder wasn't super specific (like 'Vocals').
        // Actually, 'Vocal Loop' is a valid category. We only have 'Loop' as generic.
        // Let's leave it simple for now: if categorized as 'Loop' by folder/file, it is a Loop.
        // If categorized as 'Kick' but filename says 'loop', maybe it's a Kick Loop?
        // For this version, we stick to the main category.
        if (category == SoundCategory.other) {
           category = SoundCategory.loop;
        }
      }
    }

    return ScanResult(
      path: filePath,
      filename: p.basename(filePath),
      category: category,
      parentFolder: p.basename(p.dirname(filePath)),
    );
  }

  bool _matches(String text, List<String> keywords) {
    for (final keyword in keywords) {
      // We look for word boundaries or distinct parts.
      // e.g. "kick" matches "kick_01.wav" but maybe not "skick" (made up).
      // But "KSHMR_Kick_01" should match.
      if (text.contains(keyword)) {
        return true;
      }
    }
    return false;
  }
}
