import 'package:flutter/foundation.dart';
import '../models/shortcut_key.dart';
import '../services/database_service.dart';
import '../services/storage_service.dart';

class ShortcutProvider with ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  final StorageService _storage = StorageService();

  List<ShortcutKey> _shortcuts = [];
  List<ShortcutKey> _filteredShortcuts = [];
  bool _isLoading = false;
  String _searchQuery = '';

  List<ShortcutKey> get shortcuts => _filteredShortcuts;
  List<ShortcutKey> get allShortcuts => _shortcuts; // Get all shortcuts (not filtered)
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;

  Future<void> loadShortcuts({bool favoritesOnly = false}) async {
    _isLoading = true;
    notifyListeners();

    try {
      _shortcuts = await _db.getAllShortcuts(favoritesOnly: favoritesOnly);
      _applyFilter();
    } catch (e) {
      debugPrint('Error loading shortcuts: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchShortcuts(String query) async {
    _searchQuery = query;
    if (query.isEmpty) {
      _filteredShortcuts = _shortcuts;
      notifyListeners();
      return;
    }
    
    // Optimize: Don't set loading for fast searches, only notify when done
    try {
      _filteredShortcuts = await _db.searchShortcuts(query);
    } catch (e) {
      debugPrint('Error searching shortcuts: $e');
      _filteredShortcuts = [];
    }
    notifyListeners();
  }

  void _applyFilter() {
    if (_searchQuery.isEmpty) {
      _filteredShortcuts = _shortcuts;
    } else {
      searchShortcuts(_searchQuery);
    }
  }

  Future<String> addShortcut(ShortcutKey shortcut) async {
    try {
      final id = await _db.insertShortcut(shortcut);
      await _storage.saveDescriptionChunks(shortcut.id, shortcut.descriptionChunks);
      await loadShortcuts();
      return id;
    } catch (e) {
      debugPrint('Error adding shortcut: $e');
      rethrow;
    }
  }

  Future<void> updateShortcut(ShortcutKey shortcut) async {
    try {
      await _db.updateShortcut(shortcut);
      await _storage.saveDescriptionChunks(shortcut.id, shortcut.descriptionChunks);
      await loadShortcuts();
    } catch (e) {
      debugPrint('Error updating shortcut: $e');
      rethrow;
    }
  }

  Future<void> deleteShortcut(String id) async {
    try {
      final shortcut = await _db.getShortcut(id);
      if (shortcut != null) {
        for (final image in shortcut.images) {
          await _storage.deleteImage(image.path);
          if (image.thumbPath != null) {
            await _storage.deleteImage(image.thumbPath!);
          }
        }
        await _storage.deleteShortcutFiles(id);
      }
      await _db.deleteShortcut(id);
      await loadShortcuts();
    } catch (e) {
      debugPrint('Error deleting shortcut: $e');
      rethrow;
    }
  }

  Future<void> toggleFavorite(String id) async {
    try {
      final shortcut = await _db.getShortcut(id);
      if (shortcut != null) {
        await updateShortcut(shortcut.copyWith(favorite: !shortcut.favorite));
      }
    } catch (e) {
      debugPrint('Error toggling favorite: $e');
      rethrow;
    }
  }

  Future<ShortcutKey?> getShortcut(String id) async {
    try {
      return await _db.getShortcut(id);
    } catch (e) {
      debugPrint('Error getting shortcut: $e');
      return null;
    }
  }

  Future<bool> shortcutKeyExists(String shortcutKey, {String? excludeId}) async {
    try {
      return await _db.shortcutKeyExists(shortcutKey, excludeId: excludeId);
    } catch (e) {
      debugPrint('Error checking shortcut key existence: $e');
      return false;
    }
  }

  Future<bool> titleExists(String title, {String? excludeId}) async {
    try {
      return await _db.titleExists(title, excludeId: excludeId);
    } catch (e) {
      debugPrint('Error checking title existence: $e');
      return false;
    }
  }
}

