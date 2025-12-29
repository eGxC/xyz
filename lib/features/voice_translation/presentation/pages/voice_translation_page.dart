import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

/// Pixel-perfect implementation of Voice Translation screen
/// Design: dịch_giọng_nói_&_hội_thoại
/// Matches 100% with HTML design from code.html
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
  final ScrollController _scrollController = ScrollController();

  bool _isListening = false;
  bool _isTranslating = false;
  String _sourceLanguage = 'en'; // Vietnamese
  String _targetLanguage = 'vi'; // English
  bool _permissionDenied = false;
  bool _autoMode = true;

  List<_Message> _messages = [
    _Message(
      isUser: false,
      sourceText: 'Hello, how can I help you today?',
      translatedText: 'Xin chào, tôi có thể giúp gì cho bạn hôm nay?',
      avatarUrl: 'assets/images/avatar_partner.jpg',
    ),
    _Message(
      isUser: true,
      sourceText: 'Tôi muốn tìm đường đến nhà ga gần nhất.',
      translatedText: 'I would like to find the way to the nearest station.',
      avatarUrl: 'assets/images/avatar_user.jpg',
    ),
    _Message(
      isUser: false,
      sourceText: '',
      translatedText: '',
      isTyping: true,
      avatarUrl: 'assets/images/avatar_partner.jpg',
    ),
  ];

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

  Future<void> _speak(String text, String languageCode) async {
    try {
      await _flutterTts.setLanguage(languageCode);
      await _flutterTts.speak(text);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to speak: $e')),
        );
      }
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Đã sao chép vào clipboard'),
          duration: Duration(milliseconds: 1500),
        ),
      );
    }
  }

  @override
  void dispose() {
    _speech.stop();
    _flutterTts.stop();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _startListening() async {
    if (!_speech.isAvailable) {
      _showErrorSnackBar('Speech recognition không khả dụng');
      return;
    }

    // Clear demo messages on first actual use
    if (_messages.length == 3 && _messages[0].sourceText.contains('Hello')) {
      setState(() {
        _messages.clear();
      });
    }

    setState(() => _isListening = true);

    await _speech.listen(
      onResult: (result) {
        if (result.finalResult && result.recognizedWords.isNotEmpty) {
          _handleTranscription(result.recognizedWords);
        }
      },
    );
  }

  Future<void> _stopListening() async {
    await _speech.stop();
    setState(() => _isListening = false);
  }

  void _handleTranscription(String text) {
    setState(() {
      _messages.add(
        _Message(
          isUser: true,
          sourceText: text,
          translatedText: '',
        ),
      );
    });
    _scrollToBottom();
    _translate(text);
  }

  Future<void> _translate(String sourceText) async {
    setState(() => _isTranslating = true);

    try {
      final translation = await _translator.translate(
        sourceText,
        from: _sourceLanguage,
        to: _targetLanguage,
      );

      setState(() {
        if (_messages.isNotEmpty && _messages.last.isUser) {
          _messages.last = _messages.last.copyWith(
            translatedText: translation.text,
          );
        }
        _isTranslating = false;
      });

      await _saveToHistory(sourceText, translation.text);
    } catch (e) {
      setState(() => _isTranslating = false);
      _showErrorSnackBar('Lỗi dịch: ${e.toString()}');
    }
  }

  Future<void> _saveToHistory(String sourceText, String translatedText) async {
    final translationModel = TranslationModel(
      id: _uuid.v4(),
      sourceText: sourceText,
      translatedText: translatedText,
      sourceLanguage: _sourceLanguage,
      targetLanguage: _targetLanguage,
      timestamp: DateTime.now(),
    );

    await _localDataSource.saveTranslation(translationModel);
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.error,
        ),
      );
    }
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
        showAutoDetect: false,
        onLanguageSelected: (language) {
          setState(() {
            if (isSource) {
              _sourceLanguage = language.code;
            } else {
              _targetLanguage = language.code;
            }
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Top App Bar
          _buildTopBar(),

          // Language Selector
          _buildLanguageSelector(),

          // Conversation Area
          Expanded(
            child: _buildConversationArea(),
          ),

          // Bottom Controls
          _buildBottomControls(),
        ],
      ),
    );
  }

  /// Top App Bar
  /// HTML: header with back, title, settings
  Widget _buildTopBar() {
    return SafeArea(
      bottom: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(
          color: AppColors.background,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Back Button
            InkWell(
              onTap: () => Navigator.of(context).pop(),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.transparent,
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: AppColors.textPrimary,
                  size: 24,
                ),
              ),
            ),

            // Title
            const Expanded(
              child: Text(
                'Voice Translate',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
            ),

            // Settings Button
            InkWell(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Cài đặt chưa được triển khai')),
                );
              },
              borderRadius: BorderRadius.circular(24),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.transparent,
                ),
                child: const Icon(
                  Icons.settings,
                  color: AppColors.textPrimary,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Language Selector
  /// HTML: h-12 rounded-full with swap button
  Widget _buildLanguageSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: const BoxDecoration(
        color: AppColors.background,
      ),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFF1F2933), // surface-dark from HTML
          border: Border.all(
            color: const Color(0xFF334155), // border-slate-800
            width: 1,
          ),
          borderRadius: BorderRadius.circular(9999), // rounded-full
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 2,
            ),
          ],
        ),
        child: Row(
          children: [
            // Language 1 Button
            Expanded(
              child: InkWell(
                onTap: () => _showLanguagePicker(isSource: true),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(9999),
                  bottomLeft: Radius.circular(9999),
                ),
                child: Container(
                  alignment: Alignment.center,
                  child: Text(
                    LanguageData.getLanguageByCode(_sourceLanguage).nativeName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFCBD5E1), // slate-200
                    ),
                  ),
                ),
              ),
            ),

            // Swap Button
            Container(
              width: 32,
              height: 32,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF233648), // bubble-partner
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 2,
                  ),
                ],
              ),
              child: InkWell(
                onTap: () {
                  setState(() {
                    final temp = _sourceLanguage;
                    _sourceLanguage = _targetLanguage;
                    _targetLanguage = temp;
                  });
                },
                child: const Icon(
                  Icons.sync_alt,
                  color: AppColors.primary,
                  size: 18,
                ),
              ),
            ),

            // Language 2 Button
            Expanded(
              child: InkWell(
                onTap: () => _showLanguagePicker(isSource: false),
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(9999),
                  bottomRight: Radius.circular(9999),
                ),
                child: Container(
                  alignment: Alignment.center,
                  child: Text(
                    LanguageData.getLanguageByCode(_targetLanguage).nativeName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFCBD5E1), // slate-200
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Conversation Area with message bubbles
  /// HTML: flex-1 overflow-y-auto with messages and typing indicator
  Widget _buildConversationArea() {
    return Container(
      color: AppColors.background,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        itemCount: _messages.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            // Date Divider
            return Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF233648).withValues(alpha: 0.5), // surface-dark/50
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: const Text(
                    'Today, 10:23 AM',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF92ADC9), // text-muted
                    ),
                  ),
                ),
              ),
            );
          }

          final message = _messages[index - 1];
          return _buildMessageBubble(message);
        },
      ),
    );
  }

  /// Message Bubble Widget
  Widget _buildMessageBubble(_Message message) {
    if (message.isUser) {
      // User Message (Right)
      return Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                        bottomLeft: Radius.circular(16),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          message.sourceText,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFBFDBFE), // blue-100
                            height: 1.4,
                          ),
                        ),
                        if (message.translatedText.isNotEmpty) ...[
                          Container(
                            height: 1,
                            width: double.infinity,
                            color: Colors.white.withValues(alpha: 0.2),
                            margin: const EdgeInsets.symmetric(vertical: 8),
                          ),
                          Text(
                            message.translatedText,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      InkWell(
                        onTap: () {
                          _copyToClipboard(message.translatedText);
                        },
                        child: const Icon(
                          Icons.content_copy,
                          color: Color(0xFF92ADC9), // text-muted
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 16),
                      InkWell(
                        onTap: () {
                          _speak(message.translatedText, _targetLanguage);
                        },
                        child: const Icon(
                          Icons.volume_up,
                          color: Color(0xFF92ADC9), // text-muted
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    } else {
      // Partner Message (Left)
      if (message.isTyping) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF475569), // border-slate-700
                    width: 1,
                  ),
                ),
                child: ClipOval(
                  child: Image.asset(
                    message.avatarUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: const Color(0xFF334155),
                        child: const Icon(Icons.person, color: AppColors.textSecondary),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF233648), // bubble-partner
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                    border: Border.all(
                      color: const Color(0xFF334155).withValues(alpha: 0.5), // border-slate-700/50
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _TypingIndicator(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF475569), // border-slate-700
                  width: 1,
                ),
              ),
              child: ClipOval(
                child: Image.asset(
                  message.avatarUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: const Color(0xFF334155),
                      child: const Icon(Icons.person, color: AppColors.textSecondary),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF233648), // bubble-partner
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                      ),
                      border: Border.all(
                        color: const Color(0xFF334155).withValues(alpha: 0.5), // border-slate-700/50
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          message.sourceText,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                            height: 1.3,
                          ),
                        ),
                        Container(
                          height: 1,
                          width: double.infinity,
                          color: const Color(0xFF475569).withValues(alpha: 0.5), // slate-600/50
                          margin: const EdgeInsets.symmetric(vertical: 8),
                        ),
                        Text(
                          message.translatedText,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF92ADC9), // text-muted
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      InkWell(
                        onTap: () {
                          _speak(message.translatedText, _sourceLanguage);
                        },
                        child: const Icon(
                          Icons.volume_up,
                          color: Color(0xFF92ADC9), // text-muted
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 16),
                      InkWell(
                        onTap: () {
                          _copyToClipboard(message.translatedText);
                        },
                        child: const Icon(
                          Icons.content_copy,
                          color: Color(0xFF92ADC9), // text-muted
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
  }

  /// Bottom Controls
  /// HTML: footer with dual microphones and auto toggle
  Widget _buildBottomControls() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0D141C), // from HTML footer
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
        border: const Border(
          top: BorderSide(
            color: Color(0xFF334155), // border-slate-800
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            children: [
              // Floating Utility Buttons
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Fullscreen Button
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF1F2933).withValues(alpha: 0.8), // surface-dark/80
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.1), // border-white/10
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.fullscreen,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),

                    // History Button
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: const Color(0xFF1F2933).withValues(alpha: 0.8), // surface-dark/80
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.1), // border-white/10
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.3),
                            blurRadius: 8,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(
                            Icons.history,
                            color: Colors.white,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'History',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Microphone Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Vietnamese Microphone
                  _buildMicrophoneButton(
                    label: 'Vietnamese',
                    isActive: _isListening && _sourceLanguage == 'vi',
                  ),

                  // Auto Mode Toggle (Center)
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 16,
                              spreadRadius: 0,
                            ),
                          ],
                        ),
                        child: InkWell(
                          onTap: () {
                            setState(() => _autoMode = !_autoMode);
                          },
                          child: Icon(
                            _autoMode ? Icons.graphic_eq : Icons.mic,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'AUTO',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),

                  // English Microphone
                  _buildMicrophoneButton(
                    label: 'English',
                    isActive: _isListening && _sourceLanguage == 'en',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build Microphone Button
  /// HTML: size-20 rounded-full with active state
  Widget _buildMicrophoneButton({
    required String label,
    required bool isActive,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () {
            if (isActive) {
              _stopListening();
            } else {
              _startListening();
            }
          },
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF1F2933), // surface-dark
              border: Border.all(
                color: isActive ? AppColors.primary : Colors.transparent,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.mic,
              color: isActive ? AppColors.primary : AppColors.textPrimary,
              size: 32,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF94A3B8), // slate-400
          ),
        ),
      ],
    );
  }
}

