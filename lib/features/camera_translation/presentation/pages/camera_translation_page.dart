import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class CameraTranslationPage extends StatelessWidget {
  const CameraTranslationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Camera Translation'),
        backgroundColor: AppColors.background,
      ),
      body: const Center(
        child: Text(
          'Camera Translation Page',
          style: TextStyle(color: AppColors.textPrimary),
        ),
      ),
    );
  }
}
