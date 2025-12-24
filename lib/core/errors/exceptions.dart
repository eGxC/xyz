class ServerException implements Exception {
  final String message;
  ServerException([this.message = 'Server error occurred']);
}

class CacheException implements Exception {
  final String message;
  CacheException([this.message = 'Cache error occurred']);
}

class NetworkException implements Exception {
  final String message;
  NetworkException([this.message = 'Network error occurred']);
}

class TranslationException implements Exception {
  final String message;
  TranslationException([this.message = 'Translation error occurred']);
}

class OCRException implements Exception {
  final String message;
  OCRException([this.message = 'OCR error occurred']);
}

class SpeechRecognitionException implements Exception {
  final String message;
  SpeechRecognitionException([this.message = 'Speech recognition error']);
}

class PermissionException implements Exception {
  final String message;
  PermissionException([this.message = 'Permission denied']);
}

class AuthException implements Exception {
  final String message;
  AuthException([this.message = 'Authentication error']);
}
