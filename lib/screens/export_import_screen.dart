import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'dart:io';
import 'dart:convert';
import '../providers/shortcut_provider.dart';
import '../models/shortcut_key.dart';
import '../theme/app_theme.dart';

class ExportImportScreen extends StatefulWidget {
  const ExportImportScreen({super.key});

  @override
  State<ExportImportScreen> createState() => _ExportImportScreenState();
}

class _ExportImportScreenState extends State<ExportImportScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isExporting = false;
  bool _isImporting = false;
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _exportShortcuts(String format) async {
    setState(() {
      _isExporting = true;
      _progress = 0.0;
    });

    try {
      final provider = context.read<ShortcutProvider>();
      await provider.loadShortcuts();
      final shortcuts = provider.shortcuts;

      if (format == 'JSON') {
        final json = jsonEncode(shortcuts.map((s) => s.toJson()).toList());
        final file = XFile.fromData(
          utf8.encode(json),
          mimeType: 'application/json',
          name: 'shortcuts_export.json',
        );
        await Share.shareXFiles([file]);
      } else if (format == 'CSV') {
        // Implement CSV export
      } else if (format == 'IFC') {
        // Implement IFC export (zip with images + metadata)
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isExporting = false;
          _progress = 0.0;
        });
      }
    }
  }

  Future<void> _importShortcuts() async {
    setState(() {
      _isImporting = true;
      _progress = 0.0;
    });

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'csv', 'ifczip'],
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final content = await file.readAsString();
        final json = jsonDecode(content) as List;

        final provider = context.read<ShortcutProvider>();
        for (int i = 0; i < json.length; i++) {
          final shortcut = ShortcutKey.fromJson(json[i]);
          await provider.addShortcut(shortcut);
          setState(() {
            _progress = (i + 1) / json.length;
          });
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Import successful')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Import failed: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isImporting = false;
          _progress = 0.0;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Export / Import'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Export'),
            Tab(text: 'Import'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildExportTab(),
          _buildImportTab(),
        ],
      ),
    );
  }

  Widget _buildExportTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Choose export format:',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildFormatOption('JSON', 'Export as JSON file'),
        _buildFormatOption('CSV', 'Export as CSV file'),
        _buildFormatOption('IFC', 'Export as IFC package (images + metadata)'),
        if (_isExporting) ...[
          const SizedBox(height: 24),
          const Center(
            child: SpinKitSpinningLines(
              color: AppTheme.primaryColor,
              size: 50,
            ),
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(value: _progress),
        ],
      ],
    );
  }

  Widget _buildImportTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Import shortcuts from file:',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _isImporting ? null : _importShortcuts,
          icon: const Icon(Icons.upload_file),
          label: const Text('Select File'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.all(16),
          ),
        ),
        if (_isImporting) ...[
          const SizedBox(height: 24),
          const Center(
            child: SpinKitSpinningLines(
              color: AppTheme.primaryColor,
              size: 50,
            ),
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(value: _progress),
          const SizedBox(height: 8),
          Center(
            child: Text('${(_progress * 100).toInt()}%'),
          ),
        ],
      ],
    );
  }

  Widget _buildFormatOption(String format, String description) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(format),
        subtitle: Text(description),
        trailing: const Icon(Icons.chevron_right),
        onTap: _isExporting ? null : () => _exportShortcuts(format),
      ),
    );
  }
}

