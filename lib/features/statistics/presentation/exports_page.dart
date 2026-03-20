import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cross_file/cross_file.dart';
import 'package:open_filex/open_filex.dart';

class ExportsPage extends StatefulWidget {
  const ExportsPage({super.key});

  @override
  State<ExportsPage> createState() => _ExportsPageState();
}

class _ExportsPageState extends State<ExportsPage> {
  List<FileSystemEntity> _files = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadExports();
  }

  Future<void> _loadExports() async {
    setState(() {
      _isLoading = true;
    });

    final dir = await getApplicationDocumentsDirectory();
    final exportDir = Directory('${dir.path}/exports');

    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }

    final files =
        exportDir
            .listSync()
            .whereType<File>()
            .where((file) => file.path.toLowerCase().endsWith('.xlsx'))
            .toList()
          ..sort((a, b) => b.path.compareTo(a.path));

    if (!mounted) return;

    setState(() {
      _files = files;
      _isLoading = false;
    });
  }

  String _fileName(String path) {
    return path.split(Platform.pathSeparator).last;
  }

  Future<void> _shareFile(File file) async {
    final box = context.findRenderObject() as RenderBox?;

    await Share.shareXFiles(
      [XFile(file.path)],
      sharePositionOrigin: box == null
          ? null
          : box.localToGlobal(Offset.zero) & box.size,
    );
  }

  Future<void> _deleteFile(File file) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Export törlése'),
          content: Text(
            'Biztosan törölni szeretnéd ezt az export fájlt?\n\n${_fileName(file.path)}',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Mégse'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Törlés'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    await file.delete();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Az export fájl törölve lett.')),
    );

    await _loadExports();
  }

  Future<void> _openFile(File file) async {
    final result = await OpenFilex.open(file.path);

    if (!mounted) return;

    if (result.type != ResultType.done) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Nem sikerült megnyitni a fájlt: ${result.message}'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exportok'),
        actions: [
          IconButton(
            tooltip: 'Frissítés',
            onPressed: _loadExports,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _files.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Még nincs mentett Excel export.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _files.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final file = _files[index] as File;
                final stat = file.statSync();

                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.table_chart_outlined),
                    title: Text(_fileName(file.path)),
                    subtitle: Text('Módosítva: ${stat.modified}\n${file.path}'),
                    isThreeLine: true,
                    trailing: Wrap(
                      spacing: 4,
                      children: [
                        IconButton(
                          tooltip: 'Megnyitás',
                          onPressed: () => _openFile(file),
                          icon: const Icon(Icons.open_in_new),
                        ),
                        IconButton(
                          tooltip: 'Megosztás',
                          onPressed: () => _shareFile(file),
                          icon: const Icon(Icons.share_outlined),
                        ),
                        IconButton(
                          tooltip: 'Törlés',
                          onPressed: () => _deleteFile(file),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
