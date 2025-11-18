import 'package:uuid/uuid.dart';

class ShortcutKeyImage {
  final String id;
  final String path;
  final String? thumbPath;
  final DateTime createdAt;

  ShortcutKeyImage({
    String? id,
    required this.path,
    this.thumbPath,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'path': path,
        'thumbPath': thumbPath,
        'createdAt': createdAt.toIso8601String(),
      };

  factory ShortcutKeyImage.fromJson(Map<String, dynamic> json) =>
      ShortcutKeyImage(
        id: json['id'],
        path: json['path'],
        thumbPath: json['thumbPath'],
        createdAt: DateTime.parse(json['createdAt']),
      );
}

class ShortcutKey {
  final String id;
  final String title;
  final String shortcut;
  final List<ShortcutKeyImage> images;
  final List<String> descriptionChunks;
  final List<String> links;
  final List<String> tags;
  final bool favorite;
  final DateTime createdAt;
  final DateTime updatedAt;

  ShortcutKey({
    String? id,
    required this.title,
    required this.shortcut,
    List<ShortcutKeyImage>? images,
    List<String>? descriptionChunks,
    List<String>? links,
    List<String>? tags,
    this.favorite = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        images = images ?? [],
        descriptionChunks = descriptionChunks ?? [],
        links = links ?? [],
        tags = tags ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  String get description => descriptionChunks.join('\n');

  ShortcutKey copyWith({
    String? id,
    String? title,
    String? shortcut,
    List<ShortcutKeyImage>? images,
    List<String>? descriptionChunks,
    List<String>? links,
    List<String>? tags,
    bool? favorite,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ShortcutKey(
      id: id ?? this.id,
      title: title ?? this.title,
      shortcut: shortcut ?? this.shortcut,
      images: images ?? this.images,
      descriptionChunks: descriptionChunks ?? this.descriptionChunks,
      links: links ?? this.links,
      tags: tags ?? this.tags,
      favorite: favorite ?? this.favorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'shortcut': shortcut,
        'images': images.map((img) => img.toJson()).toList(),
        'descriptionChunks': descriptionChunks,
        'links': links,
        'tags': tags,
        'favorite': favorite ? 1 : 0,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ShortcutKey.fromJson(Map<String, dynamic> json) => ShortcutKey(
        id: json['id'],
        title: json['title'],
        shortcut: json['shortcut'],
        images: (json['images'] as List<dynamic>?)
                ?.map((img) => ShortcutKeyImage.fromJson(img))
                .toList() ??
            [],
        descriptionChunks:
            List<String>.from(json['descriptionChunks'] ?? []),
        links: List<String>.from(json['links'] ?? []),
        tags: List<String>.from(json['tags'] ?? []),
        favorite: (json['favorite'] ?? 0) == 1,
        createdAt: DateTime.parse(json['createdAt']),
        updatedAt: DateTime.parse(json['updatedAt']),
      );
}

