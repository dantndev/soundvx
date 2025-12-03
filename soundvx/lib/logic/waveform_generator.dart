import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

class WaveformData {
  final List<int> samples;
  final double duration;

  WaveformData({required this.samples, required this.duration});
}

class WaveformGenerator {
  /// Generates a waveform for a given file.
  /// [samplesCount] is the number of data points to generate for the UI.
  Future<WaveformData> generate(String filePath, {int samplesCount = 100}) async {
    final file = File(filePath);
    if (!await file.exists()) {
      return WaveformData(samples: List.filled(samplesCount, 0), duration: 0);
    }

    final ext = filePath.split('.').last.toLowerCase();

    if (ext == 'wav') {
      return _processWav(file, samplesCount);
    } else {
      // Placeholder for other formats (MP3, AIFF, etc.)
      // Real implementation would use FFI or a robust Dart audio package.
      return _processGeneric(file, samplesCount);
    }
  }

  Future<WaveformData> _processWav(File file, int samplesCount) async {
    try {
      final bytes = await file.readAsBytes();
      final buffer = bytes.buffer;
      final data = ByteData.view(buffer);

      // Simple WAV Header Parsing
      // RIFF header (0-3), File Size (4-7), WAVE (8-11)
      // fmt (12-15), fmt len (16-19), type (20-21), channels (22-23)
      // sample rate (24-27), byte rate (28-31), align (32-33), bits (34-35)
      // data (36-39) or later if extra params exists.

      // Check RIFF
      if (String.fromCharCodes(bytes.sublist(0, 4)) != 'RIFF') {
         return _processGeneric(file, samplesCount);
      }

      // We need to find "data" chunk
      int pos = 12; // Start after 'WAVE'
      int dataPos = -1;
      int dataSize = 0;
      int sampleRate = 44100;
      int channels = 2;
      int bitsPerSample = 16;

      while (pos < bytes.length - 8) {
        final chunkId = String.fromCharCodes(bytes.sublist(pos, pos + 4));
        final chunkSize = data.getUint32(pos + 4, Endian.little);

        if (chunkId == 'fmt ') {
           // Parse format
           channels = data.getUint16(pos + 8 + 2, Endian.little);
           sampleRate = data.getUint32(pos + 8 + 4, Endian.little);
           bitsPerSample = data.getUint16(pos + 8 + 14, Endian.little);
        } else if (chunkId == 'data') {
           dataPos = pos + 8;
           dataSize = chunkSize;
           break;
        }

        pos += 8 + chunkSize;
      }

      if (dataPos == -1) return _processGeneric(file, samplesCount);

      // Calculate duration
      final bytesPerSample = bitsPerSample ~/ 8;
      final totalSamples = dataSize ~/ (channels * bytesPerSample);
      final duration = totalSamples / sampleRate;

      // Extract waveform points
      // We step through the data
      final step = (dataSize / (samplesCount * channels * bytesPerSample)).floor();
      final points = <int>[];

      if (step <= 0) {
        return WaveformData(samples: List.filled(samplesCount, 0), duration: duration);
      }

      for (int i = 0; i < samplesCount; i++) {
        final sampleIndex = i * step;
        final byteOffset = dataPos + (sampleIndex * channels * bytesPerSample);

        if (byteOffset >= bytes.length - bytesPerSample) {
          break;
        }

        int sampleValue = 0;
        // Read first channel only for simplicity
        if (bitsPerSample == 16) {
           sampleValue = data.getInt16(byteOffset, Endian.little);
           sampleValue = (sampleValue.abs() / 32768 * 255).toInt(); // Normalize to 0-255
        } else if (bitsPerSample == 24) {
           // 24-bit is tricky in TypedData, usually 3 bytes.
           // Simplified: read 2 bytes ? No, need to combine.
           // Skip for this prototype, fallback to mock.
           sampleValue = 128;
        } else if (bitsPerSample == 8) {
           sampleValue = bytes[byteOffset];
           sampleValue = (sampleValue - 128).abs() * 2; // 8 bit is unsigned 0-255, center 128
        }

        points.add(sampleValue.clamp(0, 255));
      }

      // Pad if needed
      while (points.length < samplesCount) {
        points.add(0);
      }

      return WaveformData(samples: points, duration: duration);

    } catch (e) {
      // In production log this properly
      return _processGeneric(file, samplesCount);
    }
  }

  Future<WaveformData> _processGeneric(File file, int samplesCount) async {
    // Deterministic pseudo-random waveform based on file path length or hash
    // This allows the UI to look "alive" even for MP3s in this prototype.
    final rand = Random(file.path.hashCode);
    final points = List.generate(samplesCount, (_) => rand.nextInt(200) + 20); // 20-220

    // Default duration 0 for unknown
    return WaveformData(samples: points, duration: 0);
  }
}
