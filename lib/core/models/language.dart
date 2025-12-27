import 'package:equatable/equatable.dart';

class Language extends Equatable {
  final String code;
  final String name;
  final String nativeName;
  final bool isDownloaded;
  final bool isSupported;

  const Language({
    required this.code,
    required this.name,
    required this.nativeName,
    this.isDownloaded = false,
    this.isSupported = true,
  });

  Language copyWith({
    String? code,
    String? name,
    String? nativeName,
    bool? isDownloaded,
    bool? isSupported,
  }) {
    return Language(
      code: code ?? this.code,
      name: name ?? this.name,
      nativeName: nativeName ?? this.nativeName,
      isDownloaded: isDownloaded ?? this.isDownloaded,
      isSupported: isSupported ?? this.isSupported,
    );
  }

  @override
  List<Object?> get props => [code, name, nativeName, isDownloaded, isSupported];
}

class LanguageData {
  static const List<Map<String, String>> supportedLanguages = [
    {'code': 'auto', 'name': 'Auto Detect', 'native': 'Auto'},
    {'code': 'en', 'name': 'English', 'native': 'English'},
    {'code': 'vi', 'name': 'Vietnamese', 'native': 'Tiếng Việt'},
    {'code': 'zh', 'name': 'Chinese', 'native': '中文'},
    {'code': 'zh-CN', 'name': 'Chinese (Simplified)', 'native': '简体中文'},
    {'code': 'zh-TW', 'name': 'Chinese (Traditional)', 'native': '繁體中文'},
    {'code': 'ja', 'name': 'Japanese', 'native': '日本語'},
    {'code': 'ko', 'name': 'Korean', 'native': '한국어'},
    {'code': 'fr', 'name': 'French', 'native': 'Français'},
    {'code': 'de', 'name': 'German', 'native': 'Deutsch'},
    {'code': 'es', 'name': 'Spanish', 'native': 'Español'},
    {'code': 'it', 'name': 'Italian', 'native': 'Italiano'},
    {'code': 'pt', 'name': 'Portuguese', 'native': 'Português'},
    {'code': 'ru', 'name': 'Russian', 'native': 'Русский'},
    {'code': 'ar', 'name': 'Arabic', 'native': 'العربية'},
    {'code': 'th', 'name': 'Thai', 'native': 'ไทย'},
    {'code': 'hi', 'name': 'Hindi', 'native': 'हिन्दी'},
    {'code': 'id', 'name': 'Indonesian', 'native': 'Bahasa Indonesia'},
    {'code': 'ms', 'name': 'Malay', 'native': 'Bahasa Melayu'},
    {'code': 'tl', 'name': 'Tagalog', 'native': 'Tagalog'},
    {'code': 'nl', 'name': 'Dutch', 'native': 'Nederlands'},
    {'code': 'pl', 'name': 'Polish', 'native': 'Polski'},
    {'code': 'tr', 'name': 'Turkish', 'native': 'Türkçe'},
    {'code': 'sv', 'name': 'Swedish', 'native': 'Svenska'},
    {'code': 'da', 'name': 'Danish', 'native': 'Dansk'},
    {'code': 'no', 'name': 'Norwegian', 'native': 'Norsk'},
    {'code': 'fi', 'name': 'Finnish', 'native': 'Suomi'},
    {'code': 'cs', 'name': 'Czech', 'native': 'Čeština'},
    {'code': 'el', 'name': 'Greek', 'native': 'Ελληνικά'},
    {'code': 'he', 'name': 'Hebrew', 'native': 'עברית'},
    {'code': 'uk', 'name': 'Ukrainian', 'native': 'Українська'},
    {'code': 'ro', 'name': 'Romanian', 'native': 'Română'},
    {'code': 'hu', 'name': 'Hungarian', 'native': 'Magyar'},
    {'code': 'sk', 'name': 'Slovak', 'native': 'Slovenčina'},
    {'code': 'bg', 'name': 'Bulgarian', 'native': 'Български'},
    {'code': 'hr', 'name': 'Croatian', 'native': 'Hrvatski'},
    {'code': 'sr', 'name': 'Serbian', 'native': 'Српски'},
    {'code': 'lt', 'name': 'Lithuanian', 'native': 'Lietuvių'},
    {'code': 'lv', 'name': 'Latvian', 'native': 'Latviešu'},
    {'code': 'et', 'name': 'Estonian', 'native': 'Eesti'},
    {'code': 'sl', 'name': 'Slovenian', 'native': 'Slovenščina'},
  ];

  static List<Language> get languages {
    return supportedLanguages
        .map((lang) => Language(
              code: lang['code']!,
              name: lang['name']!,
              nativeName: lang['native']!,
            ))
        .toList();
  }

  static Language getLanguageByCode(String code) {
    try {
      final langData = supportedLanguages.firstWhere(
        (lang) => lang['code'] == code,
        orElse: () => supportedLanguages[1], // Default to English
      );
      return Language(
        code: langData['code']!,
        name: langData['name']!,
        nativeName: langData['native']!,
      );
    } catch (e) {
      return Language(
        code: 'en',
        name: 'English',
        nativeName: 'English',
      );
    }
  }

  static Language getLanguageByName(String name) {
    try {
      final langData = supportedLanguages.firstWhere(
        (lang) => lang['name'] == name,
        orElse: () => supportedLanguages[1], // Default to English
      );
      return Language(
        code: langData['code']!,
        name: langData['name']!,
        nativeName: langData['native']!,
      );
    } catch (e) {
      return Language(
        code: 'en',
        name: 'English',
        nativeName: 'English',
      );
    }
  }
}
