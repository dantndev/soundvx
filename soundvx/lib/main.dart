import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ui/main_layout.dart';
import 'data/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final databaseService = DatabaseService();
  await databaseService.init();

  runApp(
    ProviderScope(
      overrides: [
        isarProvider.overrideWithValue(databaseService.isar),
      ],
      child: const SoundvxApp(),
    ),
  );
}

class SoundvxApp extends StatelessWidget {
  const SoundvxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Soundvx',
      debugShowCheckedModeBanner: false, // Remove debug banner
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
        canvasColor: const Color(0xFF121212), // For drawers etc
        cardColor: const Color(0xFF1E1E1E),
        primaryColor: const Color(0xFF3B82F6),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF3B82F6),
          surface: Color(0xFF1E1E1E),
          surfaceContainerHighest: Color(0xFF2C2C2C), // Slightly lighter surface
          onSurface: Colors.white,
          secondary: Color(0xFF8B5CF6), // Purple accent
        ),
        dividerColor: Colors.white12,
      ),
      home: const MainLayout(),
    );
  }
}
