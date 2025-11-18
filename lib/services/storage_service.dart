import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:image/image.dart' as img;
import '../models/shortcut_key.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  Directory? _appDir;
  Directory? _imagesDir;
  Directory? _chunksDir;

  Future<Directory> get appDir async {
    if (_appDir != null) return _appDir!;
    final dir = await getApplicationDocumentsDirectory();
    _appDir = Directory(path.join(dir.path, 'shortcuts_app'));
    await _appDir!.create(recursive: true);
    return _appDir!;
  }

  Future<Directory> get imagesDir async {
    if (_imagesDir != null) return _imagesDir!;
    final dir = await appDir;
    _imagesDir = Directory(path.join(dir.path, 'images'));
    await _imagesDir!.create(recursive: true);
    return _imagesDir!;
  }

  Future<Directory> get chunksDir async {
    if (_chunksDir != null) return _chunksDir!;
    final dir = await appDir;
    _chunksDir = Directory(path.join(dir.path, 'chunks'));
    await _chunksDir!.create(recursive: true);
    return _chunksDir!;
  }

  Future<String> saveImage(File imageFile, {bool createThumbnail = true}) async {
    final imagesDir = await this.imagesDir;
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${path.basename(imageFile.path)}';
    final destFile = File(path.join(imagesDir.path, fileName));
    await imageFile.copy(destFile.path);

    String? thumbPath;
    if (createThumbnail) {
      thumbPath = await _createThumbnail(destFile);
    }

    return destFile.path;
  }

  Future<String?> _createThumbnail(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) return null;

      final thumbnail = img.copyResize(image, width: 200, height: 200);
      final thumbBytes = img.encodeJpg(thumbnail, quality: 85);

      final thumbFileName = 'thumb_${path.basename(imageFile.path)}';
      final thumbFile = File(path.join((await imagesDir).path, thumbFileName));
      await thumbFile.writeAsBytes(thumbBytes);

      return thumbFile.path;
    } catch (e) {
      return null;
    }
  }

  Future<void> saveDescriptionChunks(String shortcutId, List<String> chunks) async {
    final chunksDir = await this.chunksDir;
    final chunkFile = File(path.join(chunksDir.path, '$shortcutId.txt'));
    await chunkFile.writeAsString(chunks.join('\n---CHUNK---\n'));
  }

  Future<List<String>> loadDescriptionChunks(String shortcutId) async {
    try {
      final chunksDir = await this.chunksDir;
      final chunkFile = File(path.join(chunksDir.path, '$shortcutId.txt'));
      if (!await chunkFile.exists()) return [];
      final content = await chunkFile.readAsString();
      return content.split('\n---CHUNK---\n');
    } catch (e) {
      return [];
    }
  }

  Future<void> deleteImage(String imagePath) async {
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      // Ignore errors
    }
  }

  Future<void> deleteShortcutFiles(String shortcutId) async {
    try {
      final chunksDir = await this.chunksDir;
      final chunkFile = File(path.join(chunksDir.path, '$shortcutId.txt'));
      if (await chunkFile.exists()) {
        await chunkFile.delete();
      }
    } catch (e) {
      // Ignore errors
    }
  }

  Future<Uint8List?> loadImageBytes(String imagePath) async {
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        return await file.readAsBytes();
      }
    } catch (e) {
      // Ignore errors
    }
    return null;
  }
}

