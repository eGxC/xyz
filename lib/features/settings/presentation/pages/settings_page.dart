import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../auth/presentation/bloc/auth_event.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _appVersion = '';

  @override
  void initState() {
    super.initState();
    _loadAppInfo();
    // Check auth status on page load
    context.read<AuthBloc>().add(const AuthCheckRequested());
  }

  Future<void> _loadAppInfo() async {
    final packageInfo = await PackageInfo.fromPlatform();
    setState(() {
      _appVersion = '${packageInfo.version} (${packageInfo.buildNumber})';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Cài đặt'),
        backgroundColor: AppColors.background,
      ),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          return ListView(
            children: [
              // User/Login Section at top
              _buildUserSection(state),
              _buildSection(
                title: 'TỔNG QUAN',
                children: [
                  _buildSettingsTile(
                    icon: Icons.language,
                    title: 'Ngôn ngữ ứng dụng',
                    subtitle: 'Tiếng Việt',
                    onTap: () {},
                  ),
                  _buildSettingsTile(
                    icon: Icons.palette,
                    title: 'Giao diện',
                    subtitle: 'Tối',
                    onTap: () {},
                  ),
                ],
              ),
              _buildSection(
                title: 'DỊCH VỤ',
                children: [
                  _buildSettingsTile(
                    icon: Icons.translate,
                    title: 'Dịch vụ dịch',
                    subtitle: 'Google Translate',
                    onTap: () {},
                  ),
                  _buildSettingsTile(
                    icon: Icons.download,
                    title: 'Ngôn ngữ đã tải',
                    subtitle: 'Không có',
                    onTap: () {},
                  ),
                ],
              ),
              _buildSection(
                title: 'BẢO MẬT',
                children: [
                  _buildSettingsTile(
                    icon: Icons.history,
                    title: 'Tự động xóa lịch sử',
                    subtitle: 'Tắt',
                    onTap: () {},
                  ),
                  _buildSettingsTile(
                    icon: Icons.cloud_off,
                    title: 'Chế độ ngoại tuyến',
                    subtitle: 'Tắt',
                    onTap: () {},
                  ),
                ],
              ),
              _buildSection(
                title: 'HỖ TRỢ',
                children: [
                  _buildSettingsTile(
                    icon: Icons.feedback,
                    title: 'Gửi phản hồi',
                    onTap: () {},
                  ),
                  _buildSettingsTile(
                    icon: Icons.rate_review,
                    title: 'Đánh giá ứng dụng',
                    onTap: () {},
                  ),
                  _buildSettingsTile(
                    icon: Icons.privacy_tip,
                    title: 'Chính sách bảo mật',
                    onTap: () {},
                  ),
                  _buildSettingsTile(
                    icon: Icons.description,
                    title: 'Điều khoản sử dụng',
                    onTap: () {},
                  ),
                ],
              ),
              _buildSection(
                title: 'THÔNG TIN',
                children: [
                  _buildSettingsTile(
                    icon: Icons.info,
                    title: 'Phiên bản',
                    subtitle: _appVersion.isNotEmpty ? _appVersion : 'Đang tải...',
                  ),
                  _buildSettingsTile(
                    icon: Icons.code,
                    title: 'Mã nguồn mở',
                    subtitle: 'VIBEStudio',
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Center(
                child: Text(
                  'Made with ❤️ by VIBEStudio',
                  style: TextStyle(
                    color: AppColors.textSecondary.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }

  Widget _buildUserSection(AuthState state) {
    // Check if user is authenticated
    if (state is AuthAuthenticated) {
      final user = state.user;
      // Show user info when logged in
      return Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.surfaceLight.withOpacity(0.3),
          ),
        ),
        child: Row(
          children: [
            // User Avatar
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person,
                size: 32,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 16),
            // User Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.displayName ?? 'User',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email ?? 'No email',
                    style: TextStyle(
                      color: AppColors.textSecondary.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            // Premium Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: user.hasActivePremium
                    ? AppColors.primary.withOpacity(0.2)
                    : AppColors.accent2.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                user.hasActivePremium ? 'PREMIUM' : 'FREE',
                style: TextStyle(
                  color: user.hasActivePremium ? AppColors.primary : AppColors.accent2,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      // Show login button when not logged in
      return Container(
        margin: const EdgeInsets.all(20),
        child: ElevatedButton(
          onPressed: () {
            // Navigate to login page
            context.push(AppConstants.routeLogin);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.login, size: 20),
              SizedBox(width: 8),
              Text(
                'Đăng nhập',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
          child: Text(
            title,
            style: TextStyle(
              color: AppColors.textSecondary.withOpacity(0.8),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ...children,
      ],
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: AppColors.surfaceLight,
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: AppColors.textSecondary.withOpacity(0.7),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary.withOpacity(0.5),
              ),
          ],
        ),
      ),
    );
  }
}
