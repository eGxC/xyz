import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import '../models/user_model.dart';
import '../../domain/entities/user_entity.dart' show AuthProvider;
import '../../../../core/errors/exceptions.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> signInWithGoogle();
  Future<UserModel> signInWithFacebook();
  Future<UserModel> signInWithApple();
  Future<UserModel?> getCurrentUser();
  Future<void> signOut();
  Stream<UserModel?> get authStateChanges;
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  final FacebookAuth _facebookAuth;

  bool _isGoogleSignInInitialized = false;
  Future<void>? _initializationFuture;

  AuthRemoteDataSourceImpl({
    required FirebaseAuth firebaseAuth,
    required GoogleSignIn googleSignIn,
    required FacebookAuth facebookAuth,
  })  : _firebaseAuth = firebaseAuth,
        _googleSignIn = googleSignIn,
        _facebookAuth = facebookAuth;

  /// Ensures GoogleSignIn is initialized before use (lazy initialization)
  Future<void> _ensureGoogleSignInInitialized() async {
    if (_isGoogleSignInInitialized) return;

    // Prevent multiple concurrent initializations
    _initializationFuture ??= _initializeGoogleSignIn();
    await _initializationFuture;
  }

  Future<void> _initializeGoogleSignIn() async {
    if (_isGoogleSignInInitialized) return;

    try {
      await _googleSignIn.initialize(
        // clientId and serverClientId are read from Info.plist/google-services.json
      );
      _isGoogleSignInInitialized = true;
    } on PlatformException catch (e) {
      throw AuthException(
        'Failed to initialize Google Sign-In: ${e.message}\n'
        'Please ensure google-services.json (Android) and '
        'GoogleService-Info.plist (iOS) are properly configured.',
      );
    } catch (e) {
      throw AuthException('Google Sign-In initialization error: $e');
    }
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    await _ensureGoogleSignInInitialized();

    try {
      // Trigger Google Sign-In flow (v7.x API)
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate();

      // Get ID token from authentication
      final String? idToken = googleUser.authentication.idToken;

      if (idToken == null) {
        throw AuthException('Failed to get ID token from Google');
      }

      // Get access token by authorizing scopes
      final authorization = await googleUser.authorizationClient
          .authorizeScopes(['email', 'profile']);

      // Create a new Firebase credential
      final credential = GoogleAuthProvider.credential(
        accessToken: authorization.accessToken,
        idToken: idToken,
      );

      // Sign in to Firebase with the Google credential
      final userCredential =
          await _firebaseAuth.signInWithCredential(credential);

      if (userCredential.user == null) {
        throw AuthException('Failed to sign in with Google');
      }

      return UserModel.fromFirebaseUser(
        userCredential.user!,
        AuthProvider.google,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException('Google Sign-In failed: ${e.message}');
    } on PlatformException catch (e) {
      throw AuthException('Google Sign-In platform error: ${e.message}');
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Unexpected Google Sign-In error: $e');
    }
  }

  @override
  Future<UserModel> signInWithFacebook() async {
    try {
      // TODO: Implement Facebook Sign-In
      throw UnimplementedError(
        'Facebook Sign-In requires Firebase and Facebook App configuration',
      );
    } catch (e) {
      throw Exception('Facebook Sign-In failed: $e');
    }
  }

  @override
  Future<UserModel> signInWithApple() async {
    if (!Platform.isIOS) {
      throw Exception('Apple Sign-In is only available on iOS');
    }

    try {
      // TODO: Implement Apple Sign-In
      throw UnimplementedError(
        'Apple Sign-In requires Firebase and Apple Developer configuration',
      );
    } catch (e) {
      throw Exception('Apple Sign-In failed: $e');
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;

    // Determine provider
    AuthProvider provider = AuthProvider.email;
    if (user.providerData.isNotEmpty) {
      final providerId = user.providerData.first.providerId;
      if (providerId.contains('google')) {
        provider = AuthProvider.google;
      } else if (providerId.contains('facebook')) {
        provider = AuthProvider.facebook;
      } else if (providerId.contains('apple')) {
        provider = AuthProvider.apple;
      }
    }

    return UserModel.fromFirebaseUser(user, provider);
  }

  @override
  Future<void> signOut() async {
    // Ensure GoogleSignIn is initialized before signing out
    await _ensureGoogleSignInInitialized();

    await Future.wait([
      _firebaseAuth.signOut(),
      _googleSignIn.signOut(),
      _facebookAuth.logOut(),
    ]);
  }

  @override
  Stream<UserModel?> get authStateChanges {
    return _firebaseAuth.authStateChanges().map((user) {
      if (user == null) return null;

      // Determine provider
      AuthProvider provider = AuthProvider.email;
      if (user.providerData.isNotEmpty) {
        final providerId = user.providerData.first.providerId;
        if (providerId.contains('google')) {
          provider = AuthProvider.google;
        } else if (providerId.contains('facebook')) {
          provider = AuthProvider.facebook;
        } else if (providerId.contains('apple')) {
          provider = AuthProvider.apple;
        }
      }

      return UserModel.fromFirebaseUser(user, provider);
    });
  }
}
