import 'dart:io';

import 'package:depi_final_project/features/translation/data/datasources/mlkit_translation_datasource.dart';
import 'package:depi_final_project/features/translation/domain/entities/translation_language.dart';
import 'package:depi_final_project/features/translation/presentation/state/translation_state.dart';
import 'package:depi_final_project/features/translation/translation_feature_dependencies.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

class _FakeMlKitClient implements MlKitTranslationClient {
  final Set<String> downloadedCodes;
  final List<String> events = [];
  int failedDownloads = 0;

  _FakeMlKitClient({Set<String>? downloadedCodes})
    : downloadedCodes = downloadedCodes ?? {'en', 'ar'};

  @override
  Future<bool> isModelDownloaded(String languageCode) async {
    events.add('check:$languageCode');
    return downloadedCodes.contains(languageCode);
  }

  @override
  Future<bool> downloadModel(
    String languageCode, {
    required bool wifiOnly,
  }) async {
    events.add('download:$languageCode');
    if (failedDownloads > 0) {
      failedDownloads--;
      return false;
    }
    downloadedCodes.add(languageCode);
    return true;
  }

  @override
  Future<String> translate({
    required String sourceCode,
    required String targetCode,
    required String text,
  }) async {
    events.add('translate:$sourceCode:$targetCode:$text');
    return 'translated:$text';
  }
}

void main() {
  late Directory hiveDirectory;
  late Box<dynamic> preferencesBox;
  late Box<dynamic> modelMetadataBox;
  late _FakeMlKitClient mlKitClient;
  late TranslationFeatureDependencies dependencies;

  setUp(() async {
    hiveDirectory = await Directory.systemTemp.createTemp('wordly-test-');
    Hive.init(hiveDirectory.path);
    preferencesBox = await Hive.openBox<dynamic>('translation_preferences');
    modelMetadataBox = await Hive.openBox<dynamic>(
      'translation_model_metadata',
    );
    mlKitClient = _FakeMlKitClient();
    dependencies = TranslationFeatureDependencies(
      preferencesBox: preferencesBox,
      modelMetadataBox: modelMetadataBox,
      mlKitClient: mlKitClient,
    );
  });

  tearDown(() async {
    await Hive.close();
    await hiveDirectory.delete(recursive: true);
  });

  test(
    'user text reaches translation and the result reaches Cubit state',
    () async {
      final cubit = dependencies.createCubit();
      await cubit.initialize();
      cubit.onInputChanged('Hello, world');

      await cubit.translateText();

      expect(cubit.state.phase, TranslationPhase.success);
      expect(cubit.state.translatedText, 'translated:Hello, world');
      expect(mlKitClient.events, contains('translate:en:ar:Hello, world'));
      expect(
        mlKitClient.events.indexOf('translate:en:ar:Hello, world'),
        greaterThan(mlKitClient.events.lastIndexOf('check:ar')),
      );
      await cubit.close();
    },
  );

  test('failed model download is retryable and success is rechecked', () async {
    mlKitClient.downloadedCodes.clear();
    mlKitClient.failedDownloads = 1;
    final cubit = dependencies.createCubit();
    await cubit.initialize();
    expect(cubit.state.phase, TranslationPhase.modelsMissing);

    await cubit.downloadMissingModels();
    expect(cubit.state.phase, TranslationPhase.error);
    expect(cubit.state.missingModels, isNotEmpty);

    final retryStart = mlKitClient.events.length;
    await cubit.downloadMissingModels();

    expect(cubit.state.phase, TranslationPhase.ready);
    expect(cubit.state.missingModels, isEmpty);
    final retryEvents = mlKitClient.events.skip(retryStart).toList();
    final downloadIndex = retryEvents.indexOf('download:en');
    expect(downloadIndex, greaterThanOrEqualTo(0));
    expect(retryEvents.skip(downloadIndex + 1), contains('check:en'));
    expect(retryEvents.skip(downloadIndex + 1), contains('check:ar'));
    await cubit.close();
  });

  test(
    'preference writes leave the latest language selection in Hive',
    () async {
      final cubit = dependencies.createCubit();
      await cubit.initialize();

      cubit.selectLanguagePair(
        source: TranslationLanguage.fromCode('fr')!,
        target: TranslationLanguage.fromCode('de')!,
      );
      cubit.selectLanguagePair(
        source: TranslationLanguage.fromCode('es')!,
        target: TranslationLanguage.fromCode('ru')!,
      );

      await Future<void>.delayed(const Duration(milliseconds: 50));
      final stored = preferencesBox.get('preferences') as Map;
      expect(stored['sourceCode'], 'es');
      expect(stored['targetCode'], 'ru');
      await cubit.close();
    },
  );

  test(
    'preference loading does not overwrite changes made during startup',
    () async {
      final cubit = dependencies.createCubit();
      final initialization = cubit.initialize();
      cubit.selectLanguagePair(
        source: TranslationLanguage.fromCode('fr')!,
        target: TranslationLanguage.fromCode('de')!,
      );
      cubit.setWifiOnly(false);

      await initialization;
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(cubit.state.source.code, 'fr');
      expect(cubit.state.target.code, 'de');
      expect(cubit.state.wifiOnly, isFalse);
      final stored = preferencesBox.get('preferences') as Map;
      expect(stored['sourceCode'], 'fr');
      expect(stored['targetCode'], 'de');
      expect(stored['wifiOnly'], isFalse);
      await cubit.close();
    },
  );
}
