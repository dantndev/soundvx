import 'package:flutter_test/flutter_test.dart';
import 'package:soundvx/logic/smart_scanner.dart';

void main() {
  group('SmartScanner Logic', () {
    final scanner = SmartScanner();

    test('Categorizes by Folder Name (Kicks)', () {
      const path = '/Users/Producer/Library/KSHMR Vol 1/Drums/Kicks/sample_001.wav';
      final result = scanner.categorizeFile(path);
      expect(result.category, SoundCategory.kick);
    });

    test('Categorizes by Folder Name (Snares)', () {
      const path = '/Users/Producer/Library/Vengeance/Snares/snare_hit.wav';
      final result = scanner.categorizeFile(path);
      expect(result.category, SoundCategory.snare);
    });

    test('Categorizes by Filename if Folder is Generic', () {
      const path = '/Users/Producer/Library/Exported/MySamples/kick_hefty.wav';
      final result = scanner.categorizeFile(path);
      expect(result.category, SoundCategory.kick);
    });

    test('Priority: Folder overrides generic Filename', () {
      // If folder is specific, it wins.
      const path = '/Library/Vocals/generic_sound.wav';
      final result = scanner.categorizeFile(path);
      expect(result.category, SoundCategory.vocal);
    });

    test('Loops detection', () {
      const path = '/Library/Loops/128bpm_drum_loop.wav';
      final result = scanner.categorizeFile(path);
      expect(result.category, SoundCategory.loop);
    });

    test('Loops detection via filename', () {
      const path = '/Library/Unknown/drum_loop_128.wav';
      final result = scanner.categorizeFile(path);
      expect(result.category, SoundCategory.loop);
    });

    test('Fallback to Other', () {
      const path = '/Library/Unknown/weird_sound.wav';
      final result = scanner.categorizeFile(path);
      expect(result.category, SoundCategory.other);
    });
  });
}
