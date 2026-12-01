import '../../domain/entities/translation_language.dart';
import '../../domain/entities/translation_model_status.dart';
import '../../domain/repositories/translation_repository.dart';
import '../../domain/usecases/translation_use_cases.dart';
import '../datasources/hive_translation_datasource.dart';
import '../datasources/mlkit_translation_datasource.dart';

class TranslationRepositoryImpl implements TranslationRepository {
  final MlKitTranslationDataSource mlKit;
  final HiveTranslationDataSource hive;
  final Map<String, Future<bool>> _downloadsInFlight = {};

  TranslationRepositoryImpl({required this.mlKit, required this.hive});

  List<TranslationLanguage> _uniqueSupported(
    Iterable<TranslationLanguage> values,
  ) {
    final codes = <String>{};
    return values
        .where((language) {
          if (TranslationLanguage.fromCode(language.code) == null) {
            throw const TranslationFailure(
              'The selected language is not supported.',
            );
          }
          return codes.add(language.code);
        })
        .toList(growable: false);
  }

  Future<TranslationModelStatus> _check(TranslationLanguage language) async {
    final downloaded = await mlKit.isModelDownloaded(language.code);
    final checkedAt = DateTime.now();
    final status = TranslationModelStatus(
      language: language,
      isDownloaded: downloaded,
      checkedAt: checkedAt,
      downloadedAt: downloaded
          ? hive.cachedDownloadedAt(language.code) ?? checkedAt
          : null,
    );
    await hive.saveModelStatus(status);
    return status;
  }

  @override
  Future<List<TranslationModelStatus>> getModelStatuses(
    Iterable<TranslationLanguage> languages,
  ) async {
    return Future.wait(_uniqueSupported(languages).map(_check));
  }

  @override
  Future<List<TranslationModelStatus>> getManagedModelStatuses() async {
    final languages = hive.managedModelCodes
        .map(TranslationLanguage.fromCode)
        .whereType<TranslationLanguage>()
        .toList(growable: false);
    final statuses = <TranslationModelStatus>[];
    for (final language in _uniqueSupported(languages)) {
      statuses.add(await _check(language));
    }
    return statuses;
  }

  Future<bool> _downloadOne(TranslationLanguage language, bool wifiOnly) async {
    final existing = _downloadsInFlight[language.code];
    if (existing != null) return existing;
    final operation = () async {
      try {
        if (await mlKit.isModelDownloaded(language.code)) return true;
        final success = await mlKit.downloadModel(
          language.code,
          wifiOnly: wifiOnly,
        );
        if (!success) return false;
        return await mlKit.isModelDownloaded(language.code);
      } catch (_) {
        throw TranslationFailure(
          'Could not download the ${language.name} language model. Check your connection and retry.',
        );
      }
    }();
    _downloadsInFlight[language.code] = operation;
    try {
      return await operation;
    } finally {
      if (identical(_downloadsInFlight[language.code], operation)) {
        _downloadsInFlight.remove(language.code);
      }
    }
  }

  @override
  Future<List<TranslationModelStatus>> downloadModels(
    Iterable<TranslationLanguage> languages, {
    required bool wifiOnly,
  }) async {
    final unique = _uniqueSupported(languages);
    for (final language in unique) {
      late final bool downloaded;
      try {
        downloaded = await _downloadOne(language, wifiOnly);
      } catch (_) {
        await _check(language);
        rethrow;
      }
      if (!downloaded) {
        await _check(language);
        throw TranslationFailure(
          'Could not download the ${language.name} language model. Try again.',
        );
      }
      await _check(language);
    }
    return getModelStatuses(unique);
  }

  @override
  Future<String> translate({
    required TranslationLanguage source,
    required TranslationLanguage target,
    required String text,
  }) async {
    if (source.code == target.code) {
      throw const TranslationFailure('Choose two different languages.');
    }
    final statuses = await getModelStatuses([source, target]);
    final missing = statuses.where((status) => !status.isDownloaded).toList();
    if (missing.isNotEmpty) {
      throw TranslationFailure(
        'Download ${missing.map((status) => status.language.name).join(' and ')} model${missing.length == 1 ? '' : 's'} first.',
      );
    }
    return mlKit.translate(
      sourceCode: source.code,
      targetCode: target.code,
      text: text,
    );
  }
}
