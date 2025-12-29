import 'package:equatable/equatable.dart';
import '../../domain/entities/translation.dart';

/// Enum to represent connectivity status
enum ConnectivityStatus { online, offline, checking }

/// Enum to represent translation mode
enum TranslationMode { online, offline, cached }

abstract class TranslationState extends Equatable {
  final String sourceLanguage;
  final String targetLanguage;
  final ConnectivityStatus connectivity;
  final TranslationMode? translationMode;
  final bool hasOfflineModel;

  const TranslationState({
    required this.sourceLanguage,
    required this.targetLanguage,
    this.connectivity = ConnectivityStatus.checking,
    this.translationMode,
    this.hasOfflineModel = false,
  });

  @override
  List<Object?> get props =>
      [sourceLanguage, targetLanguage, connectivity, translationMode, hasOfflineModel];
}

class TranslationInitial extends TranslationState {
  const TranslationInitial({
    super.sourceLanguage = 'vi',
    super.targetLanguage = 'en',
    super.connectivity = ConnectivityStatus.checking,
    super.translationMode,
    super.hasOfflineModel = false,
  });
}

class TranslationLoading extends TranslationState {
  const TranslationLoading({
    required super.sourceLanguage,
    required super.targetLanguage,
    super.connectivity = ConnectivityStatus.checking,
    super.translationMode,
    super.hasOfflineModel = false,
  });
}

class TranslationSuccess extends TranslationState {
  final Translation translation;

  const TranslationSuccess({
    required this.translation,
    required super.sourceLanguage,
    required super.targetLanguage,
    super.connectivity = ConnectivityStatus.checking,
    super.translationMode,
    super.hasOfflineModel = false,
  });

  @override
  List<Object?> get props => [
        translation,
        sourceLanguage,
        targetLanguage,
        connectivity,
        translationMode,
        hasOfflineModel,
      ];
}

class TranslationError extends TranslationState {
  final String message;

  const TranslationError({
    required this.message,
    required super.sourceLanguage,
    required super.targetLanguage,
    super.connectivity = ConnectivityStatus.checking,
    super.translationMode,
    super.hasOfflineModel = false,
  });

  @override
  List<Object?> get props => [
        message,
        sourceLanguage,
        targetLanguage,
        connectivity,
        translationMode,
        hasOfflineModel,
      ];
}

class LanguageDetected extends TranslationState {
  final String detectedLanguage;

  const LanguageDetected({
    required this.detectedLanguage,
    required super.sourceLanguage,
    required super.targetLanguage,
    super.connectivity = ConnectivityStatus.checking,
    super.translationMode,
    super.hasOfflineModel = false,
  });

  @override
  List<Object?> get props => [
        detectedLanguage,
        sourceLanguage,
        targetLanguage,
        connectivity,
        translationMode,
        hasOfflineModel,
      ];
}
