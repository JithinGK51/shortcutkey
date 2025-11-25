import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'dart:io';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../utils/theme_utils.dart';
import '../services/storage_service.dart';
import 'privacy_policy_screen.dart';
import 'about_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final Map<String, bool> _expandedSections = {};

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          _buildSection(
            'Appearance',
            [
              ListTile(
                title: const Text('Theme Mode'),
                subtitle: Text(_getThemeModeLabel(settings.themeMode)),
                trailing: PopupMenuButton<ThemeMode>(
                  icon: Icon(
                    _getThemeModeIcon(settings.themeMode),
                    color: context.accentColor,
                  ),
                  onSelected: (ThemeMode mode) {
                    settings.setThemeMode(mode);
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem<ThemeMode>(
                      value: ThemeMode.light,
                      child: const Row(
                        children: [
                          Icon(Icons.light_mode, size: 20),
                          SizedBox(width: 12),
                          Text('Light'),
                        ],
                      ),
                    ),
                    PopupMenuItem<ThemeMode>(
                      value: ThemeMode.dark,
                      child: const Row(
                        children: [
                          Icon(Icons.dark_mode, size: 20),
                          SizedBox(width: 12),
                          Text('Dark'),
                        ],
                      ),
                    ),
                    PopupMenuItem<ThemeMode>(
                      value: ThemeMode.system,
                      child: const Row(
                        children: [
                          Icon(Icons.brightness_auto, size: 20),
                          SizedBox(width: 12),
                          Text('System'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              ListTile(
                title: const Text('Accent Color'),
                subtitle: Text(
                  AppTheme.accentColors[settings.accentColorIndex].name,
                  style: TextStyle(
                    color: AppTheme.accentColors[settings.accentColorIndex].color,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                trailing: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.getAccentColor(settings.accentColorIndex),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.grey.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                ),
                onTap: () {
                  _showAccentColorPicker(context, settings);
                },
              ),
            ],
          ),
          _buildSection(
            'Storage',
            [
              FutureBuilder<Directory>(
                future: StorageService().appDir,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    final storagePath = snapshot.data!.path;
                    return ListTile(
                      title: const Text('Storage Location'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            'Local Storage',
                            style: TextStyle(
                              color: context.accentColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            storagePath,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.folder_open),
                            onPressed: () async {
                              await _showStorageInfo(context, storagePath);
                            },
                            tooltip: 'View Storage Info',
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                      onTap: () async {
                        await _showStorageInfo(context, storagePath);
                      },
                    );
                  } else if (snapshot.hasError) {
                    return ListTile(
                      title: const Text('Storage Location'),
                      subtitle: Text(
                        'Error: ${snapshot.error}',
                        style: TextStyle(color: Colors.red[600]),
                      ),
                    );
                  } else {
                    return const ListTile(
                      title: Text('Storage Location'),
                      subtitle: Text('Loading...'),
                      trailing: CircularProgressIndicator(),
                    );
                  }
                },
              ),
              FutureBuilder<Map<String, dynamic>>(
                future: _getStorageStats(),
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    final stats = snapshot.data!;
                    return ListTile(
                      title: const Text('Storage Usage'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            'Database: ${stats['dbSize']}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            'Images: ${stats['imagesSize']}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          Text(
                            'Total: ${stats['totalSize']}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: context.accentColor,
                            ),
                          ),
                        ],
                      ),
                      trailing: Icon(
                        Icons.storage,
                        color: context.accentColor,
                      ),
                    );
                  } else {
                    return const ListTile(
                      title: Text('Storage Usage'),
                      subtitle: Text('Calculating...'),
                      trailing: CircularProgressIndicator(),
                    );
                  }
                },
              ),
              ListTile(
                title: const Text('Cloud Sync'),
                subtitle: const Text('Coming Soon'),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Soon',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Cloud Sync feature coming soon!'),
                      duration: Duration(milliseconds: 100),
                    ),
                  );
                },
              ),
            ],
          ),
          _buildSection(
            'Accessibility',
            [
              SwitchListTile(
                title: const Text('Reduced Motion'),
                subtitle: const Text('Reduce non-essential animations'),
                value: settings.reducedMotion,
                onChanged: (value) {
                  settings.setReducedMotion(value);
                },
              ),
              SwitchListTile(
                title: const Text('Large Tap Targets'),
                subtitle: const Text('Increase touch target size'),
                value: settings.largeTapTargets,
                onChanged: (value) {
                  settings.setLargeTapTargets(value);
                },
              ),
            ],
          ),
          _buildSection(
            'Privacy',
            [
              ListTile(
                title: const Text('Privacy Policy'),
                subtitle: const Text('View our privacy policy'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const PrivacyPolicyScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          _buildSection(
            'About',
            [
              ListTile(
                title: const Text('About'),
                subtitle: const Text('App information and features'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const AboutScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    final isExpanded = _expandedSections[title] ?? false;
    return Card(
      margin: const EdgeInsets.all(8),
      child: ExpansionTile(
        title: Text(title),
        initiallyExpanded: isExpanded,
        onExpansionChanged: (expanded) {
          setState(() {
            _expandedSections[title] = expanded;
          });
        },
        children: children,
      ),
    );
  }

  void _showAccentColorPicker(BuildContext context, SettingsProvider settings) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose Accent Color',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 3.2,
              ),
              itemCount: AppTheme.accentColors.length,
              itemBuilder: (context, index) {
                final colorOption = AppTheme.accentColors[index];
                final isSelected = settings.accentColorIndex == index;
                return InkWell(
                  onTap: () {
                    settings.setAccentColorIndex(index);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Accent color changed to ${colorOption.name}'),
                        duration: const Duration(milliseconds: 100),
                        backgroundColor: colorOption.color,
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: colorOption.color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? colorOption.color
                            : Colors.grey.withOpacity(0.3),
                        width: isSelected ? 3 : 1,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: colorOption.color,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colorOption.color == const Color(0xFFFFFFFF) 
                                  ? Colors.grey.withOpacity(0.3)
                                  : Colors.white,
                              width: 2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            colorOption.name,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? colorOption.color
                                  : Theme.of(context).textTheme.bodyLarge?.color,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isSelected)
                          Padding(
                            padding: const EdgeInsets.only(left: 4),
                            child: Icon(
                              Icons.check_circle,
                              color: colorOption.color,
                              size: 20,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  String _getThemeModeLabel(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light Mode';
      case ThemeMode.dark:
        return 'Dark Mode';
      case ThemeMode.system:
        return 'Follow System';
    }
  }

  IconData _getThemeModeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return Icons.light_mode;
      case ThemeMode.dark:
        return Icons.dark_mode;
      case ThemeMode.system:
        return Icons.brightness_auto;
    }
  }

  Future<Map<String, dynamic>> _getStorageStats() async {
    try {
      final storageService = StorageService();
      final appDir = await storageService.appDir;
      final imagesDir = await storageService.imagesDir;
      
      // Get database size
      final dbPath = await getDatabasesPath();
      final dbFile = File('$dbPath/shortcuts.db');
      int dbSize = 0;
      if (await dbFile.exists()) {
        dbSize = await dbFile.length();
      }
      
      // Get images directory size
      int imagesSize = 0;
      if (await imagesDir.exists()) {
        await for (var entity in imagesDir.list(recursive: true)) {
          if (entity is File) {
            imagesSize += await entity.length();
          }
        }
      }
      
      // Get chunks directory size
      int chunksSize = 0;
      final chunksDir = await storageService.chunksDir;
      if (await chunksDir.exists()) {
        await for (var entity in chunksDir.list(recursive: true)) {
          if (entity is File) {
            chunksSize += await entity.length();
          }
        }
      }
      
      final totalSize = dbSize + imagesSize + chunksSize;
      
      return {
        'dbSize': _formatBytes(dbSize),
        'imagesSize': _formatBytes(imagesSize),
        'chunksSize': _formatBytes(chunksSize),
        'totalSize': _formatBytes(totalSize),
      };
    } catch (e) {
      return {
        'dbSize': 'Error',
        'imagesSize': 'Error',
        'chunksSize': 'Error',
        'totalSize': 'Error',
      };
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  Future<void> _showStorageInfo(BuildContext context, String storagePath) async {
    final stats = await _getStorageStats();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.storage, color: context.accentColor),
            const SizedBox(width: 8),
            const Text('Storage Information'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildInfoRow('Storage Path', storagePath),
              const Divider(),
              _buildInfoRow('Database Size', stats['dbSize'] ?? 'N/A'),
              _buildInfoRow('Images Size', stats['imagesSize'] ?? 'N/A'),
              _buildInfoRow('Chunks Size', stats['chunksSize'] ?? 'N/A'),
              const Divider(),
              _buildInfoRow(
                'Total Size',
                stats['totalSize'] ?? 'N/A',
                isBold: true,
                accentColor: context.accentColor,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          TextButton.icon(
            onPressed: () async {
              try {
                final directory = Directory(storagePath);
                if (await directory.exists()) {
                  // On mobile, we can't directly open file manager, but we can show the path
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Storage path: $storagePath'),
                      duration: const Duration(milliseconds: 100),
                      action: SnackBarAction(
                        label: 'Copy',
                        onPressed: () {
                          // Copy to clipboard would require clipboard package
                        },
                      ),
                    ),
                  );
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error: $e'),
                    backgroundColor: Colors.red,
                    duration: const Duration(milliseconds: 100),
                  ),
                );
              }
              Navigator.pop(context);
            },
            icon: const Icon(Icons.folder_open),
            label: const Text('View Path'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isBold = false, Color? accentColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                color: accentColor ?? Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

