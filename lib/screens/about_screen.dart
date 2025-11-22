import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../utils/theme_utils.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final accentColor = context.accentColor;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // App Icon and Name
          Center(
            child: Column(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: accentColor,
                      width: 3,
                    ),
                  ),
                  child: Icon(
                    Icons.keyboard,
                    size: 50,
                    color: accentColor,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Keyboard Shortcuts Manager',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Version 1.0.0',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          
          // Description
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Description',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'A powerful and intuitive app to manage and organize your keyboard shortcuts with rich descriptions, images, and links. Create, search, and access your shortcuts effortlessly.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Features
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Features',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildFeatureItem(Icons.add_circle, 'Create & Manage Shortcuts'),
                  _buildFeatureItem(Icons.image, 'Image Support'),
                  _buildFeatureItem(Icons.description, 'Rich Text Descriptions'),
                  _buildFeatureItem(Icons.link, 'Link Management'),
                  _buildFeatureItem(Icons.favorite, 'Favorites System'),
                  _buildFeatureItem(Icons.search, 'Advanced Search'),
                  _buildFeatureItem(Icons.import_export, 'Export/Import'),
                  _buildFeatureItem(Icons.palette, 'Customizable Colors'),
                  _buildFeatureItem(Icons.dark_mode, 'Dark Mode'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Developer Info
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Developer',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const ListTile(
                    leading: Icon(Icons.code),
                    title: Text('Built with Flutter'),
                    subtitle: Text('Cross-platform mobile development'),
                  ),
                  const ListTile(
                    leading: Icon(Icons.update),
                    title: Text('Last Updated'),
                    subtitle: Text('2025'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // App Info
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'App Information',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildInfoRow('Package Name', 'com.shortcutmanager.app'),
                  _buildInfoRow('Version', '1.0.0'),
                  _buildInfoRow('Build Number', '1'),
                  _buildInfoRow('Platform', 'Android / iOS'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          
          // Copyright
          Center(
            child: Text(
              '© 2025 Keyboard Shortcuts Manager\nAll rights reserved',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.primaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

