import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../../../core/constants/app_colors.dart';

/// Document Translation Page
/// Design: dịch_tài_liệu_kết_quả_easytranslate_ai
class DocumentTranslationPage extends StatefulWidget {
  const DocumentTranslationPage({super.key});

  @override
  State<DocumentTranslationPage> createState() => _DocumentTranslationPageState();
}

class _DocumentTranslationPageState extends State<DocumentTranslationPage> {
  String _viewMode = 'translated'; // 'original', 'translated', 'split'

  // Sample translated document content (in real app, this would come from API)
  final String _originalContent = '''Lorem ipsum dolor sit amet, consectetur adipiscing elit.
Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua.''';

  final String _translatedContent = '''Nội dung dịch mẫu (trong ứng dụng thực, điều này sẽ đến từ API).
Đây là bản dịch của tài liệu gốc thành tiếng Việt.''';

  Future<void> _shareDocument() async {
    try {
      final content = _viewMode == 'original' ? _originalContent : _translatedContent;
      await Share.share(
        content,
        subject: 'Translated Document',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to share: $e')),
        );
      }
    }
  }

  Future<void> _downloadDocument() async {
    try {
      final content = _viewMode == 'original' ? _originalContent : _translatedContent;

      // Get the downloads directory
      final Directory? downloadsDir = await getDownloadsDirectory();
      if (downloadsDir == null) {
        throw Exception('Downloads directory not found');
      }

      // Create file
      final String fileName = 'translated_document_${DateTime.now().millisecondsSinceEpoch}.txt';
      final File file = File('${downloadsDir.path}/$fileName');

      // Write content
      await file.writeAsString(content);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Document saved to downloads: $fileName'),
            duration: const Duration(seconds: 2),
            backgroundColor: const Color(0xFF22C55E),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to download: $e'),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Document Translation',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.share, color: AppColors.textSecondary),
            onPressed: _shareDocument,
          ),
          IconButton(
            icon: const Icon(Icons.download, color: AppColors.textSecondary),
            onPressed: _downloadDocument,
          ),
        ],
      ),
      body: Column(
        children: [
          // View Mode Selector
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: AppColors.surfaceCard,
              border: Border(
                bottom: BorderSide(
                  color: AppColors.borderSlate700,
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                _buildViewModeButton('Original', 'original'),
                const SizedBox(width: 12),
                _buildViewModeButton('Translated', 'translated'),
                const SizedBox(width: 12),
                _buildViewModeButton('Split', 'split'),
              ],
            ),
          ),
          // Document Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceDark,
                  border: Border.all(
                    color: AppColors.borderSlate700,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Document translation result will be displayed here.\n\n'
                  'Lorem ipsum dolor sit amet, consectetur adipiscing elit. '
                  'Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. '
                  'Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    height: 1.6,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewModeButton(String label, String mode) {
    final isSelected = _viewMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _viewMode = mode),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            border: Border(
              bottom: BorderSide(
                color: isSelected ? AppColors.primary : AppColors.borderSlate700,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
