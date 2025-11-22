import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/shortcut_key.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'shortcuts.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE shortcuts (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        shortcut TEXT NOT NULL,
        description_chunks TEXT,
        links TEXT,
        tags TEXT,
        favorite INTEGER DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE images (
        id TEXT PRIMARY KEY,
        shortcut_id TEXT NOT NULL,
        path TEXT NOT NULL,
        thumb_path TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (shortcut_id) REFERENCES shortcuts (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE search_index (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        shortcut_id TEXT NOT NULL,
        word TEXT NOT NULL,
        FOREIGN KEY (shortcut_id) REFERENCES shortcuts (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('CREATE INDEX idx_shortcut ON shortcuts(shortcut)');
    await db.execute('CREATE INDEX idx_favorite ON shortcuts(favorite)');
    await db.execute('CREATE INDEX idx_search_word ON search_index(word)');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle migrations here
  }

  Future<String> insertShortcut(ShortcutKey shortcut) async {
    final db = await database;
    final batch = db.batch();

    batch.insert('shortcuts', {
      'id': shortcut.id,
      'title': shortcut.title,
      'shortcut': shortcut.shortcut,
      'description_chunks': shortcut.descriptionChunks.join('|||'),
      'links': shortcut.links.join('|||'),
      'tags': shortcut.tags.join('|||'),
      'favorite': shortcut.favorite ? 1 : 0,
      'created_at': shortcut.createdAt.toIso8601String(),
      'updated_at': shortcut.updatedAt.toIso8601String(),
    });

    for (final image in shortcut.images) {
      batch.insert('images', {
        'id': image.id,
        'shortcut_id': shortcut.id,
        'path': image.path,
        'thumb_path': image.thumbPath,
        'created_at': image.createdAt.toIso8601String(),
      });
    }

    // Index words for search
    final words = _extractWords(shortcut.title, shortcut.shortcut, shortcut.description);
    for (final word in words) {
      batch.insert('search_index', {
        'shortcut_id': shortcut.id,
        'word': word.toLowerCase(),
      });
    }

    await batch.commit(noResult: true);
    return shortcut.id;
  }

  Future<void> updateShortcut(ShortcutKey shortcut) async {
    final db = await database;
    final batch = db.batch();

    batch.update('shortcuts', {
      'title': shortcut.title,
      'shortcut': shortcut.shortcut,
      'description_chunks': shortcut.descriptionChunks.join('|||'),
      'links': shortcut.links.join('|||'),
      'tags': shortcut.tags.join('|||'),
      'favorite': shortcut.favorite ? 1 : 0,
      'updated_at': shortcut.updatedAt.toIso8601String(),
    }, where: 'id = ?', whereArgs: [shortcut.id]);

    // Delete old images and search index
    batch.delete('images', where: 'shortcut_id = ?', whereArgs: [shortcut.id]);
    batch.delete('search_index', where: 'shortcut_id = ?', whereArgs: [shortcut.id]);

    // Insert new images
    for (final image in shortcut.images) {
      batch.insert('images', {
        'id': image.id,
        'shortcut_id': shortcut.id,
        'path': image.path,
        'thumb_path': image.thumbPath,
        'created_at': image.createdAt.toIso8601String(),
      });
    }

    // Re-index words
    final words = _extractWords(shortcut.title, shortcut.shortcut, shortcut.description);
    for (final word in words) {
      batch.insert('search_index', {
        'shortcut_id': shortcut.id,
        'word': word.toLowerCase(),
      });
    }

    await batch.commit(noResult: true);
  }

  Future<void> deleteShortcut(String id) async {
    final db = await database;
    await db.delete('shortcuts', where: 'id = ?', whereArgs: [id]);
  }

  Future<ShortcutKey?> getShortcut(String id) async {
    final db = await database;
    final maps = await db.query(
      'shortcuts',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (maps.isEmpty) return null;

    final shortcutMap = maps.first;
    final images = await db.query(
      'images',
      where: 'shortcut_id = ?',
      whereArgs: [id],
    );

    return _mapToShortcut(shortcutMap, images);
  }

  Future<List<ShortcutKey>> getAllShortcuts({bool favoritesOnly = false}) async {
    final db = await database;
    final maps = await db.query(
      'shortcuts',
      where: favoritesOnly ? 'favorite = 1' : null,
      orderBy: 'updated_at DESC',
    );

    final shortcuts = <ShortcutKey>[];
    for (final map in maps) {
      final images = await db.query(
        'images',
        where: 'shortcut_id = ?',
        whereArgs: [map['id']],
      );
      shortcuts.add(_mapToShortcut(map, images)!);
    }

    return shortcuts;
  }

  Future<List<ShortcutKey>> searchShortcuts(String query) async {
    final db = await database;
    final searchTerm = query.trim().toLowerCase();

    // First, try exact shortcut match
    final exactMatches = await db.query(
      'shortcuts',
      where: 'LOWER(shortcut) = ?',
      whereArgs: [searchTerm],
      orderBy: 'updated_at DESC',
    );

    if (exactMatches.isNotEmpty) {
      // If exact match found, return only exact matches
      final shortcuts = <ShortcutKey>[];
      for (final map in exactMatches) {
        final images = await db.query(
          'images',
          where: 'shortcut_id = ?',
          whereArgs: [map['id']],
        );
        shortcuts.add(_mapToShortcut(map, images)!);
      }
      return shortcuts;
    }

    // Otherwise, do fuzzy search
    final maps = await db.rawQuery('''
      SELECT DISTINCT s.* FROM shortcuts s
      LEFT JOIN search_index si ON s.id = si.shortcut_id
      WHERE s.title LIKE ? 
         OR s.shortcut LIKE ?
         OR si.word LIKE ?
      ORDER BY s.updated_at DESC
    ''', ['%$searchTerm%', '%$searchTerm%', '%$searchTerm%']);

    final shortcuts = <ShortcutKey>[];
    for (final map in maps) {
      final images = await db.query(
        'images',
        where: 'shortcut_id = ?',
        whereArgs: [map['id']],
      );
      shortcuts.add(_mapToShortcut(map, images)!);
    }

    return shortcuts;
  }

  Future<bool> shortcutKeyExists(String shortcutKey, {String? excludeId}) async {
    final db = await database;
    final maps = await db.query(
      'shortcuts',
      where: excludeId != null
          ? 'LOWER(shortcut) = ? AND id != ?'
          : 'LOWER(shortcut) = ?',
      whereArgs: excludeId != null
          ? [shortcutKey.toLowerCase(), excludeId]
          : [shortcutKey.toLowerCase()],
      limit: 1,
    );
    return maps.isNotEmpty;
  }

  Future<bool> titleExists(String title, {String? excludeId}) async {
    final db = await database;
    final maps = await db.query(
      'shortcuts',
      where: excludeId != null
          ? 'LOWER(title) = ? AND id != ?'
          : 'LOWER(title) = ?',
      whereArgs: excludeId != null
          ? [title.toLowerCase(), excludeId]
          : [title.toLowerCase()],
      limit: 1,
    );
    return maps.isNotEmpty;
  }

  ShortcutKey? _mapToShortcut(Map<String, dynamic> map, List<Map<String, dynamic>> imageMaps) {
    try {
      return ShortcutKey(
        id: map['id'] as String,
        title: map['title'] as String,
        shortcut: map['shortcut'] as String,
        images: imageMaps.map((img) => ShortcutKeyImage(
              id: img['id'] as String,
              path: img['path'] as String,
              thumbPath: img['thumb_path'] as String?,
              createdAt: DateTime.parse(img['created_at'] as String),
            )).toList(),
        descriptionChunks: (map['description_chunks'] as String?)
                ?.split('|||')
                .where((chunk) => chunk.isNotEmpty)
                .toList() ??
            [],
        links: (map['links'] as String?)
                ?.split('|||')
                .where((link) => link.isNotEmpty)
                .toList() ??
            [],
        tags: (map['tags'] as String?)
                ?.split('|||')
                .where((tag) => tag.isNotEmpty)
                .toList() ??
            [],
        favorite: (map['favorite'] as int) == 1,
        createdAt: DateTime.parse(map['created_at'] as String),
        updatedAt: DateTime.parse(map['updated_at'] as String),
      );
    } catch (e) {
      return null;
    }
  }

  Set<String> _extractWords(String title, String shortcut, String description) {
    final words = <String>{};
    final text = '$title $shortcut $description'.toLowerCase();
    final regex = RegExp(r'\b\w+\b');
    for (final match in regex.allMatches(text)) {
      words.add(match.group(0)!);
    }
    return words;
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