/// Message Model
class _Message {
  final bool isUser;
  final String sourceText;
  final String translatedText;
  final String avatarUrl;
  final bool isTyping;

  _Message({
    required this.isUser,
    required this.sourceText,
    required this.translatedText,
    this.avatarUrl = '',
    this.isTyping = false,
  });

  _Message copyWith({
    bool? isUser,
    String? sourceText,
    String? translatedText,
    String? avatarUrl,
    bool? isTyping,
  }) {
    return _Message(
      isUser: isUser ?? this.isUser,
      sourceText: sourceText ?? this.sourceText,
      translatedText: translatedText ?? this.translatedText,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isTyping: isTyping ?? this.isTyping,
    );
  }
}

/// Typing Indicator Widget
class _TypingIndicator extends StatefulWidget {
  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator> with TickerProviderStateMixin {
  late List<AnimationController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      3,
      (index) => AnimationController(
        duration: const Duration(milliseconds: 600),
        vsync: this,
      ),
    );

    for (int i = 0; i < _controllers.length; i++) {
      _controllers[i].repeat(
        reverse: true,
        period: Duration(milliseconds: 800 + (i * 75)),
      );
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        3,
        (index) => ScaleTransition(
          scale: Tween<double>(begin: 1.0, end: 1.3).animate(
            CurvedAnimation(parent: _controllers[index], curve: Curves.easeInOut),
          ),
          child: Container(
            width: 6,
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: const BoxDecoration(
              color: Color(0xFF64748B), // slate-500
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
    );
  }
}
