import 'package:injectable/injectable.dart';
import 'package:translator/translator.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/translation_model.dart';
import 'package:uuid/uuid.dart';

abstract class TranslationRemoteDataSource {
  Future<TranslationModel> translateText({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  });

  Future<String> detectLanguage(String text);
}

@Injectable(as: TranslationRemoteDataSource)
class TranslationRemoteDataSourceImpl implements TranslationRemoteDataSource {
  final GoogleTranslator translator;
  final Uuid uuid;

  TranslationRemoteDataSourceImpl(this.translator, this.uuid);

  @override
  Future<TranslationModel> translateText({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    try {
      // Auto detect language if set to 'auto'
      final from = sourceLanguage == 'auto' ? 'auto' : sourceLanguage;

      final translation = await translator.translate(
        text,
        from: from,
        to: targetLanguage,
      );

      return TranslationModel(
        id: uuid.v4(),
        sourceText: text,
        translatedText: translation.text,
        sourceLanguage: translation.sourceLanguage.code,
        targetLanguage: targetLanguage,
        timestamp: DateTime.now(),
      );
    } catch (e) {
      throw TranslationException('Failed to translate: ${e.toString()}');
    }
  }

  @override
  Future<String> detectLanguage(String text) async {
    try {
      final translation = await translator.translate(text, from: 'auto');
      return translation.sourceLanguage.code;
    } catch (e) {
      throw TranslationException('Failed to detect language: ${e.toString()}');
    }
  }
}

@module
abstract class TranslationModule {
  @singleton
  GoogleTranslator get translator => GoogleTranslator();

  @singleton
  Uuid get uuid => const Uuid();
}
