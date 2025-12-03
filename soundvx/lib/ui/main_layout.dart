import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soundvx/ui/home_page.dart'; // We'll keep the logic here but renamed/refactored

class MainLayout extends ConsumerWidget {
  const MainLayout({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                // Sidebar
                Container(
                  width: 240,
                  color: Colors.black, // Darker than background
                  child: const Sidebar(),
                ),
                // Divider
                const VerticalDivider(width: 1, thickness: 1, color: Colors.white10),
                // Main Content
                Expanded(
                  child: ClipRect(
                    child: const HomePage(), // This will be the Drop Zone + List
                  ),
                ),
              ],
            ),
          ),
          // Footer Player
          const Divider(height: 1, thickness: 1, color: Colors.white10),
          Container(
            height: 80,
            color: const Color(0xFF181818),
            child: const PlayerWidget(),
          ),
        ],
      ),
    );
  }
}

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        _buildSectionTitle('Library'),
        _buildNavItem(context, Icons.library_music, 'Sounds', selected: true),
        _buildNavItem(context, Icons.apps, 'Apps & Plugins'),
        _buildNavItem(context, Icons.layers, 'Stacks'),

        const SizedBox(height: 20),
        _buildSectionTitle('Collections'),
        _buildNavItem(context, Icons.grid_view, 'All Collections'),
        _buildNavItem(context, Icons.favorite, 'Likes'),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: Colors.white54,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, String title, {bool selected = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: selected ? Colors.white12 : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
      ),
      child: ListTile(
        leading: Icon(icon, color: selected ? Colors.white : Colors.white54, size: 20),
        title: Text(
          title,
          style: TextStyle(
            color: selected ? Colors.white : Colors.white70,
            fontSize: 14,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        onTap: () {},
      ),
    );
  }
}

class PlayerWidget extends StatelessWidget {
  const PlayerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Controls
        const SizedBox(width: 20),
        IconButton(icon: const Icon(Icons.skip_previous), onPressed: () {}),
        Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(Icons.play_arrow, color: Colors.black),
            onPressed: () {},
          ),
        ),
        IconButton(icon: const Icon(Icons.skip_next), onPressed: () {}),
        const SizedBox(width: 20),

        // Active Sample Info / Waveform
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: Colors.white10),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  color: Colors.white10,
                  child: const Icon(Icons.music_note, color: Colors.white24),
                ),
                const SizedBox(width: 10),
                const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Select a sample', style: TextStyle(color: Colors.white, fontSize: 13)),
                    Text('-', style: TextStyle(color: Colors.white54, fontSize: 11)),
                  ],
                ),
                const Spacer(),
                // Mock Waveform
                CustomPaint(
                  size: const Size(200, 40),
                  painter: MockPlayerWaveformPainter(),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(width: 20),
        // Volume
        const Icon(Icons.volume_up, size: 20, color: Colors.white54),
        SizedBox(
          width: 80,
          child: Slider(value: 0.8, onChanged: (v) {}),
        ),
        const SizedBox(width: 20),
      ],
    );
  }
}

class MockPlayerWaveformPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white24..strokeWidth = 2..strokeCap = StrokeCap.round;
    // Draw some random lines
    for (double i = 0; i < size.width; i+=4) {
      final h = (i % 20) + 10;
      canvas.drawLine(Offset(i, size.height/2 - h/2), Offset(i, size.height/2 + h/2), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
