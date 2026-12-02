import '../../domain/entities/translation_language.dart';
import '../../domain/repositories/translation_repository.dart';
import '../datasources/mlkit_translation_datasource.dart';

/// Sends validated translation requests to the ML Kit data source.
class TranslationRepositoryImpl implements TranslationRepository {
  final MlKitTranslationDataSource mlKit;

  const TranslationRepositoryImpl({required this.mlKit});

  @override
  Future<String> translate({
    required TranslationLanguage source,
    required TranslationLanguage target,
    required String text,
  }) {
    return mlKit.translate(
      sourceCode: source.code,
      targetCode: target.code,
      text: text,
    );
  }
}
