import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/services/premium_service.dart';
import '../../../auth/domain/usecases/get_current_user.dart';
import '../../domain/usecases/translate_text.dart';
import 'translation_event.dart';
import 'translation_state.dart';

@injectable
class TranslationBloc extends Bloc<TranslationEvent, TranslationState> {
  final TranslateText translateText;
  final GetCurrentUser getCurrentUser;
  late final Connectivity _connectivity;
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;

  TranslationBloc(this.translateText, this.getCurrentUser)
      : super(const TranslationInitial()) {
    _connectivity = Connectivity();
    _initializeConnectivityListener();

    on<TranslateTextRequested>(_onTranslateTextRequested);
    on<SwapLanguagesRequested>(_onSwapLanguagesRequested);
    on<ClearTranslationRequested>(_onClearTranslationRequested);
    on<SourceLanguageChanged>(_onSourceLanguageChanged);
    on<TargetLanguageChanged>(_onTargetLanguageChanged);
    on<ConnectivityStatusChanged>(_onConnectivityStatusChanged);
    on<CheckConnectivityRequested>(_onCheckConnectivityRequested);
    on<DownloadLanguageModelRequested>(_onDownloadLanguageModelRequested);
    on<OfflineModelStatusChanged>(_onOfflineModelStatusChanged);
  }

