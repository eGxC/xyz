import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';

class PremiumPage extends StatelessWidget {
  const PremiumPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Premium'),
        backgroundColor: AppColors.background,
      ),
      body: const Center(
        child: Text(
          'Premium Page',
          style: TextStyle(color: AppColors.textPrimary),
        ),
      ),
    );
  }
}
