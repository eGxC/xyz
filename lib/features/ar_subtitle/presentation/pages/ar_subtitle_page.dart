import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class ARSubtitlePage extends StatelessWidget {
  const ARSubtitlePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('AR Subtitle'),
        backgroundColor: AppColors.background,
      ),
      body: const Center(
        child: Text(
          'AR Subtitle Page',
          style: TextStyle(color: AppColors.textPrimary),
        ),
      ),
    );
  }
}