  /// Initialize connectivity listener
  void _initializeConnectivityListener() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (results) {
        // Check if any connection type is available (other than none)
        final isOnline = results.any((result) => result != ConnectivityResult.none);
        final status = isOnline
            ? ConnectivityStatus.online
            : ConnectivityStatus.offline;
        add(ConnectivityStatusChanged(status));
      },
    );
  }

  /// Check current connectivity and update state
  Future<void> _onCheckConnectivityRequested(
    CheckConnectivityRequested event,
    Emitter<TranslationState> emit,
  ) async {
    final results = await _connectivity.checkConnectivity();
    final isOnline = results.any((result) => result != ConnectivityResult.none);
    final status = isOnline
        ? ConnectivityStatus.online
        : ConnectivityStatus.offline;
    add(ConnectivityStatusChanged(status));
  }

  /// Handle connectivity status change
  void _onConnectivityStatusChanged(
    ConnectivityStatusChanged event,
    Emitter<TranslationState> emit,
  ) {
    emit(_updateStateWithConnectivity(state, event.status));
  }

  /// Download offline translation model
  Future<void> _onDownloadLanguageModelRequested(
    DownloadLanguageModelRequested event,
    Emitter<TranslationState> emit,
  ) async {
    // Check premium status - offline models require premium
    final userResult = await getCurrentUser.call(NoParams());
    userResult.fold(
      (failure) {
        emit(TranslationError(
          message: 'โปรดเข้าสู่ระบบเพื่อดาวน์โหลดโมเดล',
          sourceLanguage: state.sourceLanguage ?? 'vi',
          targetLanguage: state.targetLanguage ?? 'en',
          connectivity: state.connectivity,
          hasOfflineModel: state.hasOfflineModel,
        ));
      },
      (user) {
        if (!PremiumService.canUseOfflineTranslation(user)) {
          emit(TranslationError(
            message: 'Offline Translation เป็นฟีเจอร์ Premium\n'
                'โปรดอัพเกรดเพื่อดาวน์โหลดโมเดลแบบออฟไลน์',
            sourceLanguage: state.sourceLanguage ?? 'vi',
            targetLanguage: state.targetLanguage ?? 'en',
            connectivity: state.connectivity,
            hasOfflineModel: state.hasOfflineModel,
          ));
          return;
        }

        // TODO: Implement actual model download
        // This should integrate with OfflineTranslationService
        // Example steps:
        // 1. Check connectivity
        // 2. Show download progress
        // 3. Download model from remote source
        // 4. Save to device storage
        // 5. Emit success state with hasOfflineModel = true

        // For now, just emit the model status change
        emit(_updateStateWithOfflineModel(state, true));
      },
    );
  }

  /// Handle offline model availability change
  void _onOfflineModelStatusChanged(
    OfflineModelStatusChanged event,
    Emitter<TranslationState> emit,
  ) {
    emit(_updateStateWithOfflineModel(state, event.isAvailable));
  }

  Future<void> _onTranslateTextRequested(
    TranslateTextRequested event,
    Emitter<TranslationState> emit,
  ) async {
    // Emit loading state with current connectivity info
    emit(TranslationLoading(
      sourceLanguage: event.sourceLanguage,
      targetLanguage: event.targetLanguage,
      connectivity: state.connectivity,
      hasOfflineModel: state.hasOfflineModel,
    ));

    // Check premium status
    final userResult = await getCurrentUser.call(NoParams());
    userResult.fold(
      (failure) {
        // User not logged in - proceed with free tier
      },
      (user) {
        // Check if user can perform translation
        if (!PremiumService.canUseAdvancedAI(user) &&
            event.text.length > 1000) {
          emit(TranslationError(
            message: 'ข้อความยาวเกิน 1000 ตัวอักษร\n'
                'นี่เป็นฟีเจอร์ Premium\n'
                'โปรดอัพเกรดเพื่อใช้งาน',
            sourceLanguage: event.sourceLanguage,
            targetLanguage: event.targetLanguage,
            connectivity: state.connectivity,
            hasOfflineModel: state.hasOfflineModel,
          ));
          return;
        }
      },
    );

    // Check current connectivity
    final results = await _connectivity.checkConnectivity();
    final isOnline = results.any((result) => result != ConnectivityResult.none);

    // Try online translation first if online
    if (isOnline) {
      final result = await translateText(
        TranslateTextParams(
          text: event.text,
          sourceLanguage: event.sourceLanguage,
          targetLanguage: event.targetLanguage,
        ),
      );

      result.fold(
        (failure) {
          // Online translation failed
          emit(TranslationError(
            message: failure.message,
            sourceLanguage: event.sourceLanguage,
            targetLanguage: event.targetLanguage,
            connectivity: ConnectivityStatus.online,
            translationMode: TranslationMode.online,
            hasOfflineModel: state.hasOfflineModel,
          ));
        },
        (translation) {
          // Online translation successful
          emit(TranslationSuccess(
            translation: translation,
            sourceLanguage: event.sourceLanguage,
            targetLanguage: event.targetLanguage,
            connectivity: ConnectivityStatus.online,
            translationMode: TranslationMode.online,
            hasOfflineModel: state.hasOfflineModel,
          ));
        },
      );
    } else {
      // Device is offline
      if (state.hasOfflineModel) {
        // Offline model available - ready to translate
        // TODO: Integrate with OfflineTranslationService
        // For now, emit error indicating service not yet integrated
        emit(TranslationError(
          message: 'Offline translation service not yet integrated. Download model when online to enable.',
          sourceLanguage: event.sourceLanguage,
          targetLanguage: event.targetLanguage,
          connectivity: ConnectivityStatus.offline,
          translationMode: TranslationMode.offline,
          hasOfflineModel: true,
        ));
      } else {
        // No offline model available, prompt user to download
        emit(TranslationError(
          message: 'Offline. Download a translation model to use this feature.',
          sourceLanguage: event.sourceLanguage,
          targetLanguage: event.targetLanguage,
          connectivity: ConnectivityStatus.offline,
          translationMode: TranslationMode.offline,
          hasOfflineModel: false,
        ));
      }
    }
  }

  void _onSwapLanguagesRequested(
    SwapLanguagesRequested event,
    Emitter<TranslationState> emit,
  ) {
    if (state.sourceLanguage == 'auto') return;
    emit(_updateLanguages(
      sourceLanguage: state.targetLanguage,
      targetLanguage: state.sourceLanguage,
    ));
  }

  void _onClearTranslationRequested(
    ClearTranslationRequested event,
    Emitter<TranslationState> emit,
  ) {
    emit(TranslationInitial(
      sourceLanguage: state.sourceLanguage,
      targetLanguage: state.targetLanguage,
      connectivity: state.connectivity,
      hasOfflineModel: state.hasOfflineModel,
    ));
  }

  void _onSourceLanguageChanged(
    SourceLanguageChanged event,
    Emitter<TranslationState> emit,
  ) {
    emit(_updateLanguages(sourceLanguage: event.languageCode));
  }

  void _onTargetLanguageChanged(
    TargetLanguageChanged event,
    Emitter<TranslationState> emit,
  ) {
    emit(_updateLanguages(targetLanguage: event.languageCode));
  }

  /// Helper to update languages while preserving other state
  TranslationState _updateLanguages({
    String? sourceLanguage,
    String? targetLanguage,
  }) {
    final newSource = sourceLanguage ?? state.sourceLanguage;
    final newTarget = targetLanguage ?? state.targetLanguage;

    if (state is TranslationSuccess) {
      final currentState = state as TranslationSuccess;
      return TranslationSuccess(
        translation: currentState.translation,
        sourceLanguage: newSource,
        targetLanguage: newTarget,
        connectivity: state.connectivity,
        translationMode: state.translationMode,
        hasOfflineModel: state.hasOfflineModel,
      );
    }
    return TranslationInitial(
      sourceLanguage: newSource,
      targetLanguage: newTarget,
      connectivity: state.connectivity,
      hasOfflineModel: state.hasOfflineModel,
    );
  }

  /// Helper method to update state with connectivity info
  TranslationState _updateStateWithConnectivity(
    TranslationState currentState,
    ConnectivityStatus status,
  ) {
    if (currentState is TranslationSuccess) {
      return TranslationSuccess(
        translation: currentState.translation,
        sourceLanguage: currentState.sourceLanguage,
        targetLanguage: currentState.targetLanguage,
        connectivity: status,
        translationMode: currentState.translationMode,
        hasOfflineModel: currentState.hasOfflineModel,
      );
    } else if (currentState is TranslationLoading) {
      return TranslationLoading(
        sourceLanguage: currentState.sourceLanguage,
        targetLanguage: currentState.targetLanguage,
        connectivity: status,
        translationMode: currentState.translationMode,
        hasOfflineModel: currentState.hasOfflineModel,
      );
    } else if (currentState is TranslationError) {
      return TranslationError(
        message: currentState.message,
        sourceLanguage: currentState.sourceLanguage,
        targetLanguage: currentState.targetLanguage,
        connectivity: status,
        translationMode: currentState.translationMode,
        hasOfflineModel: currentState.hasOfflineModel,
      );
    }
    return TranslationInitial(
      sourceLanguage: currentState.sourceLanguage,
      targetLanguage: currentState.targetLanguage,
      connectivity: status,
      hasOfflineModel: currentState.hasOfflineModel,
    );
  }

  /// Helper method to update state with offline model availability
  TranslationState _updateStateWithOfflineModel(
    TranslationState currentState,
    bool hasModel,
  ) {
    if (currentState is TranslationSuccess) {
      return TranslationSuccess(
        translation: currentState.translation,
        sourceLanguage: currentState.sourceLanguage,
        targetLanguage: currentState.targetLanguage,
        connectivity: currentState.connectivity,
        translationMode: currentState.translationMode,
        hasOfflineModel: hasModel,
      );
    } else if (currentState is TranslationLoading) {
      return TranslationLoading(
        sourceLanguage: currentState.sourceLanguage,
        targetLanguage: currentState.targetLanguage,
        connectivity: currentState.connectivity,
        translationMode: currentState.translationMode,
        hasOfflineModel: hasModel,
      );
    } else if (currentState is TranslationError) {
      return TranslationError(
        message: currentState.message,
        sourceLanguage: currentState.sourceLanguage,
        targetLanguage: currentState.targetLanguage,
        connectivity: currentState.connectivity,
        translationMode: currentState.translationMode,
        hasOfflineModel: hasModel,
      );
    }
    return TranslationInitial(
      sourceLanguage: currentState.sourceLanguage,
      targetLanguage: currentState.targetLanguage,
      connectivity: currentState.connectivity,
      hasOfflineModel: hasModel,
    );
  }

  @override
  Future<void> close() {
    _connectivitySubscription.cancel();
    return super.close();
  }
}
