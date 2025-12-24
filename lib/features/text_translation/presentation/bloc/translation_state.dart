import 'package:equatable/equatable.dart';
import '../../domain/entities/translation.dart';

abstract class TranslationState extends Equatable {
  final String sourceLanguage;
  final String targetLanguage;

  const TranslationState({
    required this.sourceLanguage,
    required this.targetLanguage,
  });

  @override
  List<Object?> get props => [sourceLanguage, targetLanguage];
}

class TranslationInitial extends TranslationState {
  const TranslationInitial({
    super.sourceLanguage = 'vi',
    super.targetLanguage = 'en',
  });
}

class TranslationLoading extends TranslationState {
  const TranslationLoading({
    required super.sourceLanguage,
    required super.targetLanguage,
  });
}

class TranslationSuccess extends TranslationState {
  final Translation translation;

  const TranslationSuccess({
    required this.translation,
    required super.sourceLanguage,
    required super.targetLanguage,
  });

  @override
  List<Object?> get props => [translation, sourceLanguage, targetLanguage];
}

class TranslationError extends TranslationState {
  final String message;

  const TranslationError({
    required this.message,
    required super.sourceLanguage,
    required super.targetLanguage,
  });

  @override
  List<Object?> get props => [message, sourceLanguage, targetLanguage];
}

class LanguageDetected extends TranslationState {
  final String detectedLanguage;

  const LanguageDetected({
    required this.detectedLanguage,
    required super.sourceLanguage,
    required super.targetLanguage,
  });

  @override
  List<Object?> get props => [detectedLanguage, sourceLanguage, targetLanguage];
}
