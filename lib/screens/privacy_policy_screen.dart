import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // Share privacy policy
            },
            tooltip: 'Share',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSection(
            'Introduction',
            'This Privacy Policy describes how we collect, use, and protect your information when you use our Keyboard Shortcuts Manager application.',
          ),
          _buildSection(
            'Information We Collect',
            'We collect the following types of information:\n\n'
            '• Shortcut Data: All shortcut keys, titles, descriptions, images, links, and tags you create are stored locally on your device.\n\n'
            '• Usage Data: We may collect anonymous usage statistics to improve the app experience.\n\n'
            '• Device Information: Basic device information may be collected for app functionality.',
          ),
          _buildSection(
            'How We Use Your Information',
            'Your information is used to:\n\n'
            '• Provide and maintain the app service\n'
            '• Improve user experience\n'
            '• Analyze app usage patterns\n'
            '• Ensure app security and prevent fraud',
          ),
          _buildSection(
            'Data Storage',
            'All your shortcut data is stored locally on your device. We do not transmit your personal shortcut information to external servers unless you explicitly choose to export or share your data.',
          ),
          _buildSection(
            'Data Security',
            'We implement appropriate security measures to protect your data:\n\n'
            '• Local encryption for sensitive data\n'
            '• Secure file storage\n'
            '• Regular security updates\n'
            '• No unauthorized access to your data',
          ),
          _buildSection(
            'Third-Party Services',
            'Our app may use third-party services for:\n\n'
            '• Analytics (anonymous usage data)\n'
            '• Advertising (if applicable)\n'
            '• Cloud backup (optional, user-initiated)\n\n'
            'These services have their own privacy policies.',
          ),
          _buildSection(
            'Your Rights',
            'You have the right to:\n\n'
            '• Access your data at any time\n'
            '• Export your data in various formats\n'
            '• Delete your data\n'
            '• Opt-out of data collection (where applicable)',
          ),
          _buildSection(
            'Children\'s Privacy',
            'Our app is not intended for children under 13. We do not knowingly collect personal information from children.',
          ),
          _buildSection(
            'Changes to This Policy',
            'We may update this Privacy Policy from time to time. We will notify you of any changes by posting the new policy on this page and updating the "Last Updated" date.',
          ),
          _buildSection(
            'Contact Us',
            'If you have any questions about this Privacy Policy, please contact us at:\n\n'
            'Email: support@shortcutmanager.app\n'
            'Website: www.shortcutmanager.app',
          ),
          const SizedBox(height: 24),
          Text(
            'Last Updated: ${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')}',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: TextStyle(
              fontSize: 14,
              height: 1.6,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }
}

