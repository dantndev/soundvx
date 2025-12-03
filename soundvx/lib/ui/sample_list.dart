import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:soundvx/data/database_service.dart';
import 'package:soundvx/data/sample.dart';
import 'package:super_drag_and_drop/super_drag_and_drop.dart';

// Simple provider to watch samples
final samplesProvider = StreamProvider<List<Sample>>((ref) async* {
  final isar = ref.watch(isarProvider);
  // Watch all samples, sorted by addedAt descending
  yield* isar.samples.where().sortByAddedAtDesc().watch(fireImmediately: true);
});

class SampleList extends ConsumerWidget {
  const SampleList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final samplesAsync = ref.watch(samplesProvider);

    return samplesAsync.when(
      data: (samples) {
        if (samples.isEmpty) {
          return const Center(
            child: Text(
              'No samples. Drag a folder to start.',
              style: TextStyle(color: Colors.white54),
            ),
          );
        }

        return ListView.builder(
          itemCount: samples.length,
          itemBuilder: (context, index) {
            final sample = samples[index];
            return SampleTile(sample: sample);
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }
}

class SampleTile extends StatelessWidget {
  final Sample sample;

  const SampleTile({super.key, required this.sample});

  @override
  Widget build(BuildContext context) {
    return DragItemWidget(
      dragItemProvider: (request) async {
        // Create a drag item with the file path
        final item = DragItem(
          localData: sample,
        );

        // Add File capability for external apps
        item.add(Formats.fileUri(Uri.file(sample.path)));

        return item;
      },
      allowedOperations: () => [DropOperation.copy],
      child: DraggableWidget(
        child: ListTile(
          leading: Icon(_getIcon(sample.category)),
          title: Text(sample.filename),
          subtitle: Row(
            children: [
              Text(sample.category ?? 'Unknown'),
              const SizedBox(width: 10),
              if (sample.duration != null && sample.duration! > 0)
                Text('${sample.duration!.toStringAsFixed(1)}s'),
            ],
          ),
          trailing: SizedBox(
            width: 100,
            height: 30,
            child: CustomPaint(
              painter: WaveformPainter(
                data: sample.waveformData ?? [],
                color: Theme.of(context).primaryColor
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _getIcon(String? category) {
    switch (category?.toLowerCase()) {
      case 'kick': return Icons.circle;
      case 'snare': return Icons.hexagon;
      case 'loop': return Icons.loop;
      case 'vocal': return Icons.mic;
      case 'fx': return Icons.flash_on;
      default: return Icons.music_note;
    }
  }
}

// Wrapper for visual feedback during drag
class DraggableWidget extends StatelessWidget {
  final Widget child;
  const DraggableWidget({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // In super_drag_and_drop, DragItemWidget handles the logic.
    // We can add a listener to show different UI when dragging if needed,
    // but the default native drag image is usually sufficient.
    // For Flutter-native Draggable behavior we'd use Draggable<T>,
    // but here we want OS-level drag, which super_drag_and_drop manages.
    return child;
  }
}

class WaveformPainter extends CustomPainter {
  final List<int> data;
  final Color color;

  WaveformPainter({required this.data, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final path = Path();
    final width = size.width;
    final height = size.height;
    final middle = height / 2;

    final step = width / data.length;

    for (int i = 0; i < data.length; i++) {
      // Data is 0-255. Center is 128? Or is it amplitude 0-255?
      // Our generator clamped to 0-255. Let's assume 0 is silent?
      // Actually WAV 8-bit is unsigned 0-255 (128 center).
      // WAV 16-bit signed was converted to 0-255 (abs value).
      // If it's amplitude, 0 is silence.

      final val = data[i] / 255.0;
      final h = val * height;

      final x = i * step;
      // Draw mirrored
      path.moveTo(x, middle - h / 2);
      path.lineTo(x, middle + h / 2);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant WaveformPainter oldDelegate) {
    return oldDelegate.data != data || oldDelegate.color != color;
  }
}
