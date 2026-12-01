import 'package:hive_ce/hive.dart';

import '../../domain/entities/translation_language.dart';
import '../../domain/entities/translation_model_status.dart';
import '../../domain/entities/translation_preferences.dart';

class HiveTranslationDataSource {
  static const preferencesKey = 'preferences';
  final Box<dynamic> preferencesBox;
  final Box<dynamic> modelMetadataBox;

  const HiveTranslationDataSource({
    required this.preferencesBox,
    required this.modelMetadataBox,
  });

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

  Future<void> savePreferences(TranslationPreferences preferences) async {
    await preferencesBox.put(preferencesKey, {
      'sourceCode': preferences.source.code,
      'targetCode': preferences.target.code,
      'wifiOnly': preferences.wifiOnly,
    });
  }

  DateTime? cachedDownloadedAt(String code) {
    final raw = modelMetadataBox.get(code);
    final value = raw is Map ? raw['lastDownloadedAt'] : null;
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value, isUtc: true);
    }
    return null;
  }

  List<String> get managedModelCodes => modelMetadataBox.keys
      .map((key) => key.toString())
      .where((code) => TranslationLanguage.fromCode(code) != null)
      .toList(growable: false);

  Future<void> saveModelStatus(TranslationModelStatus status) async {
    await modelMetadataBox.put(status.language.code, {
      'languageCode': status.language.code,
      'lastKnownDownloadedStatus': status.isDownloaded,
      'lastCheckedAt': status.checkedAt.millisecondsSinceEpoch,
      'lastDownloadedAt': status.downloadedAt?.millisecondsSinceEpoch,
    });
  }
}
