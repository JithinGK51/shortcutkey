import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:archive/archive.dart';
import '../models/shortcut_key.dart';
import 'storage_service.dart';

class ExportService {
  static final ExportService _instance = ExportService._internal();
  factory ExportService() => _instance;
  ExportService._internal();


  /// Export shortcuts to CSV format
  Future<File> exportToCSV(List<ShortcutKey> shortcuts) async {
    final buffer = StringBuffer();
    
    // CSV Header
    buffer.writeln('ID,Title,Shortcut,Description,Images,Links,Tags,Favorite,Created At,Updated At');
    
    // CSV Rows
    for (final shortcut in shortcuts) {
      final description = shortcut.description.replaceAll('"', '""').replaceAll('\n', ' ');
      final images = shortcut.images.map((img) => path.basename(img.path)).join('; ');
      final links = shortcut.links.join('; ');
      final tags = shortcut.tags.join('; ');
      
      buffer.writeln([
        '"${shortcut.id}"',
        '"${shortcut.title.replaceAll('"', '""')}"',
        '"${shortcut.shortcut.replaceAll('"', '""')}"',
        '"$description"',
        '"${images.replaceAll('"', '""')}"',
        '"${links.replaceAll('"', '""')}"',
        '"${tags.replaceAll('"', '""')}"',
        shortcut.favorite ? '1' : '0',
        '"${shortcut.createdAt.toIso8601String()}"',
        '"${shortcut.updatedAt.toIso8601String()}"',
      ].join(','));
    }
    
    // Save to temporary file
    final tempDir = await getTemporaryDirectory();
    final file = File(path.join(tempDir.path, 'shortcuts_export_${DateTime.now().millisecondsSinceEpoch}.csv'));
    await file.writeAsString(buffer.toString(), encoding: utf8);
    
    return file;
  }

  /// Export shortcuts to IFC format (ZIP with CSV, images, links, and metadata)
  Future<File> exportToIFC(List<ShortcutKey> shortcuts) async {
    final archive = Archive();
    
    // Create metadata JSON
    final metadata = shortcuts.map((s) => s.toJson()).toList();
    final metadataJson = jsonEncode(metadata);
    final metadataBytes = utf8.encode(metadataJson);
    archive.addFile(ArchiveFile('metadata.json', metadataBytes.length, metadataBytes));
    
    // Create CSV file with all shortcut data
    final csvBuffer = StringBuffer();
    
    // CSV Header with all fields including links
    csvBuffer.writeln('ID,Title,Shortcut,Description,Images,Image Paths,Links,Tags,Favorite,Created At,Updated At');
    
    // CSV Rows
    for (final shortcut in shortcuts) {
      final description = shortcut.description.replaceAll('"', '""').replaceAll('\n', ' ').replaceAll('\r', ' ');
      final images = shortcut.images.map((img) => path.basename(img.path)).join('; ');
      final imagePaths = shortcut.images.map((img) => img.path).join('; ');
      final links = shortcut.links.join('; ');
      final tags = shortcut.tags.join('; ');
      
      csvBuffer.writeln([
        '"${shortcut.id}"',
        '"${shortcut.title.replaceAll('"', '""')}"',
        '"${shortcut.shortcut.replaceAll('"', '""')}"',
        '"$description"',
        '"${images.replaceAll('"', '""')}"',
        '"${imagePaths.replaceAll('"', '""')}"',
        '"${links.replaceAll('"', '""')}"',
        '"${tags.replaceAll('"', '""')}"',
        shortcut.favorite ? '1' : '0',
        '"${shortcut.createdAt.toIso8601String()}"',
        '"${shortcut.updatedAt.toIso8601String()}"',
      ].join(','));
    }
    
    // Add CSV to archive
    final csvBytes = utf8.encode(csvBuffer.toString());
    archive.addFile(ArchiveFile('shortcuts.csv', csvBytes.length, csvBytes));
    
    // Add images to archive
    final Set<String> addedImages = {};
    for (final shortcut in shortcuts) {
      for (final image in shortcut.images) {
        // Add main image
        if (!addedImages.contains(image.path)) {
          final imageFile = File(image.path);
          if (await imageFile.exists()) {
            final imageBytes = await imageFile.readAsBytes();
            final imageName = path.basename(image.path);
            archive.addFile(ArchiveFile('images/$imageName', imageBytes.length, imageBytes));
            addedImages.add(image.path);
          }
        }
        
        // Add thumbnail if exists
        if (image.thumbPath != null && !addedImages.contains(image.thumbPath!)) {
          final thumbFile = File(image.thumbPath!);
          if (await thumbFile.exists()) {
            final thumbBytes = await thumbFile.readAsBytes();
            final thumbName = path.basename(image.thumbPath!);
            archive.addFile(ArchiveFile('images/thumbs/$thumbName', thumbBytes.length, thumbBytes));
            addedImages.add(image.thumbPath!);
          }
        }
      }
    }
    
    // Create links file (text file with all links)
    final linksBuffer = StringBuffer();
    linksBuffer.writeln('Shortcut Links Export');
    linksBuffer.writeln('====================');
    linksBuffer.writeln('');
    for (final shortcut in shortcuts) {
      if (shortcut.links.isNotEmpty) {
        linksBuffer.writeln('${shortcut.title} (${shortcut.shortcut}):');
        for (final link in shortcut.links) {
          linksBuffer.writeln('  - $link');
        }
        linksBuffer.writeln('');
      }
    }
    final linksBytes = utf8.encode(linksBuffer.toString());
    archive.addFile(ArchiveFile('links.txt', linksBytes.length, linksBytes));
    
    // Create description chunks directory
    for (final shortcut in shortcuts) {
      if (shortcut.descriptionChunks.isNotEmpty) {
        final chunksContent = shortcut.descriptionChunks.join('\n---CHUNK---\n');
        final chunksBytes = utf8.encode(chunksContent);
        archive.addFile(ArchiveFile('chunks/${shortcut.id}.txt', chunksBytes.length, chunksBytes));
      }
    }
    
    // Create index.json file with summary information
    final indexData = {
      'version': '1.0',
      'exportDate': DateTime.now().toIso8601String(),
      'totalShortcuts': shortcuts.length,
      'totalImages': addedImages.length,
      'totalLinks': shortcuts.fold<int>(0, (sum, s) => sum + s.links.length),
      'format': 'IFC',
      'files': {
        'metadata.json': 'Complete shortcut data in JSON format',
        'shortcuts.csv': 'Complete shortcut data in CSV format (spreadsheet compatible)',
        'links.txt': 'All links organized by shortcut',
        'images/': 'All shortcut images',
        'chunks/': 'Description chunks for large descriptions',
      },
    };
    final indexBytes = utf8.encode(jsonEncode(indexData));
    archive.addFile(ArchiveFile('index.json', indexBytes.length, indexBytes));
    
    // Create manifest file (for backward compatibility)
    final manifest = {
      'version': '1.0',
      'exportDate': DateTime.now().toIso8601String(),
      'totalShortcuts': shortcuts.length,
      'format': 'IFC',
    };
    final manifestBytes = utf8.encode(jsonEncode(manifest));
    archive.addFile(ArchiveFile('manifest.json', manifestBytes.length, manifestBytes));
    
    // Compress archive
    final zipEncoder = ZipEncoder();
    final zipBytes = zipEncoder.encode(archive);
    
    if (zipBytes == null) {
      throw Exception('Failed to create IFC archive');
    }
    
    // Save to temporary file as .zip
    final tempDir = await getTemporaryDirectory();
    final file = File(path.join(tempDir.path, 'shortcuts_export_${DateTime.now().millisecondsSinceEpoch}.zip'));
    await file.writeAsBytes(zipBytes);
    
    return file;
  }

