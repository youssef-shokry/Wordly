import '../../domain/entities/translation_language.dart';
import '../../domain/entities/translation_model_status.dart';
import '../../domain/repositories/translation_model_repository.dart';
import '../../domain/usecases/translation_use_cases.dart';
import '../datasources/hive_translation_datasource.dart';
import '../datasources/mlkit_translation_datasource.dart';

/// Coordinates model checks, download deduplication, and Hive status metadata.
class TranslationModelRepositoryImpl implements TranslationModelRepository {
  final MlKitTranslationDataSource mlKit;
  final HiveTranslationDataSource metadata;
  final Map<String, Future<bool>> _downloads = {};

  TranslationModelRepositoryImpl({required this.mlKit, required this.metadata});

  /// Validates model requests and removes duplicate languages.
  List<TranslationLanguage> _supportedUnique(
    Iterable<TranslationLanguage> languages,
  ) {
    final seen = <String>{};
    return languages
        .where((language) {
          if (TranslationLanguage.fromCode(language.code) == null) {
            throw const TranslationFailure(
              'The selected language is not supported.',
            );
          }
          return seen.add(language.code);
        })
        .toList(growable: false);
  }

  /// Checks one model and saves its latest status and timestamps.
  Future<TranslationModelStatus> _status(TranslationLanguage language) async {
    final downloaded = await mlKit.isModelDownloaded(language.code);
    final checkedAt = DateTime.now();
    final status = TranslationModelStatus(
      language: language,
      isDownloaded: downloaded,
      checkedAt: checkedAt,
      downloadedAt: downloaded
          ? metadata.cachedDownloadedAt(language.code) ?? checkedAt
          : null,
    );
    await metadata.saveModelStatus(status);
    return status;
  }

  /// Checks the requested languages and returns their current model statuses.
  @override
  Future<List<TranslationModelStatus>> getStatuses(
    Iterable<TranslationLanguage> languages,
  ) => Future.wait(_supportedUnique(languages).map(_status));

  /// Refreshes statuses for languages already tracked in local metadata.
  @override
  Future<List<TranslationModelStatus>> getManagedStatuses() {
    final languages = metadata.managedModelCodes
        .map(TranslationLanguage.fromCode)
        .whereType<TranslationLanguage>();
    return getStatuses(languages);
  }

  /// Reuses an in-flight download instead of starting a duplicate request.
  Future<bool> _downloadOne(TranslationLanguage language, bool wifiOnly) {
    final existing = _downloads[language.code];
    if (existing != null) return existing;
    final download = _download(language, wifiOnly);
    _downloads[language.code] = download;
    return download.whenComplete(() {
      if (identical(_downloads[language.code], download)) {
        _downloads.remove(language.code);
      }
    });
  }

  /// Downloads one model and maps plugin errors to a translation failure.
  Future<bool> _download(TranslationLanguage language, bool wifiOnly) async {
    try {
      if (await mlKit.isModelDownloaded(language.code)) return true;
      final succeeded = await mlKit.downloadModel(
        language.code,
        wifiOnly: wifiOnly,
      );
      return succeeded;
    } catch (_) {
      throw TranslationFailure(
        'Could not download the ${language.name} language model. Check your connection and retry.',
      );
    }
  }

  /// Downloads each unique model in order, then returns their refreshed status.
  @override
  Future<List<TranslationModelStatus>> download(
    Iterable<TranslationLanguage> languages, {
    required bool wifiOnly,
  }) async {
    final unique = _supportedUnique(languages);
    for (final language in unique) {
      final succeeded = await _downloadOne(language, wifiOnly);
      if (!succeeded) {
        throw TranslationFailure(
          'Could not download the ${language.name} language model. Try again.',
        );
      }
    }
    return getStatuses(unique);
  }
}
