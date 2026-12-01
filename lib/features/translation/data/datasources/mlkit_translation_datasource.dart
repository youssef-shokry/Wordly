import 'package:google_mlkit_translation/google_mlkit_translation.dart';

import '../../domain/entities/translation_language.dart';
import '../../domain/usecases/translation_use_cases.dart';

abstract interface class MlKitTranslationClient {
  Future<bool> isModelDownloaded(String languageCode);
  Future<bool> downloadModel(String languageCode, {required bool wifiOnly});
  Future<String> translate({
    required String sourceCode,
    required String targetCode,
    required String text,
  });
}

abstract interface class MlKitTranslationModelManager {
  Future<bool> isModelDownloaded(String languageCode);
  Future<bool> downloadModel(String languageCode, {required bool wifiOnly});
}

abstract interface class TranslationSession {
  Future<String> translateText(String text);
  Future<void> close();
}

class _PluginTranslationModelManager implements MlKitTranslationModelManager {
  final OnDeviceTranslatorModelManager delegate;
  _PluginTranslationModelManager(this.delegate);
  @override
  Future<bool> isModelDownloaded(String languageCode) =>
      delegate.isModelDownloaded(languageCode);
  @override
  Future<bool> downloadModel(String languageCode, {required bool wifiOnly}) =>
      delegate.downloadModel(languageCode, isWifiRequired: wifiOnly);
}

class _PluginTranslationSession implements TranslationSession {
  final OnDeviceTranslator delegate;
  _PluginTranslationSession(this.delegate);
  @override
  Future<String> translateText(String text) => delegate.translateText(text);
  @override
  Future<void> close() => delegate.close();
}

class GoogleMlKitTranslationClient implements MlKitTranslationClient {
  final MlKitTranslationModelManager _modelManager;
  final TranslationSession Function(
    TranslateLanguage source,
    TranslateLanguage target,
  )?
  sessionFactory;

  GoogleMlKitTranslationClient({
    MlKitTranslationModelManager? modelManager,
    this.sessionFactory,
  }) : _modelManager =
           modelManager ??
           _PluginTranslationModelManager(OnDeviceTranslatorModelManager());

  TranslateLanguage _resolve(String code) {
    return TranslateLanguage.values.firstWhere(
      (language) => language.bcpCode == code,
      orElse: () =>
          throw TranslationFailure('Unsupported ML Kit language: $code'),
    );
  }

  @override
  Future<bool> isModelDownloaded(String languageCode) async {
    _resolve(languageCode);
    return _modelManager.isModelDownloaded(languageCode);
  }

  @override
  Future<bool> downloadModel(
    String languageCode, {
    required bool wifiOnly,
  }) async {
    _resolve(languageCode);
    return _modelManager.downloadModel(languageCode, wifiOnly: wifiOnly);
  }

  @override
  Future<String> translate({
    required String sourceCode,
    required String targetCode,
    required String text,
  }) async {
    final source = _resolve(sourceCode);
    final target = _resolve(targetCode);
    final translator =
        sessionFactory?.call(source, target) ??
        _PluginTranslationSession(
          OnDeviceTranslator(sourceLanguage: source, targetLanguage: target),
        );
    try {
      return await translator.translateText(text);
    } finally {
      await translator.close();
    }
  }
}

class MlKitTranslationDataSource {
  final MlKitTranslationClient client;
  const MlKitTranslationDataSource(this.client);

  TranslationLanguage requireSupported(String code) {
    final language = TranslationLanguage.fromCode(code);
    if (language == null) {
      throw TranslationFailure('The selected language is not supported.');
    }
    return language;
  }

  Future<bool> isModelDownloaded(String code) {
    requireSupported(code);
    return client.isModelDownloaded(code);
  }

  Future<bool> downloadModel(String code, {required bool wifiOnly}) {
    requireSupported(code);
    return client.downloadModel(code, wifiOnly: wifiOnly);
  }

  Future<String> translate({
    required String sourceCode,
    required String targetCode,
    required String text,
  }) {
    requireSupported(sourceCode);
    requireSupported(targetCode);
    return client.translate(
      sourceCode: sourceCode,
      targetCode: targetCode,
      text: text,
    );
  }
}
