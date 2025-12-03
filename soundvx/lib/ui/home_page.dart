import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:super_drag_and_drop/super_drag_and_drop.dart';
import 'package:file_selector/file_selector.dart';
import 'package:soundvx/logic/import_manager.dart';
import 'package:soundvx/ui/import_dialog.dart';
import 'package:soundvx/ui/sample_list.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final importState = ref.watch(importProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Soundvx'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _pickFolder(context),
            tooltip: 'Add Library',
          )
        ],
      ),
      body: DropRegion(
        formats: Formats.standardFormats,
        onDropOver: (event) {
          setState(() {
            _isHovering = true;
          });
          return DropOperation.copy;
        },
        onDropLeave: (event) {
          setState(() {
            _isHovering = false;
          });
        },
        onPerformDrop: (event) async {
           setState(() {
            _isHovering = false;
          });
          // Handle drop
          // We look for URIs or File paths
          final item = event.session.items.first;
          final reader = item.dataReader;

          // super_drag_and_drop gives us ability to read file paths if available
          // We need to check if we can get a path.
          // On desktop, it usually provides a file path.

          if (reader != null) {
             // In recent versions we can try getting format specific data
             // But simplest is using `getFile` if supported or check for URI.
             // Actually, `item.dataReader!.getValue(Formats.fileUri)` is common.

             // For this implementation I will assume I can get the path.
             // If not, I'll show error.
             // NOTE: super_drag_and_drop handles reading asynchronously.

             reader.getValue<Uri>(Formats.fileUri, (uri) {
               if (uri != null) {
                  _showImportDialog(context, uri.toFilePath());
               }
             });
          }
        },
        child: Stack(
          children: [
            const SampleList(),
            if (_isHovering)
              Container(
                color: Colors.blue.withValues(alpha: 0.3),
                child: Center(
                  child: Text(
                    'Drop Folder Here',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                ),
              ),
            if (importState.isScanning)
              _buildProgress(importState),
          ],
        ),
      ),
    );
  }

  Widget _buildProgress(ImportState state) {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 20),
                Text('Importing: ${state.currentFile ?? "Scanning..."}'),
                Text('${state.filesProcessed} / ${state.filesFound}'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickFolder(BuildContext context) async {
    final String? directoryPath = await getDirectoryPath();
    if (directoryPath != null) {
      if (mounted) {
         _showImportDialog(context, directoryPath);
      }
    }
  }

  void _showImportDialog(BuildContext context, String path) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => ImportDialog(folderPath: path),
    );
  }
}