  /// Import shortcuts from IFC format
  Future<List<ShortcutKey>> importFromIFC(File ifcFile) async {
    final bytes = await ifcFile.readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);
    
    // Read manifest or index.json (for newer exports)
    final manifestFile = archive.findFile('manifest.json') ?? archive.findFile('index.json');
    if (manifestFile == null) {
      throw Exception('Invalid IFC file: manifest.json or index.json not found');
    }
    
    // Read metadata (required)
    final metadataFile = archive.findFile('metadata.json');
    if (metadataFile == null) {
      throw Exception('Invalid IFC file: metadata.json not found');
    }
    
    final metadataJson = utf8.decode(metadataFile.content as List<int>);
    final metadata = jsonDecode(metadataJson) as List;
    
    final shortcuts = <ShortcutKey>[];
    final storageService = StorageService();
    final imagesDir = await storageService.imagesDir;
    
    // Extract images and create shortcuts
    for (final item in metadata) {
      final shortcut = ShortcutKey.fromJson(item);
      final updatedImages = <ShortcutKeyImage>[];
      
      // Extract images from archive
      for (final imageData in shortcut.images) {
        final imageName = path.basename(imageData.path);
        final archiveImageFile = archive.findFile('images/$imageName');
        
        if (archiveImageFile != null) {
          // Save image to storage
          final imageBytes = archiveImageFile.content as List<int>;
          final savedImageFile = File(path.join(imagesDir.path, imageName));
          await savedImageFile.writeAsBytes(imageBytes);
          
          // Extract and save thumbnail if exists
          String? thumbPath;
          if (imageData.thumbPath != null) {
            final thumbName = path.basename(imageData.thumbPath!);
            final archiveThumbFile = archive.findFile('images/thumbs/$thumbName');
            if (archiveThumbFile != null) {
              final thumbBytes = archiveThumbFile.content as List<int>;
              final savedThumbFile = File(path.join(imagesDir.path, thumbName));
              await savedThumbFile.writeAsBytes(thumbBytes);
              thumbPath = savedThumbFile.path;
            }
          }
          
          updatedImages.add(ShortcutKeyImage(
            id: imageData.id,
            path: savedImageFile.path,
            thumbPath: thumbPath,
            createdAt: imageData.createdAt,
          ));
        }
      }
      
      // Extract description chunks if exists
      final chunksFile = archive.findFile('chunks/${shortcut.id}.txt');
      List<String> descriptionChunks = shortcut.descriptionChunks;
      if (chunksFile != null) {
        final chunksContent = utf8.decode(chunksFile.content as List<int>);
        descriptionChunks = chunksContent.split('\n---CHUNK---\n');
      }
      
      shortcuts.add(shortcut.copyWith(
        images: updatedImages,
        descriptionChunks: descriptionChunks,
      ));
    }
    
    return shortcuts;
  }
}

