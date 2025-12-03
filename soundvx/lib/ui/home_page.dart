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

    return DropRegion(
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
        final item = event.session.items.first;
        final reader = item.dataReader;

        if (reader != null) {
           reader.getValue<Uri>(Formats.fileUri, (uri) {
             if (uri != null) {
                _showImportDialog(context, uri.toFilePath());
             }
           });
        }
      },
      child: Stack(
        children: [
          // Background / List
          Column(
            children: [
               // Header / Filters could go here
               Container(
                 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                 decoration: const BoxDecoration(
                   border: Border(bottom: BorderSide(color: Colors.white12)),
                 ),
                 child: Row(
                   children: [
                     Text('Sounds', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                     const Spacer(),
                     // Example Filters
                     _buildFilterChip('Instruments'),
                     const SizedBox(width: 8),
                     _buildFilterChip('Genres'),
                     const SizedBox(width: 8),
                     _buildFilterChip('Key'),
                     const SizedBox(width: 8),
                     _buildFilterChip('BPM'),
                   ],
                 ),
               ),
               // List
               Expanded(
                 child: SampleList(
                   onOpenLibrary: () => _pickFolder(context),
                 ),
               ),
            ],
          ),

          if (_isHovering)
            Container(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.2),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    border: Border.all(color: Theme.of(context).primaryColor, width: 2),
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.black54,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.drive_folder_upload, size: 64, color: Theme.of(context).primaryColor),
                      const SizedBox(height: 16),
                      Text(
                        'Drop Folder to Import',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),

          if (importState.isScanning)
            _buildProgress(importState),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white24),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          const SizedBox(width: 4),
          const Icon(Icons.keyboard_arrow_down, size: 14, color: Colors.white54),
        ],
      ),
    );
  }

  Widget _buildProgress(ImportState state) {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 20),
              Text(
                'Importing Library',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                state.currentFile != null ? 'Processing: ${state.currentFile}' : 'Scanning...',
                style: const TextStyle(color: Colors.white54, fontSize: 12),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: state.filesFound > 0 ? state.filesProcessed / state.filesFound : null,
              ),
              const SizedBox(height: 8),
              Text('${state.filesProcessed} / ${state.filesFound}'),
            ],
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
