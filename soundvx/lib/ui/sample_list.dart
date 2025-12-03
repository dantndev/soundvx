import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:soundvx/data/database_service.dart';
import 'package:soundvx/data/sample.dart';
import 'package:super_drag_and_drop/super_drag_and_drop.dart';

final samplesProvider = StreamProvider<List<Sample>>((ref) async* {
  final isar = ref.watch(isarProvider);
  yield* isar.samples.where().sortByAddedAtDesc().watch(fireImmediately: true);
});

class SampleList extends ConsumerWidget {
  final VoidCallback onOpenLibrary;

  const SampleList({super.key, required this.onOpenLibrary});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final samplesAsync = ref.watch(samplesProvider);

    return samplesAsync.when(
      data: (samples) {
        if (samples.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.library_music, size: 80, color: Colors.white10),
                const SizedBox(height: 24),
                Text(
                  'Your library is empty',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white54),
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: onOpenLibrary,
                  icon: const Icon(Icons.add),
                  label: const Text('Open Library Folder'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('or drag and drop a folder here', style: TextStyle(color: Colors.white24)),
              ],
            ),
          );
        }

        return Column(
          children: [
            // Header
            Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              color: const Color(0xFF181818),
              child: const Row(
                children: [
                  SizedBox(width: 40), // Play/Icon
                  Expanded(flex: 3, child: Text('Filename', style: TextStyle(color: Colors.white38, fontSize: 12))),
                  Expanded(flex: 2, child: Text('Waveform', style: TextStyle(color: Colors.white38, fontSize: 12))),
                  SizedBox(width: 60, child: Text('Time', style: TextStyle(color: Colors.white38, fontSize: 12))),
                  SizedBox(width: 50, child: Text('Key', style: TextStyle(color: Colors.white38, fontSize: 12))),
                  SizedBox(width: 50, child: Text('BPM', style: TextStyle(color: Colors.white38, fontSize: 12))),
                  SizedBox(width: 40), // Actions
                ],
              ),
            ),
            // List
            Expanded(
              child: ListView.builder(
                itemCount: samples.length,
                itemBuilder: (context, index) {
                  final sample = samples[index];
                  return SampleRow(sample: sample, index: index);
                },
              ),
            ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }
}

class SampleRow extends StatelessWidget {
  final Sample sample;
  final int index;

  const SampleRow({super.key, required this.sample, required this.index});

  @override
  Widget build(BuildContext context) {
    final hoverColor = Colors.white.withValues(alpha: 0.05);

    return DragItemWidget(
      dragItemProvider: (request) async {
        final item = DragItem(
          localData: sample,
        );
        item.add(Formats.fileUri(Uri.file(sample.path)));
        return item;
      },
      allowedOperations: () => [DropOperation.copy],
      child: DraggableWidget(
        child: InkWell(
          onTap: () {},
          hoverColor: hoverColor,
          child: Container(
            height: 56, // Splice rows are taller
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.white10)),
            ),
            child: Row(
              children: [
                // Icon / Play
                SizedBox(
                  width: 40,
                  child: Center(
                    child: Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white24),
                        borderRadius: BorderRadius.circular(4),
                        image: sample.category?.toLowerCase() == 'kick' ? null : null, // Could add image
                      ),
                      child: const Icon(
                        Icons.play_arrow,
                        color: Colors.white70,
                        size: 20
                      ),
                    ),
                  ),
                ),

                // Filename & Tags
                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          sample.filename,
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            if (sample.category != null)
                              _Tag(text: sample.category!),
                            // Add more tags?
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Waveform (Mini)
                Expanded(
                  flex: 2,
                  child: SizedBox(
                    height: 30,
                    child: CustomPaint(
                      painter: WaveformPainter(
                        data: sample.waveformData ?? [],
                        color: Colors.white24
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),

                // Time
                SizedBox(
                  width: 60,
                  child: Text(
                    sample.duration != null ? '${sample.duration!.toStringAsFixed(1)}s' : '--',
                    style: const TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                ),

                // Key
                SizedBox(
                  width: 50,
                  child: Text(
                    sample.key ?? '-',
                    style: const TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                ),

                // BPM
                SizedBox(
                  width: 50,
                  child: Text(
                    sample.bpm?.toString() ?? '-',
                    style: const TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                ),

                // Actions
                SizedBox(
                  width: 40,
                  child: IconButton(
                    icon: const Icon(Icons.more_horiz, color: Colors.white54),
                    onPressed: () {},
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String text;
  const _Tag({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        text.toLowerCase(),
        style: const TextStyle(color: Colors.white54, fontSize: 10),
      ),
    );
  }
}

class DraggableWidget extends StatelessWidget {
  final Widget child;
  const DraggableWidget({super.key, required this.child});
  @override
  Widget build(BuildContext context) => child;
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
      ..strokeWidth = 2.0 // Thicker lines for mini view
      ..strokeCap = StrokeCap.round;

    final width = size.width;
    final height = size.height;
    final middle = height / 2;

    // Draw fewer bars for the "mini" look

    int index = 0;
    for (double x = 0; x < width; x += 3) { // 3px spacing
       if (index >= data.length) break;

       final val = data[index] / 255.0;
       final h = val * height;

       canvas.drawLine(
         Offset(x, middle - h/2),
         Offset(x, middle + h/2),
         paint
       );

       index += 2; // skip
    }
  }

  @override
  bool shouldRepaint(covariant WaveformPainter oldDelegate) {
    return oldDelegate.data != data || oldDelegate.color != color;
  }
}
