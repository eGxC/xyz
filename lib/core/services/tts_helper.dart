import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Shared TTS (Text-to-Speech) helper service
/// Provides common TTS functionality to avoid code duplication
/// Used by both TextTranslationPage and TranslationFullscreenView
class TtsHelper {
  final FlutterTts _tts = FlutterTts();
  bool _isSpeaking = false;

  // Callbacks
  VoidCallback? onStartSpeaking;
  VoidCallback? onStopSpeaking;
  Function(String)? onError;

  /// Initialize TTS with handlers
  void initialize() {
    _tts.setStartHandler(() {
      _isSpeaking = true;
      onStartSpeaking?.call();
    });

    _tts.setCompletionHandler(() {
      _isSpeaking = false;
      onStopSpeaking?.call();
    });

    _tts.setErrorHandler((msg) {
      _isSpeaking = false;
      onStopSpeaking?.call();
      onError?.call(msg.toString());
    });
  }

  /// Speak text in specified language
  Future<void> speak(String text, String languageCode) async {
    if (_isSpeaking) {
      await stop();
      return;
    }

    try {
      await _tts.setLanguage(languageCode);
      await _tts.speak(text);
    } catch (e) {
      onError?.call('Failed to speak: $e');
      rethrow;
    }
  }

  /// Stop current speech
  Future<void> stop() async {
    try {
      await _tts.stop();
      _isSpeaking = false;
    } catch (e) {
      onError?.call('Failed to stop: $e');
      rethrow;
    }
  }

  /// Dispose TTS resources
  Future<void> dispose() async {
    try {
      await _tts.stop();
    } catch (e) {
      // Ignore errors during disposal
    }
  }
}
