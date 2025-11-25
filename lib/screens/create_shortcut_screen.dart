import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:haptic_feedback/haptic_feedback.dart';
import 'dart:io';
import '../models/shortcut_key.dart';
import '../providers/shortcut_provider.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/theme_utils.dart';
import '../widgets/animated_app_bar.dart';
import 'package:flutter_animate/flutter_animate.dart';

class CreateShortcutScreen extends StatefulWidget {
  final ShortcutKey? existingShortcut;

  const CreateShortcutScreen({super.key, this.existingShortcut});

  @override
  State<CreateShortcutScreen> createState() => _CreateShortcutScreenState();
}

class _CreateShortcutScreenState extends State<CreateShortcutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _shortcutController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _linkController = TextEditingController();
  
  final List<File> _selectedImages = [];
  final List<String> _links = [];
  final List<String> _tags = [];
  bool _isFavorite = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingShortcut != null) {
      _loadExistingData();
    }
  }

  void _loadExistingData() {
    final shortcut = widget.existingShortcut!;
    _titleController.text = shortcut.title;
    _shortcutController.text = shortcut.shortcut;
    _descriptionController.text = shortcut.description;
    _links.addAll(shortcut.links);
    _tags.addAll(shortcut.tags);
    _isFavorite = shortcut.favorite;
    // Load images if needed
  }

  @override
  void dispose() {
    _titleController.dispose();
    _shortcutController.dispose();
    _descriptionController.dispose();
    _linkController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _selectedImages.add(File(image.path));
      });
    }
  }

  Future<void> _saveShortcut() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final provider = context.read<ShortcutProvider>();
      final title = _titleController.text.trim();
      final shortcutKey = _shortcutController.text.trim();

      // Check for duplicates (exclude current shortcut if editing)
      final excludeId = widget.existingShortcut?.id;
      
      final shortcutKeyExists = await provider.shortcutKeyExists(
        shortcutKey,
        excludeId: excludeId,
      );
      final titleExists = await provider.titleExists(
        title,
        excludeId: excludeId,
      );

      if (shortcutKeyExists) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('A shortcut with this key already exists. Please use a different shortcut key.'),
              backgroundColor: Colors.red,
              duration: Duration(milliseconds: 100),
            ),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      if (titleExists) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('A shortcut with this title already exists. Please use a different title.'),
              backgroundColor: Colors.red,
              duration: Duration(milliseconds: 100),
            ),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      final storage = StorageService();
      final images = <ShortcutKeyImage>[];

      // Save images
      for (final imageFile in _selectedImages) {
        final savedPath = await storage.saveImage(imageFile);
        images.add(ShortcutKeyImage(path: savedPath));
      }

      // Split description into chunks
      final description = _descriptionController.text;
      final chunks = _splitIntoChunks(description);

      final shortcut = ShortcutKey(
        id: widget.existingShortcut?.id,
        title: title,
        shortcut: shortcutKey,
        images: images,
        descriptionChunks: chunks,
        links: _links,
        tags: _tags,
        favorite: _isFavorite,
      );

      if (widget.existingShortcut != null) {
        await provider.updateShortcut(shortcut);
      } else {
        await provider.addShortcut(shortcut);
      }

      if (mounted) {
        await Haptics.vibrate(HapticsType.light);
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.existingShortcut != null
                ? 'Shortcut updated'
                : 'Shortcut created'),
            duration: const Duration(milliseconds: 100),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                // Implement undo
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existingShortcut != null
                  ? 'Failed to update shortcut. Please try again.'
                  : 'Failed to save shortcut. Please check your input and try again.',
            ),
            backgroundColor: Colors.red,
            duration: const Duration(milliseconds: 100),
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: () {
                _saveShortcut();
              },
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<String> _splitIntoChunks(String text, {int chunkSize = 1000}) {
    final chunks = <String>[];
    for (int i = 0; i < text.length; i += chunkSize) {
      final end = (i + chunkSize < text.length) ? i + chunkSize : text.length;
      chunks.add(text.substring(i, end));
    }
    return chunks;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AnimatedAppBar(
        title: widget.existingShortcut != null ? 'Edit Shortcut' : 'Create Shortcut',
        onMenuTap: () => Navigator.of(context).pop(),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Image Uploader
            _buildImageUploader(),
            const SizedBox(height: 16),
            
            // Title
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Please enter a title' : null,
            ),
            const SizedBox(height: 16),
            
            // Shortcut Key
            TextFormField(
              controller: _shortcutController,
              decoration: const InputDecoration(
                labelText: 'Shortcut Key',
                border: OutlineInputBorder(),
                hintText: 'e.g., Ctrl+C',
              ),
              validator: (value) =>
                  value?.isEmpty ?? true ? 'Please enter a shortcut' : null,
            ),
            const SizedBox(height: 16),
            
            // Description
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
                hintText: 'Supports large descriptions — content is chunked & indexed',
              ),
              maxLines: 10,
              maxLength: null,
            ),
            const SizedBox(height: 16),
            
            // Links
            _buildLinksSection(),
            const SizedBox(height: 16),
            
            // Tags
            _buildTagsSection(),
            const SizedBox(height: 16),
            
            // Favorite Toggle
            SwitchListTile(
              title: const Text('Favorite'),
              value: _isFavorite,
              onChanged: (value) => setState(() => _isFavorite = value),
            ),
            const SizedBox(height: 24),
            
            // Save Button
            ElevatedButton(
              onPressed: _isLoading ? null : _saveShortcut,
              style: ElevatedButton.styleFrom(
                backgroundColor: context.accentColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator()
                  : const Text(
                      'Save',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
            ),
          ],
        ),
      ),
    ).animate().scale(
          begin: const Offset(0.9, 0.9),
          end: const Offset(1.0, 1.0),
          duration: AppTheme.normalDuration,
          curve: AppTheme.entranceCurve,
        );
  }

  Widget _buildImageUploader() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(12),
      ),
      child: _selectedImages.isEmpty
          ? InkWell(
              onTap: _pickImage,
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_photo_alternate, size: 48),
                    SizedBox(height: 8),
                    Text('Tap to add image'),
                  ],
                ),
              ),
            )
          : ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _selectedImages.length,
              itemBuilder: (context, index) {
                return Stack(
                  children: [
                    Container(
                      width: 200,
                      margin: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: DecorationImage(
                          image: FileImage(_selectedImages[index]),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () {
                          setState(() {
                            _selectedImages.removeAt(index);
                          });
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildLinksSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _linkController,
                decoration: const InputDecoration(
                  labelText: 'Add Link',
                  border: OutlineInputBorder(),
                ),
                onFieldSubmitted: (value) {
                  if (value.isNotEmpty) {
                    setState(() {
                      _links.add(value);
                      _linkController.clear();
                    });
                  }
                },
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                if (_linkController.text.isNotEmpty) {
                  setState(() {
                    _links.add(_linkController.text);
                    _linkController.clear();
                  });
                }
              },
            ),
          ],
        ),
        if (_links.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _links.asMap().entries.map((entry) {
              return Chip(
                label: Text(entry.value),
                onDeleted: () {
                  setState(() {
                    _links.removeAt(entry.key);
                  });
                },
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildTagsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          decoration: const InputDecoration(
            labelText: 'Add Tag',
            border: OutlineInputBorder(),
          ),
          onFieldSubmitted: (value) {
            if (value.isNotEmpty && !_tags.contains(value)) {
              setState(() {
                _tags.add(value);
              });
            }
          },
        ),
        if (_tags.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _tags.map((tag) {
              return Chip(
                label: Text(tag),
                onDeleted: () {
                  setState(() {
                    _tags.remove(tag);
                  });
                },
              );
            }).toList(),
          ),
        ],
      ],
    );
  }
}

