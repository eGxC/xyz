import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import '../../../../core/errors/exceptions.dart';

abstract class ForgotPasswordRemoteDataSource {
  /// Send password reset email to the user
  Future<void> sendPasswordResetEmail(String email);

  /// Reset password using action code and new password
  Future<void> resetPassword(String code, String newPassword);
}

class ForgotPasswordRemoteDataSourceImpl
    implements ForgotPasswordRemoteDataSource {
  final FirebaseAuth _firebaseAuth;

  ForgotPasswordRemoteDataSourceImpl({required FirebaseAuth firebaseAuth})
      : _firebaseAuth = firebaseAuth;

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw AuthException('No account found with this email address');
      } else if (e.code == 'invalid-email') {
        throw AuthException('Invalid email address format');
      }
      throw AuthException('Failed to send reset email: ${e.message}');
    } on PlatformException catch (e) {
      throw AuthException('Platform error: ${e.message}');
    } catch (e) {
      throw AuthException('Unexpected error sending reset email: $e');
    }
  }

  @override
  Future<void> resetPassword(String code, String newPassword) async {
    try {
      // Verify code first, then confirm password reset
      // Note: Firebase handles code verification internally in confirmPasswordReset
      await _firebaseAuth.confirmPasswordReset(
        code: code,
        newPassword: newPassword,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-action-code') {
        throw AuthException('The reset link has expired or is invalid');
      } else if (e.code == 'user-disabled') {
        throw AuthException('This account has been disabled');
      } else if (e.code == 'weak-password') {
        throw AuthException('Password is too weak. Please choose a stronger password');
      }
      throw AuthException('Failed to reset password: ${e.message}');
    } on PlatformException catch (e) {
      throw AuthException('Platform error: ${e.message}');
    } catch (e) {
      throw AuthException('Unexpected error resetting password: $e');
    }
  }
}
