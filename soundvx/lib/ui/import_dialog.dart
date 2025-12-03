import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soundvx/logic/import_manager.dart';
import 'package:path/path.dart' as p;

class ImportDialog extends ConsumerStatefulWidget {
  final String folderPath;

  const ImportDialog({super.key, required this.folderPath});

  @override
  ConsumerState<ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends ConsumerState<ImportDialog> {
  late TextEditingController _nameController;
  late TextEditingController _genreController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: p.basename(widget.folderPath));
    _genreController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _genreController.dispose();
    super.dispose();
  }

  void _import() {
    final name = _nameController.text;
    final genre = _genreController.text;

    ref.read(importProvider.notifier).importLibrary(
      widget.folderPath,
      libraryName: name.isEmpty ? null : name,
      genre: genre.isEmpty ? null : genre,
    );

    Navigator.of(context).pop();
  }

  void _quickImport() {
     ref.read(importProvider.notifier).importLibrary(
      widget.folderPath,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Import Library'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Folder: ${widget.folderPath}'),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Library Name'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _genreController,
            decoration: const InputDecoration(labelText: 'Genre (Optional)'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _quickImport,
          child: const Text('Quick Import'),
        ),
        FilledButton(
          onPressed: _import,
          child: const Text('Import'),
        ),
      ],
    );
  }
}
