import 'package:google_mlkit_translation/google_mlkit_translation.dart';

import '../../domain/entities/translation_language.dart';
import '../../domain/usecases/translation_use_cases.dart';

/// Defines the ML Kit operations used by translation and model management.
abstract interface class MlKitTranslationClient {
  Future<bool> isModelDownloaded(String languageCode);
  Future<bool> downloadModel(String languageCode, {required bool wifiOnly});
  Future<String> translate({
    required String sourceCode,
    required String targetCode,
    required String text,
  });
}

/// Exposes ML Kit model checks and downloads behind an injectable interface.
abstract interface class MlKitTranslationModelManager {
  Future<bool> isModelDownloaded(String languageCode);
  Future<bool> downloadModel(String languageCode, {required bool wifiOnly});
}

/// Represents one ML Kit translation session and its cleanup operation.
abstract interface class TranslationSession {
  Future<String> translateText(String text);
  Future<void> close();
}

/// Adapts the ML Kit plugin's model manager to the app interface.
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

/// Adapts the ML Kit plugin translator to the app session interface.
class _PluginTranslationSession implements TranslationSession {
  final OnDeviceTranslator delegate;
  _PluginTranslationSession(this.delegate);
  @override
  Future<String> translateText(String text) => delegate.translateText(text);
  @override
  Future<void> close() => delegate.close();
}

/// Validates supported codes and delegates translation work to ML Kit.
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

  /// Converts an app language code to the matching ML Kit language value.
  TranslateLanguage _resolve(String code) {
    return TranslateLanguage.values.firstWhere(
      (language) => language.bcpCode == code,
      orElse: () =>
          throw TranslationFailure('Unsupported ML Kit language: $code'),
    );
  }

  /// Checks whether ML Kit already has the requested language model.
  @override
  Future<bool> isModelDownloaded(String languageCode) async {
    _resolve(languageCode);
    return _modelManager.isModelDownloaded(languageCode);
  }

  /// Asks ML Kit to download a language model with the selected network rule.
  @override
  Future<bool> downloadModel(
    String languageCode, {
    required bool wifiOnly,
  }) async {
    _resolve(languageCode);
    return _modelManager.downloadModel(languageCode, wifiOnly: wifiOnly);
  }

  /// Translates text and always closes the short-lived ML Kit session.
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

/// Validates translation language codes before calling the ML Kit client.
class MlKitTranslationDataSource {
  final MlKitTranslationClient client;
  const MlKitTranslationDataSource(this.client);

  /// Returns the app language for a code or throws a user-facing failure.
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
