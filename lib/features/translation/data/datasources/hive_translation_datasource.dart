import 'package:hive_ce/hive.dart';

import '../../domain/entities/translation_language.dart';
import '../../domain/entities/translation_model_status.dart';
import '../../domain/entities/translation_preferences.dart';

/// Reads and writes saved language preferences and translation model metadata.
class HiveTranslationDataSource {
  static const preferencesKey = 'preferences';
  final Box<dynamic> preferencesBox;
  final Box<dynamic> modelMetadataBox;
  Future<void> _preferenceWriteQueue = Future<void>.value();

  HiveTranslationDataSource({
    required this.preferencesBox,
    required this.modelMetadataBox,
  });

  /// Loads saved preferences, falling back to defaults when data is invalid.
  Future<TranslationPreferences> getPreferences() async {
    final raw = preferencesBox.get(preferencesKey);
    if (raw is! Map) return TranslationPreferences.defaults;
    final source = TranslationLanguage.fromCode(
      raw['sourceCode']?.toString() ?? '',
    );
    final target = TranslationLanguage.fromCode(
      raw['targetCode']?.toString() ?? '',
    );
    if (source == null || target == null || source.code == target.code) {
      return TranslationPreferences.defaults;
    }
    return TranslationPreferences(
      source: source,
      target: target,
      wifiOnly: raw['wifiOnly'] is bool ? raw['wifiOnly'] as bool : true,
    );
  }

  /// Queues preference writes so rapid changes are persisted in order.
  Future<void> savePreferences(TranslationPreferences preferences) {
    final values = {
      'sourceCode': preferences.source.code,
      'targetCode': preferences.target.code,
      'wifiOnly': preferences.wifiOnly,
    };
    _preferenceWriteQueue = _preferenceWriteQueue
        .catchError((_) {})
        .then((_) => preferencesBox.put(preferencesKey, values));
    return _preferenceWriteQueue;
  }

  /// Returns when a model was last downloaded, if metadata is available.
  DateTime? cachedDownloadedAt(String code) {
    final raw = modelMetadataBox.get(code);
    final value = raw is Map ? raw['lastDownloadedAt'] : null;
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value, isUtc: true);
    }
    return null;
  }

  /// Lists supported languages whose model metadata is tracked locally.
  List<String> get managedModelCodes => modelMetadataBox.keys
      .map((key) => key.toString())
      .where((code) => TranslationLanguage.fromCode(code) != null)
      .toList(growable: false);

  /// Saves the latest check and download timestamps for a language model.
  Future<void> saveModelStatus(TranslationModelStatus status) async {
    await modelMetadataBox.put(status.language.code, {
      'languageCode': status.language.code,
      'lastKnownDownloadedStatus': status.isDownloaded,
      'lastCheckedAt': status.checkedAt.millisecondsSinceEpoch,
      'lastDownloadedAt': status.downloadedAt?.millisecondsSinceEpoch,
    });
  }
}
