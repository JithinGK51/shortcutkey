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
import '../utils/theme_utils.dart';
import '../utils/toast_service.dart';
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
  String _selectedExportFormat = 'JSON'; // Default format
  File? _lastExportedFile; // Store last exported file
  String? _lastExportedFormat; // Store last exported format
  final ExportService _exportService = ExportService();
  final AdsService _adsService = AdsService();
  final BannerAdsService _bannerAdsService = BannerAdsService();
  
  BannerAd? _topBannerAd;
  BannerAd? _bottomBannerAd;
  
  final List<Map<String, dynamic>> _exportFormats = [
    {
      'name': 'JSON',
      'description': 'JSON file format (best for backup and restore)',
      'icon': Icons.code,
      'extension': '.json',
    },
    {
      'name': 'CSV',
      'description': 'CSV file format (spreadsheet compatible)',
      'icon': Icons.table_chart,
      'extension': '.csv',
    },
    {
      'name': 'IFC',
      'description': 'IFC.zip package (CSV + images + links + metadata)',
      'icon': Icons.archive,
      'extension': '.zip',
    },
  ];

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
          ToastService.showSuccess(
            context,
            message: 'Thank you for watching the ad!',
            duration: const Duration(milliseconds: 300),
          );
        }
        _performExport(format);
      },
      onError: (error) {
        // If ad fails or not ready, proceed with export anyway
        debugPrint('Ad error: $error');
        if (mounted) {
          ToastService.showInfo(
            context,
            message: error ?? 'Ad not available. Proceeding with export...',
            duration: const Duration(milliseconds: 300),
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
      _lastExportedFile = null; // Reset previous export
      _lastExportedFormat = null;
    });

    try {
      final provider = context.read<ShortcutProvider>();
      await provider.loadShortcuts();
      final shortcuts = provider.allShortcuts;

      if (shortcuts.isEmpty) {
        if (mounted) {
          ToastService.showWarning(
            context,
            message: 'No shortcuts to export',
            duration: const Duration(milliseconds: 300),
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
        // Store exported file for download/share options
        final file = exportFile; // Store in non-nullable variable
        _lastExportedFile = file;
        _lastExportedFormat = format;
        
        setState(() {
          _progress = 1.0;
        });

        // Show download/share options dialog
        if (mounted) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _showExportSuccessDialog(format, file);
            }
          });
        }
      } else {
        setState(() {
          _progress = 1.0;
        });
      }

      // Reload ad for next export
      _adsService.loadRewardedAd();
    } catch (e) {
      if (mounted) {
        ToastService.showError(
          context,
          message: 'Export failed: $e',
          duration: const Duration(milliseconds: 300),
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

  Future<void> _showExportSuccessDialog(String format, File exportFile) async {
    final accentColor = context.accentColor;
    final extension = _exportFormats.firstWhere((f) => f['name'] == format)['extension'] as String;
    final fileName = 'shortcuts_export_${DateTime.now().millisecondsSinceEpoch}$extension';
    final formatIcon = _exportFormats.firstWhere((f) => f['name'] == format)['icon'] as IconData;
    final fileSize = await exportFile.length();
    final fileSizeText = _formatFileSize(fileSize);

    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.all(20),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.darkBackground,
                AppTheme.darkBackground.withOpacity(0.95),
              ],
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: accentColor.withOpacity(0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: accentColor.withOpacity(0.3),
                blurRadius: 30,
                spreadRadius: 5,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 40,
                spreadRadius: 0,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Success Icon with Animation
              Container(
                margin: const EdgeInsets.only(top: 32, bottom: 8),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Pulsing background circle
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            accentColor.withOpacity(0.2),
                            accentColor.withOpacity(0.05),
                          ],
                        ),
                      ),
                    )
                        .animate(onPlay: (controller) => controller.repeat())
                        .scale(
                          begin: const Offset(1.0, 1.0),
                          end: const Offset(1.3, 1.3),
                          duration: 2000.ms,
                          curve: Curves.easeInOut,
                        )
                        .then()
                        .scale(
                          begin: const Offset(1.3, 1.3),
                          end: const Offset(1.0, 1.0),
                          duration: 2000.ms,
                          curve: Curves.easeInOut,
                        ),
                    // Main icon container
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            accentColor,
                            accentColor.withOpacity(0.8),
                          ],
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withOpacity(0.5),
                            blurRadius: 20,
                            spreadRadius: 2,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        color: Colors.white,
                        size: 50,
                      ),
                    )
                        .animate()
                        .scale(
                          begin: const Offset(0.0, 0.0),
                          end: const Offset(1.0, 1.0),
                          duration: 500.ms,
                          curve: Curves.elasticOut,
                        )
                        .fadeIn(duration: 400.ms),
                  ],
                ),
              ),
              
              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                child: Column(
                  children: [
                    Text(
                      'Export Successful!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(duration: 400.ms, delay: 200.ms)
                        .slideY(begin: -0.2, end: 0),
                    const SizedBox(height: 12),
                    Text(
                      'Your shortcuts have been exported successfully',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 15,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(duration: 400.ms, delay: 300.ms)
                        .slideY(begin: 0.2, end: 0),
                  ],
                ),
              ),

              // File Info Card
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: accentColor.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            accentColor.withOpacity(0.3),
                            accentColor.withOpacity(0.15),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        formatIcon,
                        color: accentColor,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            format,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$fileSizeText • ${path.basename(exportFile.path)}',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.6),
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 400.ms)
                  .slideX(begin: -0.2, end: 0),

              const SizedBox(height: 8),

              // Action Buttons
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Download Button
                    _buildModernActionButton(
                      context,
                      'Download to Device',
                      Icons.download_rounded,
                      accentColor,
                      Colors.blue,
                      () async {
                        Navigator.pop(context);
                        await _downloadFile(exportFile, fileName);
                      },
                    )
                        .animate()
                        .fadeIn(duration: 400.ms, delay: 500.ms)
                        .slideY(begin: 0.3, end: 0),
                    const SizedBox(height: 12),
                    // Share Button
                    _buildModernActionButton(
                      context,
                      'Share File',
                      Icons.share_rounded,
                      accentColor,
                      Colors.green,
                      () async {
                        Navigator.pop(context);
                        await _shareFile(exportFile, format);
                      },
                    )
                        .animate()
                        .fadeIn(duration: 400.ms, delay: 600.ms)
                        .slideY(begin: 0.3, end: 0),
                    const SizedBox(height: 12),
                    // Cancel Button
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
                        minimumSize: const Size(double.infinity, 50),
                      ),
                      child: Text(
                        'Close',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    )
                        .animate()
                        .fadeIn(duration: 300.ms, delay: 700.ms),
                  ],
                ),
              ),
            ],
          ),
        )
            .animate()
            .fadeIn(duration: 300.ms)
            .scale(
              begin: const Offset(0.8, 0.8),
              end: const Offset(1.0, 1.0),
              duration: 400.ms,
              curve: Curves.easeOutBack,
            ),
      ),
    );
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  Widget _buildModernActionButton(
    BuildContext context,
    String label,
    IconData icon,
    Color accentColor,
    Color buttonColor,
    VoidCallback onPressed,
  ) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            buttonColor,
            buttonColor.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: buttonColor.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 24),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  Future<void> _downloadFile(File sourceFile, String fileName) async {
    try {
      Directory? downloadsDir;
      String downloadPath;

      // Try to get external storage directory (Android Downloads folder)
      try {
        if (Platform.isAndroid) {
          // For Android, try to access the public Downloads directory
          final externalDir = await getExternalStorageDirectory();
          if (externalDir != null) {
            // Navigate to Downloads folder from external storage
            // Path: /storage/emulated/0/Download or /storage/emulated/0/Downloads
            final parentDir = externalDir.parent.parent.parent;
            final possiblePaths = [
              path.join(parentDir.path, 'Download'),
              path.join(parentDir.path, 'Downloads'),
              path.join(externalDir.path, 'Download'),
              path.join(externalDir.path, 'Downloads'),
            ];

            // Try each possible path
            for (final possiblePath in possiblePaths) {
              final dir = Directory(possiblePath);
              if (await dir.exists()) {
                downloadsDir = dir;
                break;
              }
            }

            // If Downloads folder doesn't exist, create it in external storage
            if (downloadsDir == null) {
              downloadsDir = Directory(path.join(externalDir.path, 'Download'));
              await downloadsDir.create(recursive: true);
            }
          }
        }
      } catch (e) {
        debugPrint('Error accessing external storage: $e');
      }

      // Fallback to app documents directory if external storage failed
      if (downloadsDir == null) {
        final documentsDir = await getApplicationDocumentsDirectory();
        downloadsDir = Directory(path.join(documentsDir.path, 'Downloads'));
        if (!await downloadsDir.exists()) {
          await downloadsDir.create(recursive: true);
        }
      }

      // Ensure we have a valid directory
      if (downloadsDir == null) {
        throw Exception('Unable to access Downloads directory');
      }

      // Copy file to downloads folder
      downloadPath = path.join(downloadsDir.path, fileName);
      final destFile = File(downloadPath);
      
      // If file exists, add timestamp to filename
      if (await destFile.exists()) {
        final nameWithoutExt = path.basenameWithoutExtension(fileName);
        final ext = path.extension(fileName);
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        downloadPath = path.join(downloadsDir.path, '${nameWithoutExt}_$timestamp$ext');
      }
      
      final finalDestFile = File(downloadPath);
      await sourceFile.copy(finalDestFile.path);

      if (mounted) {
        // Show success dialog with full path
        _showDownloadSuccessDialog(downloadPath, fileName);
      }
    } catch (e) {
      if (mounted) {
        ToastService.showError(
          context,
          message: 'Download failed: $e',
          duration: const Duration(milliseconds: 300),
        );
      }
    }
  }

  Future<void> _shareFile(File exportFile, String format) async {
    try {
      final xFile = XFile(exportFile.path);
      await Share.shareXFiles(
        [xFile],
        text: 'Shortcuts Export ($format)',
        subject: 'My Shortcuts Export',
      );
      
      if (mounted) {
        ToastService.showSuccess(
          context,
          message: 'File shared successfully!',
          duration: const Duration(milliseconds: 300),
        );
      }
    } catch (e) {
      if (mounted) {
        ToastService.showError(
          context,
          message: 'Share failed: $e',
          duration: const Duration(milliseconds: 300),
        );
      }
    }
  }

  Future<void> _showDownloadSuccessDialog(String downloadPath, String fileName) async {
    final accentColor = context.accentColor;
    final fileSize = await File(downloadPath).length();
    final fileSizeText = _formatFileSize(fileSize);

    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.all(20),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.darkBackground,
                AppTheme.darkBackground.withOpacity(0.95),
              ],
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: accentColor.withOpacity(0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: accentColor.withOpacity(0.3),
                blurRadius: 30,
                spreadRadius: 5,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Success Icon
              Container(
                margin: const EdgeInsets.only(top: 32, bottom: 8),
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.green,
                        Colors.green.withOpacity(0.8),
                      ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.5),
                        blurRadius: 20,
                        spreadRadius: 2,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.download_done,
                    color: Colors.white,
                    size: 50,
                  ),
                )
                    .animate()
                    .scale(
                      begin: const Offset(0.0, 0.0),
                      end: const Offset(1.0, 1.0),
                      duration: 500.ms,
                      curve: Curves.elasticOut,
                    )
                    .fadeIn(duration: 400.ms),
              ),
              
              // Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                child: Column(
                  children: [
                    const Text(
                      'Download Successful!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(duration: 400.ms, delay: 200.ms)
                        .slideY(begin: -0.2, end: 0),
                    const SizedBox(height: 12),
                    Text(
                      'File saved to Downloads folder',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 15,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(duration: 400.ms, delay: 300.ms)
                        .slideY(begin: 0.2, end: 0),
                  ],
                ),
              ),

              // File Info Card
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: accentColor.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                accentColor.withOpacity(0.3),
                                accentColor.withOpacity(0.15),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.insert_drive_file,
                            color: accentColor,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                fileName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                fileSizeText,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.6),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.folder,
                                color: accentColor,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Location:',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.7),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SelectableText(
                            downloadPath,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(duration: 400.ms, delay: 400.ms)
                  .slideX(begin: -0.2, end: 0),

              const SizedBox(height: 8),

              // Close Button
              Padding(
                padding: const EdgeInsets.all(24),
                child: _buildModernActionButton(
                  context,
                  'Close',
                  Icons.check,
                  accentColor,
                  Colors.green,
                  () {
                    Navigator.pop(context);
                  },
                )
                    .animate()
                    .fadeIn(duration: 400.ms, delay: 500.ms)
                    .slideY(begin: 0.3, end: 0),
              ),
            ],
          ),
        ),
      ),
    );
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
            ToastService.showWarning(
              context,
              message: 'CSV import not yet supported',
              duration: const Duration(milliseconds: 300),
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
          ToastService.showSuccess(
            context,
            message: 'Successfully imported ${shortcutsToImport.length} shortcut(s)',
            duration: const Duration(milliseconds: 300),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ToastService.showError(
          context,
          message: 'Import failed: $e',
          duration: const Duration(milliseconds: 300),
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
    final accentColor = context.accentColor;
    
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
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.darkBackground,
                AppTheme.primaryColor.withOpacity(0.3),
                AppTheme.darkBackground,
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
          child: Column(
            children: [
              // Top Banner Ad
              Container(
                alignment: Alignment.center,
                width: double.infinity,
                height: _topBannerAd != null 
                    ? _topBannerAd!.size.height.toDouble() 
                    : 50.0,
                color: Colors.transparent,
                child: _topBannerAd != null
                    ? AdWidget(ad: _topBannerAd!)
                    : const SizedBox.shrink(),
              ),
              // Custom AppBar
              _buildModernAppBar(accentColor),
              // Tab Content
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildExportTab(accentColor),
                    _buildImportTab(accentColor),
                  ],
                ),
              ),
              // Bottom Banner Ad
              Container(
                alignment: Alignment.center,
                width: double.infinity,
                height: _bottomBannerAd != null 
                    ? _bottomBannerAd!.size.height.toDouble() 
                    : 50.0,
                color: Colors.transparent,
                child: _bottomBannerAd != null
                    ? AdWidget(ad: _bottomBannerAd!)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernAppBar(Color accentColor) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor,
            AppTheme.primaryColor.withOpacity(0.8),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Expanded(
                    child: Text(
                      'Export / Import',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.swap_horiz,
                      color: accentColor,
                      size: 24,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    colors: [
                      accentColor,
                      accentColor.withOpacity(0.8),
                    ],
                  ),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                tabs: const [
                  Tab(
                    icon: Icon(Icons.upload),
                    text: 'Export',
                  ),
                  Tab(
                    icon: Icon(Icons.download),
                    text: 'Import',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms)
        .slideY(begin: -0.3, end: 0);
  }

  Widget _buildExportTab(Color accentColor) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Info Banner
        _buildInfoBanner(accentColor)
            .animate()
            .fadeIn(duration: 500.ms)
            .slideY(begin: -0.2, end: 0),
        const SizedBox(height: 32),
        // Format Selection Header
        _buildSectionHeader('Choose Download Format', Icons.file_download, accentColor)
            .animate()
            .fadeIn(duration: 400.ms, delay: 100.ms)
            .slideX(begin: -0.2, end: 0),
        const SizedBox(height: 20),
        // Format Cards Grid
        ..._exportFormats.asMap().entries.map((entry) {
          final index = entry.key;
          final format = entry.value;
          return _buildFormatCard(format, accentColor, index)
              .animate()
              .fadeIn(duration: 400.ms, delay: (200 + index * 100).ms)
              .slideX(begin: -0.2, end: 0);
        }).toList(),
        const SizedBox(height: 24),
        // Export Button
        _buildExportButton(accentColor)
            .animate()
            .fadeIn(duration: 500.ms, delay: 500.ms)
            .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.0, 1.0)),
        // Quick Actions (if file was exported)
        if (_lastExportedFile != null && !_isExporting) ...[
          const SizedBox(height: 24),
          _buildQuickActions(accentColor)
              .animate()
              .fadeIn(duration: 400.ms, delay: 600.ms)
              .slideY(begin: 0.2, end: 0),
        ],
        if (_isExporting) ...[
          const SizedBox(height: 32),
          _buildProgressIndicator(accentColor),
        ],
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildInfoBanner(Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accentColor.withOpacity(0.2),
            accentColor.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: accentColor.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.info_outline,
              color: accentColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Export Your Shortcuts',
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Watch a reward ad to export your shortcuts',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color accentColor) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                accentColor,
                accentColor.withOpacity(0.7),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: accentColor.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildFormatCard(Map<String, dynamic> format, Color accentColor, int index) {
    final isSelected = format['name'] == _selectedExportFormat;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: isSelected
            ? LinearGradient(
                colors: [
                  accentColor.withOpacity(0.3),
                  accentColor.withOpacity(0.15),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isSelected ? null : Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isSelected
              ? accentColor.withOpacity(0.6)
              : Colors.white.withOpacity(0.1),
          width: isSelected ? 2.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isSelected
                ? accentColor.withOpacity(0.3)
                : Colors.black.withOpacity(0.2),
            blurRadius: isSelected ? 20 : 10,
            offset: Offset(0, isSelected ? 8 : 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isExporting
              ? null
              : () {
                  setState(() {
                    _selectedExportFormat = format['name'] as String;
                  });
                },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        accentColor.withOpacity(0.3),
                        accentColor.withOpacity(0.15),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: accentColor.withOpacity(0.4),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    format['icon'] as IconData,
                    color: accentColor,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            format['name'] as String,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? accentColor : Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (isSelected)
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: accentColor,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        format['description'] as String,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withOpacity(0.7),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: isSelected ? accentColor : Colors.white.withOpacity(0.5),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExportButton(Color accentColor) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accentColor,
            accentColor.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isExporting
              ? null
              : () {
                  _exportShortcuts(_selectedExportFormat);
                },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!_isExporting) ...[
                  const Icon(Icons.download, color: Colors.white, size: 28),
                  const SizedBox(width: 12),
                ],
                Text(
                  _isExporting
                      ? 'Exporting...'
                      : 'Export as ${_selectedExportFormat}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                if (_isExporting) ...[
                  const SizedBox(width: 12),
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator(Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: accentColor.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          SpinKitSpinningLines(
            color: accentColor,
            size: 60,
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _progress,
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '${(_progress * 100).toInt()}%',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Exporting your shortcuts...',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }
  

  Widget _buildImportTab(Color accentColor) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Header Section
        _buildImportHeader(accentColor)
            .animate()
            .fadeIn(duration: 500.ms)
            .slideY(begin: -0.2, end: 0),
        const SizedBox(height: 32),
        // Supported Formats
        _buildSectionHeader('Supported Formats', Icons.format_list_bulleted, accentColor)
            .animate()
            .fadeIn(duration: 400.ms, delay: 100.ms)
            .slideX(begin: -0.2, end: 0),
        const SizedBox(height: 20),
        ..._buildFormatInfoCards(accentColor),
        const SizedBox(height: 32),
        // Import Button
        _buildImportButton(accentColor)
            .animate()
            .fadeIn(duration: 500.ms, delay: 400.ms)
            .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.0, 1.0)),
        if (_isImporting) ...[
          const SizedBox(height: 32),
          _buildImportProgressIndicator(accentColor),
        ],
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildImportHeader(Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accentColor.withOpacity(0.2),
            accentColor.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: accentColor.withOpacity(0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.upload_file,
              color: accentColor,
              size: 40,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Import Shortcuts',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Restore your shortcuts from a backup file',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  List<Widget> _buildFormatInfoCards(Color accentColor) {
    final supportedFormats = [
      {
        'name': 'JSON',
        'icon': Icons.code,
        'description': 'JSON backup files',
        'color': Colors.blue,
      },
      {
        'name': 'CSV',
        'icon': Icons.table_chart,
        'description': 'CSV spreadsheet files',
        'color': Colors.green,
      },
      {
        'name': 'IFC/ZIP',
        'icon': Icons.archive,
        'description': 'Complete backup packages',
        'color': Colors.orange,
      },
    ];

    return supportedFormats.asMap().entries.map((entry) {
      final index = entry.key;
      final format = entry.value;
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: (format['color'] as Color).withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (format['color'] as Color).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                format['icon'] as IconData,
                color: format['color'] as Color,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    format['name'] as String,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    format['description'] as String,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.check_circle,
              color: (format['color'] as Color).withOpacity(0.6),
            ),
          ],
        ),
      )
          .animate()
          .fadeIn(duration: 400.ms, delay: (200 + index * 100).ms)
          .slideX(begin: -0.2, end: 0);
    }).toList();
  }

  Widget _buildImportButton(Color accentColor) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accentColor,
            accentColor.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isImporting ? null : _importShortcuts,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!_isImporting) ...[
                  const Icon(Icons.upload_file, color: Colors.white, size: 28),
                  const SizedBox(width: 12),
                ],
                Text(
                  _isImporting ? 'Importing...' : 'Select File to Import',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                if (_isImporting) ...[
                  const SizedBox(width: 12),
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImportProgressIndicator(Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: accentColor.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          SpinKitSpinningLines(
            color: accentColor,
            size: 60,
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: _progress,
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '${(_progress * 100).toInt()}%',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Importing your shortcuts...',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accentColor.withOpacity(0.15),
            accentColor.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: accentColor.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bolt, color: accentColor, size: 24),
              const SizedBox(width: 8),
              const Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionButton(
                  'Download',
                  Icons.download,
                  accentColor,
                  () => _downloadFile(
                    _lastExportedFile!,
                    'shortcuts_export_${DateTime.now().millisecondsSinceEpoch}${_exportFormats.firstWhere((f) => f['name'] == _lastExportedFormat)['extension']}',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  'Share',
                  Icons.share,
                  accentColor,
                  () => _shareFile(_lastExportedFile!, _lastExportedFormat!),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.3),
            color.withOpacity(0.15),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.4),
          width: 1.5,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
            child: Column(
              children: [
                Icon(icon, color: color, size: 32),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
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
