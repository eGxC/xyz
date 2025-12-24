import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/usecases/translate_text.dart';
import 'translation_event.dart';
import 'translation_state.dart';

@injectable
class TranslationBloc extends Bloc<TranslationEvent, TranslationState> {
  final TranslateText translateText;

  TranslationBloc(this.translateText)
      : super(const TranslationInitial()) {
    on<TranslateTextRequested>(_onTranslateTextRequested);
    on<SwapLanguagesRequested>(_onSwapLanguagesRequested);
    on<ClearTranslationRequested>(_onClearTranslationRequested);
    on<SourceLanguageChanged>(_onSourceLanguageChanged);
    on<TargetLanguageChanged>(_onTargetLanguageChanged);
  }

  Future<void> _onTranslateTextRequested(
    TranslateTextRequested event,
    Emitter<TranslationState> emit,
  ) async {
    emit(TranslationLoading(
      sourceLanguage: event.sourceLanguage,
      targetLanguage: event.targetLanguage,
    ));

    final result = await translateText(
      TranslateTextParams(
        text: event.text,
        sourceLanguage: event.sourceLanguage,
        targetLanguage: event.targetLanguage,
      ),
    );

    result.fold(
      (failure) => emit(TranslationError(
        message: failure.message,
        sourceLanguage: event.sourceLanguage,
        targetLanguage: event.targetLanguage,
      )),
      (translation) => emit(TranslationSuccess(
        translation: translation,
        sourceLanguage: event.sourceLanguage,
        targetLanguage: event.targetLanguage,
      )),
    );
  }

  void _onSwapLanguagesRequested(
    SwapLanguagesRequested event,
    Emitter<TranslationState> emit,
  ) {
    if (state.sourceLanguage == 'auto') return;

    if (state is TranslationSuccess) {
      final currentState = state as TranslationSuccess;
      emit(TranslationSuccess(
        translation: currentState.translation,
        sourceLanguage: state.targetLanguage,
        targetLanguage: state.sourceLanguage,
      ));
    } else {
      emit(TranslationInitial(
        sourceLanguage: state.targetLanguage,
        targetLanguage: state.sourceLanguage,
      ));
    }
  }

  void _onClearTranslationRequested(
    ClearTranslationRequested event,
    Emitter<TranslationState> emit,
  ) {
    emit(TranslationInitial(
      sourceLanguage: state.sourceLanguage,
      targetLanguage: state.targetLanguage,
    ));
  }

  void _onSourceLanguageChanged(
    SourceLanguageChanged event,
    Emitter<TranslationState> emit,
  ) {
    if (state is TranslationSuccess) {
      final currentState = state as TranslationSuccess;
      emit(TranslationSuccess(
        translation: currentState.translation,
        sourceLanguage: event.languageCode,
        targetLanguage: state.targetLanguage,
      ));
    } else {
      emit(TranslationInitial(
        sourceLanguage: event.languageCode,
        targetLanguage: state.targetLanguage,
      ));
    }
  }

  void _onTargetLanguageChanged(
    TargetLanguageChanged event,
    Emitter<TranslationState> emit,
  ) {
    if (state is TranslationSuccess) {
      final currentState = state as TranslationSuccess;
      emit(TranslationSuccess(
        translation: currentState.translation,
        sourceLanguage: state.sourceLanguage,
        targetLanguage: event.languageCode,
      ));
    } else {
      emit(TranslationInitial(
        sourceLanguage: state.sourceLanguage,
        targetLanguage: event.languageCode,
      ));
    }
  }
}
