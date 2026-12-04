import 'package:depi_final_project/presentation/widgets/translation/speaker_language_pair_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_styles.dart';
import '../settings_widgets/offline_packs_tile.dart';
import '../settings_widgets/settings_group.dart';
import '../settings_widgets/settings_section_card.dart';
import '../settings_widgets/settings_tile.dart';
import '../../../features/translation/presentation/cubit/translation_models_cubit.dart';
import '../../../features/translation/presentation/cubit/translation_preferences_cubit.dart';
import '../../../features/translation/presentation/state/translation_models_state.dart';
import '../../../features/translation/presentation/state/translation_preferences_state.dart';
import '../../../features/translation/domain/entities/translation_language.dart';
import '../../../features/translation/domain/entities/translation_model_status.dart';

/// Shows saved language choices, downloaded models, and the Wi-Fi download rule.
class TranslationSettingsSection extends StatefulWidget {
  final Future<List<TranslationModelStatus>> Function() getManagedModelStatuses;

  const TranslationSettingsSection({
    super.key,
    required this.getManagedModelStatuses,
  });

  @override
  State<TranslationSettingsSection> createState() =>
      _TranslationSettingsSectionState();
}

/// Loads and refreshes the model list displayed in translation settings.
class _TranslationSettingsSectionState
    extends State<TranslationSettingsSection> {
  static const _languages = TranslationLanguage.supported;
  late Future<List<String>> _downloadedPacks;

  @override
  void initState() {
    super.initState();
    _downloadedPacks = _loadDownloadedPacks();
  }

  /// Loads downloaded model names for the offline packs tile.
  Future<List<String>> _loadDownloadedPacks() async {
    final statuses = await widget.getManagedModelStatuses();
    return statuses
        .where((status) => status.isDownloaded)
        .map((status) => status.language.name)
        .toList(growable: false);
  }

  /// Requests a fresh model list after the user opens offline pack management.
  void _refreshDownloadedPacks() {
    setState(() => _downloadedPacks = _loadDownloadedPacks());
  }

  @override
  Widget build(BuildContext context) => SettingsSectionCard(
    icon: Icons.translate,
    title: 'Translation Preferences',
    children: [
      Text('Default Language Pair', style: AppStyles.blackInterSemiBoldBlack14),
      const SizedBox(height: 8),
      BlocBuilder<TranslationPreferencesCubit, TranslationPreferencesState>(
        buildWhen: (previous, current) =>
            previous.source != current.source ||
            previous.target != current.target,
        builder: (context, state) => SpeakerLanguagePairSelector(
          source: state.source,
          target: state.target,
          languages: _languages,
          onSourceChanged: context
              .read<TranslationPreferencesCubit>()
              .selectSourceLanguage,
          onTargetChanged: context
              .read<TranslationPreferencesCubit>()
              .selectTargetLanguage,
          onSwap: context.read<TranslationPreferencesCubit>().swapLanguages,
          sourceSpeakerLabel: 'SOURCE',
          targetSpeakerLabel: 'TARGET',
          speakerLabelColor: AppColors.darkGrey,
          showSpeakerLabelPill: false,
          sourceCardBackgroundColor: AppColors.lavenderBg,
          targetCardBackgroundColor: AppColors.lavenderBg,
          swapButtonBackgroundColor: AppColors.lavenderBg,
          swapButtonIconColor: AppColors.darkBlue,
        ),
      ),
      const SizedBox(height: 16),
      BlocBuilder<TranslationModelsCubit, TranslationModelsState>(
        buildWhen: (previous, current) => previous.statuses != current.statuses,
        builder: (context, state) => FutureBuilder<List<String>>(
          future: _downloadedPacks,
          builder: (context, snapshot) {
            final packs = <String>{
              ...?snapshot.data,
              ...state.statuses
                  .where((status) => status.isDownloaded)
                  .map((status) => status.language.name),
            }.toList(growable: false);
            return OfflinePacksTile(
              packs: packs,
              onManage: _refreshDownloadedPacks,
              isLoading: snapshot.connectionState == ConnectionState.waiting,
              hasError: snapshot.hasError,
            );
          },
        ),
      ),
      const SizedBox(height: 8),
      BlocBuilder<TranslationPreferencesCubit, TranslationPreferencesState>(
        buildWhen: (previous, current) => previous.wifiOnly != current.wifiOnly,
        builder: (context, state) => SettingsGroup(
          children: [
            SettingsTile(
              icon: Icons.wifi_outlined,
              title: 'Wi-Fi only downloads',
              subtitle: 'Use Wi-Fi for first-time language model downloads',
              onTap: () => context
                  .read<TranslationPreferencesCubit>()
                  .setWifiOnly(!state.wifiOnly),
              trailing: Switch.adaptive(
                value: state.wifiOnly,
                onChanged: context
                    .read<TranslationPreferencesCubit>()
                    .setWifiOnly,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
