import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'dart:io';
import 'dart:convert';
import '../providers/shortcut_provider.dart';
import '../models/shortcut_key.dart';
import '../theme/app_theme.dart';
import '../services/export_service.dart';
import '../services/ads_service.dart';
import '../services/banner_ads_service.dart';
import '../widgets/connectivity_check_widget.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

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
  final ExportService _exportService = ExportService();
  final AdsService _adsService = AdsService();
  final BannerAdsService _bannerAdsService = BannerAdsService();
  
  BannerAd? _topBannerAd;
  BannerAd? _bottomBannerAd;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _adsService.loadRewardedAd();
    // Load banner ads after a short delay to ensure connectivity is ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBannerAds();
    });
  }

  void _loadBannerAds() {
    debugPrint('Loading banner ads...');
    
    // Load top banner ad
    _bannerAdsService.loadTopBannerAd(
      onAdLoaded: (ad) {
        debugPrint('Top banner ad loaded successfully');
        if (mounted) {
          setState(() {
            _topBannerAd = ad;
          });
        }
      },
      onAdFailedToLoad: (error) {
        debugPrint('Top banner ad failed: ${error.code} - ${error.message}');
        if (mounted) {
          setState(() {
            _topBannerAd = null;
          });
        }
      },
    );

    // Load bottom banner ad
    _bannerAdsService.loadBottomBannerAd(
      onAdLoaded: (ad) {
        debugPrint('Bottom banner ad loaded successfully');
        if (mounted) {
          setState(() {
            _bottomBannerAd = ad;
          });
        }
      },
      onAdFailedToLoad: (error) {
        debugPrint('Bottom banner ad failed: ${error.code} - ${error.message}');
        if (mounted) {
          setState(() {
            _bottomBannerAd = null;
          });
        }
      },
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _topBannerAd?.dispose();
    _bottomBannerAd?.dispose();
    _bannerAdsService.dispose();
    super.dispose();
  }

  Future<void> _showRewardedAdAndExport(String format) async {
    // Show reward ad before export
    final adShown = await _adsService.showRewardedAd(
      onRewarded: () {
        // Ad reward earned, proceed with export
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Thank you for watching the ad!'),
              duration: Duration(seconds: 1),
              backgroundColor: Colors.green,
            ),
          );
        }
        _performExport(format);
      },
      onError: (error) {
        // If ad fails or not ready, proceed with export anyway
        debugPrint('Ad error: $error');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error ?? 'Ad not available. Proceeding with export...'),
              duration: const Duration(seconds: 2),
            ),
          );
        }
        // Proceed with export even if ad fails
        Future.delayed(const Duration(milliseconds: 500), () {
          _performExport(format);
        });
      },
    );

    // If ad is not ready, proceed with export after a short delay
    if (!adShown) {
      await Future.delayed(const Duration(milliseconds: 500));
      _performExport(format);
    }
  }

  Future<void> _performExport(String format) async {
    setState(() {
      _isExporting = true;
      _progress = 0.0;
    });

    try {
      final provider = context.read<ShortcutProvider>();
      await provider.loadShortcuts();
      final shortcuts = provider.allShortcuts;

      if (shortcuts.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No shortcuts to export')),
          );
        }
        return;
      }

      setState(() {
        _progress = 0.3;
      });

      File? exportFile;

      if (format == 'JSON') {
        setState(() {
          _progress = 0.5;
        });
        final json = jsonEncode(shortcuts.map((s) => s.toJson()).toList());
        final tempDir = await getTemporaryDirectory();
        final file = File(path.join(
          tempDir.path,
          'shortcuts_export_${DateTime.now().millisecondsSinceEpoch}.json',
        ));
        await file.writeAsString(json, encoding: utf8);
        exportFile = file;
      } else if (format == 'CSV') {
        setState(() {
          _progress = 0.5;
        });
        exportFile = await _exportService.exportToCSV(shortcuts);
      } else if (format == 'IFC') {
        setState(() {
          _progress = 0.3;
        });
        exportFile = await _exportService.exportToIFC(shortcuts);
      }

      setState(() {
        _progress = 0.9;
      });

      if (exportFile != null && await exportFile.exists()) {
        final xFile = XFile(exportFile.path);
        // Use shareXFiles without await to avoid callback error
        Share.shareXFiles([xFile], text: 'Shortcuts Export').then((_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('$format export successful!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        }).catchError((error) {
          debugPrint('Share error: $error');
          // Still show success message even if share dialog has issues
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('$format file created successfully!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        });
      }

      setState(() {
        _progress = 1.0;
      });

      // Reload ad for next export
      _adsService.loadRewardedAd();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: Colors.red,
          ),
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

  Future<void> _exportShortcuts(String format) async {
    await _showRewardedAdAndExport(format);
  }

  Future<void> _importShortcuts() async {
    setState(() {
      _isImporting = true;
      _progress = 0.0;
    });

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'csv', 'zip', 'ifczip'],
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final extension = path.extension(file.path).toLowerCase();
        
        setState(() {
          _progress = 0.2;
        });

        final provider = context.read<ShortcutProvider>();
        List<ShortcutKey> shortcutsToImport = [];

        if (extension == '.json') {
          final content = await file.readAsString();
          final json = jsonDecode(content) as List;
          shortcutsToImport = json.map((item) => ShortcutKey.fromJson(item)).toList();
        } else if (extension == '.zip' || extension == '.ifczip') {
          shortcutsToImport = await _exportService.importFromIFC(file);
        } else if (extension == '.csv') {
          // CSV import can be implemented if needed
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('CSV import not yet supported')),
            );
          }
          return;
        }

        setState(() {
          _progress = 0.4;
        });

        for (int i = 0; i < shortcutsToImport.length; i++) {
          await provider.addShortcut(shortcutsToImport[i]);
          setState(() {
            _progress = 0.4 + ((i + 1) / shortcutsToImport.length) * 0.6;
          });
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Successfully imported ${shortcutsToImport.length} shortcut(s)'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Import failed: $e'),
            backgroundColor: Colors.red,
          ),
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
    return ConnectivityCheckWidget(
      onConnected: () {
        // Connection established - reload banner ads
        if (mounted) {
          _loadBannerAds();
        }
      },
      onDisconnected: () {
        // Connection lost
        debugPrint('Connection lost - banner ads may not load');
      },
      child: Scaffold(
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
        body: Column(
          children: [
            // Top Banner Ad - Always show container
            Container(
              alignment: Alignment.center,
              width: double.infinity,
              height: _topBannerAd != null 
                  ? _topBannerAd!.size.height.toDouble() 
                  : 50.0,
              color: _topBannerAd != null ? Colors.grey[200] : Colors.transparent,
              child: _topBannerAd != null
                  ? AdWidget(ad: _topBannerAd!)
                  : const SizedBox(
                      height: 50,
                      child: Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
            ),
            // Tab Content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildExportTab(),
                  _buildImportTab(),
                ],
              ),
            ),
            // Bottom Banner Ad - Always show container
            Container(
              alignment: Alignment.center,
              width: double.infinity,
              height: _bottomBannerAd != null 
                  ? _bottomBannerAd!.size.height.toDouble() 
                  : 50.0,
              color: _bottomBannerAd != null ? Colors.grey[200] : Colors.transparent,
              child: _bottomBannerAd != null
                  ? AdWidget(ad: _bottomBannerAd!)
                  : const SizedBox(
                      height: 50,
                      child: Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExportTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: AppTheme.primaryColor.withOpacity(0.1),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: AppTheme.primaryColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Watch a reward ad to export your shortcuts',
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        )
            .animate()
            .fadeIn(duration: 500.ms)
            .slideY(begin: -0.2, end: 0),
        const SizedBox(height: 16),
        const Text(
          'Choose export format:',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildFormatOption('JSON', 'Export as JSON file', Icons.code),
        _buildFormatOption('CSV', 'Export as CSV file (spreadsheet compatible)', Icons.table_chart),
        _buildFormatOption('IFC', 'Export as IFC.zip package (CSV + images + links + metadata)', Icons.archive),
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
          const SizedBox(height: 8),
          Center(
            child: Text(
              '${(_progress * 100).toInt()}%',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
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
        const SizedBox(height: 8),
        Text(
          'Supported formats: JSON, CSV, ZIP (IFC format)',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: _isImporting ? null : _importShortcuts,
          icon: const Icon(Icons.upload_file),
          label: const Text('Select File'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.all(16),
            backgroundColor: AppTheme.primaryColor,
            foregroundColor: Colors.white,
          ),
        )
            .animate()
            .fadeIn(duration: 500.ms)
            .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.0, 1.0)),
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
            child: Text(
              '${(_progress * 100).toInt()}%',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFormatOption(String format, String description, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
          child: Icon(icon, color: AppTheme.primaryColor),
        ),
        title: Text(
          format,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(description),
        trailing: const Icon(Icons.chevron_right),
        onTap: _isExporting
            ? null
            : () {
                _exportShortcuts(format);
              },
      ),
    )
        .animate()
        .fadeIn(duration: 300.ms)
        .slideX(begin: -0.1, end: 0);
  }
}
