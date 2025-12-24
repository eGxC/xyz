import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:translator/translator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/models/language.dart';
import '../../../../core/di/injection.dart';
import '../../../text_translation/presentation/widgets/language_picker_modal.dart';
import '../../../text_translation/data/datasources/translation_local_datasource.dart';
import '../../../text_translation/data/models/translation_model.dart';

class VoiceTranslationPage extends StatefulWidget {
  const VoiceTranslationPage({super.key});

  @override
  State<VoiceTranslationPage> createState() => _VoiceTranslationPageState();
}

class _VoiceTranslationPageState extends State<VoiceTranslationPage> {
  late stt.SpeechToText _speech;
  late FlutterTts _flutterTts;
  late GoogleTranslator _translator;
  final TranslationLocalDataSource _localDataSource = getIt<TranslationLocalDataSource>();
  final Uuid _uuid = const Uuid();

  bool _isListening = false;
  bool _isTranslating = false;
  String _sourceText = '';
  String _translatedText = '';
  String _sourceLanguage = 'en';
  String _targetLanguage = 'vi';
  double _confidence = 0.0;
  bool _permissionDenied = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _flutterTts = FlutterTts();
    _translator = GoogleTranslator();
    _initializeSpeech();
    _setupTts();
  }

  Future<void> _initializeSpeech() async {
    final status = await Permission.microphone.request();
    if (status.isGranted) {
      await _speech.initialize();
      setState(() => _permissionDenied = false);
    } else {
      setState(() => _permissionDenied = true);
    }
  }

  Future<void> _setupTts() async {
    await _flutterTts.setLanguage(_targetLanguage);
    await _flutterTts.setSpeechRate(0.5);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);
  }

  @override
  void dispose() {
    _speech.stop();
    _flutterTts.stop();
    super.dispose();
  }

  Future<void> _startListening() async {
    if (!_speech.isAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Speech recognition không khả dụng'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isListening = true;
      _sourceText = '';
      _translatedText = '';
    });

    await _speech.listen(
      onResult: (result) {
        setState(() {
          _sourceText = result.recognizedWords;
          _confidence = result.confidence;
        });

        if (result.finalResult) {
          _translate();
        }
      },
      localeId: _sourceLanguage == 'auto' ? 'en_US' : '${_sourceLanguage}_${_sourceLanguage.toUpperCase()}',
    );
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    setState(() => _isListening = false);
  }

  Future<void> _translate() async {
    if (_sourceText.trim().isEmpty) return;

    setState(() => _isTranslating = true);

    try {
      final translation = await _translator.translate(
        _sourceText,
        from: _sourceLanguage == 'auto' ? 'auto' : _sourceLanguage,
        to: _targetLanguage,
      );

      setState(() {
        _translatedText = translation.text;
        _isTranslating = false;
      });

      await _saveToHistory(translation.sourceLanguage.code);
      await _speak(_translatedText);
    } catch (e) {
      setState(() => _isTranslating = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi dịch: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _saveToHistory(String detectedLanguage) async {
    final translationModel = TranslationModel(
      id: _uuid.v4(),
      sourceText: _sourceText,
      translatedText: _translatedText,
      sourceLanguage: detectedLanguage,
      targetLanguage: _targetLanguage,
      timestamp: DateTime.now(),
    );

    await _localDataSource.saveTranslation(translationModel);
  }

  Future<void> _speak(String text) async {
    await _flutterTts.setLanguage(_targetLanguage);
    await _flutterTts.speak(text);
  }

  void _swapLanguages() {
    if (_sourceLanguage == 'auto') return;

    setState(() {
      final temp = _sourceLanguage;
      _sourceLanguage = _targetLanguage;
      _targetLanguage = temp;
      _sourceText = '';
      _translatedText = '';
    });
  }

  void _showLanguagePicker({required bool isSource}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LanguagePickerModal(
        currentLanguage: LanguageData.getLanguageByCode(
          isSource ? _sourceLanguage : _targetLanguage,
        ),
        showAutoDetect: isSource,
        onLanguageSelected: (language) {
          setState(() {
            if (isSource) {
              _sourceLanguage = language.code;
            } else {
              _targetLanguage = language.code;
            }
            _sourceText = '';
            _translatedText = '';
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Dịch Giọng nói'),
        backgroundColor: AppColors.background,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _showLanguagePicker(isSource: true),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              LanguageData.getLanguageByCode(_sourceLanguage).nativeName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.keyboard_arrow_down,
                              color: Colors.white,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: _swapLanguages,
                    icon: const Icon(Icons.swap_horiz),
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: InkWell(
                      onTap: () => _showLanguagePicker(isSource: false),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              LanguageData.getLanguageByCode(_targetLanguage).nativeName,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.keyboard_arrow_down,
                              color: AppColors.textSecondary,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_permissionDenied) ...[
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.error.withOpacity(0.3)),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.mic_off,
                              color: AppColors.error,
                              size: 48,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Cần quyền truy cập microphone',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Vui lòng cấp quyền microphone trong Cài đặt để sử dụng tính năng dịch giọng nói',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () async {
                                await openAppSettings();
                              },
                              icon: const Icon(Icons.settings),
                              label: const Text('Mở Cài đặt'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (_sourceText.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'BẠN NÓI',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (_confidence > 0)
                                  Text(
                                    '${(_confidence * 100).toInt()}%',
                                    style: TextStyle(
                                      color: _confidence > 0.8 ? AppColors.success : AppColors.warning,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _sourceText,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (_translatedText.isNotEmpty) ...[
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'BẢN DỊCH',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppColors.success,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _translatedText,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 20,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  onPressed: () => _speak(_translatedText),
                                  icon: const Icon(Icons.volume_up),
                                  color: AppColors.primary,
                                  iconSize: 28,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ] else if (_isTranslating) ...[
                      const Center(
                        child: CircularProgressIndicator(color: AppColors.primary),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _isListening ? _stopListening : _startListening,
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: _isListening
                              ? [AppColors.error, AppColors.error.withOpacity(0.8)]
                              : [AppColors.primary, AppColors.accent2],
                        ),
                        boxShadow: [
                          if (_isListening)
                            BoxShadow(
                              color: AppColors.error.withOpacity(0.4),
                              blurRadius: 20,
                              spreadRadius: 5,
                            ),
                        ],
                      ),
                      child: Icon(
                        _isListening ? Icons.stop : Icons.mic,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _isListening ? 'Nhấn để dừng' : 'Nhấn để nói',
                    style: TextStyle(
                      color: AppColors.textSecondary.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
