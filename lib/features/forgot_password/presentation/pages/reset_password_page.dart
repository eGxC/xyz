import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/services/deep_link_service.dart';
import '../bloc/forgot_password_bloc.dart';
import '../bloc/forgot_password_event.dart';
import '../bloc/forgot_password_state.dart';

class ResetPasswordPage extends StatefulWidget {
  final String? userId;
  final String? secret;

  const ResetPasswordPage({
    super.key,
    this.userId,
    this.secret,
  });

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;
  late DeepLinkService _deepLinkService;
  String? _userId;
  String? _secret;
  bool _showPassword = false;
  bool _showConfirmPassword = false;

  @override
  void initState() {
    super.initState();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
    _deepLinkService = DeepLinkService();

    // Use provided userId/secret or listen for deep link
    _userId = widget.userId;
    _secret = widget.secret;

    if (_userId == null || _secret == null) {
      _listenToDeepLinks();
    }
  }

  void _listenToDeepLinks() {
    _deepLinkService.resetLinkStream.listen(
      (resetLink) {
        setState(() {
          _userId = resetLink.userId;
          _secret = resetLink.secret;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ ลิงก์รีเซ็ต ตรวจสอบแล้ว')),
        );
      },
      onError: (error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ ข้อผิดพลาด: $error')),
        );
      },
    );
  }

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _handleResetPassword() {
    // Validate inputs
    if (_userId == null || _secret == null) {
      _showError('ลิงก์รีเซ็ตไม่ถูกต้อง โปรดคลิกลิงก์ในอีเมลอีกครั้ง');
      return;
    }

    if (_passwordController.text.isEmpty) {
      _showError('กรุณาป้อนรหัสผ่านใหม่');
      return;
    }

    if (_passwordController.text.length < 8) {
      _showError('รหัสผ่านต้องมีความยาวอย่างน้อย 8 อักขระ');
      return;
    }

    if (_confirmPasswordController.text.isEmpty) {
      _showError('กรุณายืนยันรหัสผ่าน');
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showError('รหัสผ่านไม่ตรงกัน');
      return;
    }

    // Trigger reset password with recovery
    context.read<ForgotPasswordBloc>().add(
      ResetPasswordWithRecoveryRequested(
        userId: _userId!,
        secret: _secret!,
        newPassword: _passwordController.text,
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('รีเซ็ตรหัสผ่าน'),
        backgroundColor: AppColors.background,
      ),
      body: BlocListener<ForgotPasswordBloc, ForgotPasswordState>(
        listener: (context, state) {
          if (state is ForgotPasswordSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('✅ รหัสผ่านรีเซ็ตสำเร็จ'),
                backgroundColor: Colors.green,
              ),
            );
            // Navigate back to login after delay
            Future.delayed(const Duration(seconds: 2), () {
              Navigator.of(context).pop();
            });
          } else if (state is ForgotPasswordError) {
            _showError(state.message);
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text(
                'รีเซ็ตรหัสผ่านของคุณ',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'กรุณาป้อนรหัสผ่านใหม่ที่แข็งแกร่ง',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),

              // Status indicator
              if (_userId != null && _secret != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle, color: Colors.green),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'ลิงก์รีเซ็ตตรวจสอบแล้ว',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: Colors.green),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.withOpacity(0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info, color: Colors.orange),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'กำลังรอลิงก์จากอีเมล...',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: Colors.orange),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 32),

              // New Password Field
              Text(
                'รหัสผ่านใหม่',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _passwordController,
                obscureText: !_showPassword,
                decoration: InputDecoration(
                  hintText: 'ป้อนรหัสผ่านใหม่',
                  suffixIcon: IconButton(
                    icon: Icon(
                      _showPassword ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() => _showPassword = !_showPassword);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'รหัสผ่านต้องมีความยาวอย่างน้อย 8 อักขระ',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 24),

              // Confirm Password Field
              Text(
                'ยืนยันรหัสผ่าน',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _confirmPasswordController,
                obscureText: !_showConfirmPassword,
                decoration: InputDecoration(
                  hintText: 'ยืนยันรหัสผ่านใหม่',
                  suffixIcon: IconButton(
                    icon: Icon(
                      _showConfirmPassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(
                          () => _showConfirmPassword = !_showConfirmPassword);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Reset Button
              BlocBuilder<ForgotPasswordBloc, ForgotPasswordState>(
                builder: (context, state) {
                  final isLoading = state is ForgotPasswordPasswordLoading;

                  return SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _handleResetPassword,
                      child: isLoading
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Text('รีเซ็ตรหัสผ่าน'),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
