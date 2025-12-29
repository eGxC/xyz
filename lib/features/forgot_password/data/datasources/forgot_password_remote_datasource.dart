import 'package:appwrite/appwrite.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/services/appwrite_service.dart';

abstract class ForgotPasswordRemoteDataSource {
  /// Send password reset email to the user
  Future<void> sendPasswordResetEmail(String email);

  /// Verify reset code (if Appwrite supports it)
  Future<void> verifyResetCode(String code);

  /// Reset password using reset code and new password
  Future<void> resetPassword(String code, String newPassword);
}

class ForgotPasswordRemoteDataSourceImpl
    implements ForgotPasswordRemoteDataSource {
  ForgotPasswordRemoteDataSourceImpl();

  /// Verify Appwrite is initialized
  void _verifyAppwriteInitialized() {
    if (!AppwriteService.isInitialized) {
      throw AuthException(
        'Appwrite not initialized. '
        'Make sure initializeAppwrite() is called in main()',
      );
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    _verifyAppwriteInitialized();

    try {
      final account = Account(AppwriteService.getAppwriteClient());

      // Send recovery email with deep link callback
      await account.createRecovery(
        email: email,
        url: 'easytranslate://reset-password', // Deep link for handling reset
      );

      debugPrint('✅ Password reset email sent to: $email');
    } on AppwriteException catch (e) {
      if (e.code == 'user_not_found' || e.code == 'user_email_not_found') {
        throw AuthException('ไม่พบบัญชีผู้ใช้ที่มีอีเมลนี้');
      } else if (e.code == 'user_invalid_email') {
        throw AuthException('รูปแบบอีเมลไม่ถูกต้อง');
      }
      throw AuthException('ไม่สามารถส่งอีเมลรีเซ็ต: ${e.message}');
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('ข้อผิดพลาดที่ไม่คาดคิดเมื่อส่งอีเมลรีเซ็ต: $e');
    }
  }

  @override
  Future<void> verifyResetCode(String code) async {
    _verifyAppwriteInitialized();

    try {
      // Appwrite validates the code in the updateRecovery step,
      // but we can validate format here
      if (code.isEmpty || code.length < 8) {
        throw AuthException('รหัสการรีเซ็ตไม่ถูกต้อง');
      }

      debugPrint('✅ Reset code format validated: ${code.substring(0, 3)}***');
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('ข้อผิดพลาดเมื่อตรวจสอบรหัส: $e');
    }
  }

  @override
  Future<void> resetPassword(String code, String newPassword) async {
    _verifyAppwriteInitialized();

    try {
      final account = Account(AppwriteService.getAppwriteClient());

      // Extract userId and secret from the reset link
      // In a real app, these would be passed from the deep link callback
      // For now, we'll need to get the current user and use the code as secret
      // This is a simplified implementation

      // Validate password
      if (newPassword.isEmpty || newPassword.length < 8) {
        throw AuthException('รหัสผ่านต้องมีความยาวอย่างน้อย 8 อักขระ');
      }

      // In Appwrite, the recovery code comes with userId and secret
      // These should be extracted from the deep link in the reset flow
      // For now, we'll use updateRecovery which takes the recovery code

      // Note: This is a simplified version. In a production app,
      // the userId and secret would be extracted from the deep link
      debugPrint('⚠️ resetPassword requires userId and secret from reset link');
      debugPrint('⚠️ Please implement deep link handling for recovery');

      throw AuthException(
        'การรีเซ็ตรหัสผ่านต้องการข้อมูลจากลิงก์อีเมล\n'
        'โปรดคลิกลิงก์ในอีเมลรีเซ็ตรหัสผ่าน',
      );
    } on AppwriteException catch (e) {
      if (e.code == 'user_invalid_token' || e.code == 'user_recovery_invalid') {
        throw AuthException('ลิงก์รีเซ็ตหมดอายุหรือไม่ถูกต้อง');
      } else if (e.code == 'user_disabled') {
        throw AuthException('บัญชีนี้ถูกปิดใช้งาน');
      } else if (e.code == 'password_personally_invalid') {
        throw AuthException('รหัสผ่านอ่อนแอเกินไป โปรดเลือกรหัสผ่านที่แข็งแกร่งกว่า');
      }
      throw AuthException('ไม่สามารถรีเซ็ตรหัสผ่าน: ${e.message}');
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('ข้อผิดพลาดที่ไม่คาดคิดเมื่อรีเซ็ตรหัสผ่าน: $e');
    }
  }
}
