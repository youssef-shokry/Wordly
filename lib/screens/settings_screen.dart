import 'package:depi_final_project/models/language.dart'; // Models the source, target, and interface languages.
import 'package:depi_final_project/features/translation/translation_feature_dependencies.dart';
import 'package:depi_final_project/presentation/utils/app_assets.dart'; // Supplies the profile image asset path.
import 'package:depi_final_project/presentation/utils/app_colors.dart'; // Supplies screen and selector colors.
import 'package:depi_final_project/presentation/utils/app_languages.dart'; // Supplies supported language values.
import 'package:depi_final_project/presentation/utils/app_styles.dart'; // Supplies the settings screen text style.
import 'package:depi_final_project/presentation/widgets/settings_widgets/full_width_icon_outlined_button.dart'; // Supplies the account action button.
import 'package:depi_final_project/presentation/widgets/settings_widgets/language_dropdown.dart'; // Supplies the interface-language menu.
import 'package:depi_final_project/presentation/widgets/translation_widgets/speaker_language_pair_selector.dart'; // Reuses the speaker-card language selector in Settings.
import 'package:depi_final_project/presentation/widgets/settings_widgets/offline_packs_tile.dart'; // Displays the user's offline language packs.
import 'package:depi_final_project/presentation/widgets/settings_widgets/settings_group.dart'; // Groups related settings rows.
import 'package:depi_final_project/presentation/widgets/settings_widgets/settings_section_card.dart'; // Provides each settings section container.
import 'package:depi_final_project/presentation/widgets/settings_widgets/settings_tile.dart'; // Provides reusable account setting rows.
import 'package:depi_final_project/presentation/widgets/settings_widgets/user_info_card.dart'; // Displays the account profile summary.
import 'package:flutter/material.dart'; // Supplies Flutter state, layout, and Material widgets.
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:depi_final_project/features/translation/presentation/cubit/translation_cubit.dart';
import 'package:depi_final_project/features/translation/presentation/state/translation_state.dart';
import 'package:depi_final_project/features/translation/domain/entities/translation_language.dart';

class SettingsScreen extends StatefulWidget {
  // Declares the interactive settings page.
  final TranslationFeatureDependencies translationDependencies;
  const SettingsScreen({super.key, required this.translationDependencies});

  @override // Implements the required StatefulWidget state factory.
  State<SettingsScreen> createState() => _SettingsScreenState(); // Creates state for user settings selections.
} // Ends the settings screen widget.

class _SettingsScreenState extends State<SettingsScreen> {
  // Holds selected languages and offline-pack UI state.
  Language _interfaceLanguage =
      AppLanguages.english; // Sets English as the initial interface language.
  static final _translationLanguages = TranslationLanguage.supported
      .map(
        (language) => Language(
          code: language.code.toUpperCase(),
          name: language.name,
          nativeName: language.nativeName,
        ),
      )
      .toList(growable: false);

  late Future<List<String>> _downloadedPacks;

  @override
  void initState() {
    super.initState();
    _downloadedPacks = _loadDownloadedPacks();
  }

  Future<List<String>> _loadDownloadedPacks() async {
    final statuses = await widget.translationDependencies
        .getManagedModelStatuses();
    return statuses
        .where((status) => status.isDownloaded)
        .map((status) => status.language.name)
        .toList(growable: false);
  }

  void _refreshDownloadedPacks() {
    setState(() => _downloadedPacks = _loadDownloadedPacks());
  }

  @override // Implements the required State build method.
  Widget build(BuildContext context) {
    // Builds the settings page from reusable sections.

    return Scaffold(
      // Provides the page background and body region.
      backgroundColor:
          AppColors.lightBg, // Uses the app's light settings background.
      body: SingleChildScrollView(
        // Allows the settings sections to scroll on smaller screens.
        padding: const EdgeInsets.all(
          16,
        ), // Adds consistent space around the settings content.
        child: Column(
          // Stacks the settings sections vertically.
          children: [
            // Starts the page's section list.
            SettingsSectionCard(
              // Builds the account settings section.
              icon: Icons.person_outline, // Shows the account icon in the section heading.
              title: 'Account', // Labels this section as account settings.
              children: [
                // Starts the account section contents.
                const UserInfoCard(
                  // Displays the current user's profile summary.
                  name: 'Elena Vance', // Supplies the mock account name.
                  email: 'elena.vance@example.com', // Supplies the mock account email.
                  assetPath: AppAssets
                      .profile, // Uses the registered profile image asset.
                ), // Ends the profile summary card.
                const SizedBox(
                  height: 12,
                ), // Separates the profile card from account actions.
                SettingsGroup(
                  // Groups editable account actions together.
                  children: [
                    // Starts the account action rows.
                    SettingsTile(
                      // Builds the edit-profile action row.
                      icon: Icons.badge_outlined, // Shows an identity icon for editing profile details.
                      title: 'Edit Profile', // Labels the profile-edit action.
                      subtitle: 'Personal details, avatar, display name', // Describes what the action edits.
                      onTap: () {
                        // Receives taps on the edit-profile action.
                        // TODO: navigate to the Edit Profile screen.
                      }, // Ends the edit-profile tap handler.
                    ), // Ends the edit-profile row.
                    SettingsTile(
                      // Builds the password-change action row.
                      icon: Icons.lock_reset, // Shows a lock icon for password settings.
                      title: 'Change Password', // Labels the password-change action.
                      onTap: () {
                        // Receives taps on the password-change action.
                        // TODO: navigate to the Change Password screen.
                      }, // Ends the password-change tap handler.
                    ), // Ends the password-change row.
                  ], // Ends the account action rows.
                ), // Ends the account action group.
                const SizedBox(
                  height: 12,
                ), // Separates account rows from the logout button.
                FullWidthIconOutlinedButton(
                  // Builds the full-width logout action.
                  icon: Icons.logout, // Shows the logout icon.
                  label: 'Log Out', // Labels the logout action.
                  onPressed: () {
                    // Receives taps on the logout action.
                    // TODO: log out and navigate to the login screen.
                  }, // Ends the logout tap handler.
                ), // Ends the logout button.
              ], // Ends the account section contents.
            ), // Ends the account section.
            const SizedBox(
              height: 16,
            ), // Separates the account and translation sections.
            SettingsSectionCard(
              // Builds the translation preferences section.
              icon: Icons.translate, // Shows a translation icon in the section heading.
              title: 'Translation Preferences', // Labels the language settings section.
              children: [
                // Starts the translation preferences contents.
                Text(
                  // Introduces the default language-pair control.
                  'Default Language Pair', // Labels the pair as the app's default.
                  style: AppStyles.blackInterSemiBoldBlack14, // Applies the standard settings heading style.
                ), // Ends the heading text.
                const SizedBox(
                  height: 8,
                ), // Separates the heading from its selector.
                BlocBuilder<TranslationCubit, TranslationState>(
                  buildWhen: (previous, current) =>
                      previous.source != current.source ||
                      previous.target != current.target,
                  builder: (context, state) => SpeakerLanguagePairSelector(
                    source: state.source.toAppLanguage(),
                    target: state.target.toAppLanguage(),
                    languages: _translationLanguages,
                    onSourceChanged: (language) =>
                        context.read<TranslationCubit>().selectSourceLanguage(
                          TranslationLanguage.fromCode(
                            language.code.toLowerCase(),
                          )!,
                        ),
                    onTargetChanged: (language) =>
                        context.read<TranslationCubit>().selectTargetLanguage(
                          TranslationLanguage.fromCode(
                            language.code.toLowerCase(),
                          )!,
                        ),
                    onSwap: context.read<TranslationCubit>().swapLanguages,
                    sourceSpeakerLabel:
                        'SOURCE', // Shows the source role in uppercase.
                    targetSpeakerLabel:
                        'TARGET', // Shows the target role in uppercase.
                    speakerLabelColor: AppColors.darkGrey, // Uses the requested gray for both role labels.
                    showSpeakerLabelPill:
                        false, // Renders the role labels as plain text.
                    sourceCardBackgroundColor: AppColors.lavenderBg, // Gives the source card the settings lavender fill.
                    targetCardBackgroundColor: AppColors.lavenderBg, // Gives the target card the same lavender fill.
                    swapButtonBackgroundColor: AppColors.lavenderBg, // Matches the swap button fill to both cards.
                    swapButtonIconColor: AppColors.darkBlue, // Keeps the switch arrows visible on lavender.
                  ),
                ), // Ends the settings language selector.
                const SizedBox(
                  height: 16,
                ), // Separates language choices from offline pack status.
                BlocBuilder<TranslationCubit, TranslationState>(
                  buildWhen: (previous, current) =>
                      previous.modelStatuses != current.modelStatuses,
                  builder: (context, state) => FutureBuilder<List<String>>(
                    future: _downloadedPacks,
                    builder: (context, snapshot) {
                      final packs = <String>{
                        ...?snapshot.data,
                        ...state.modelStatuses
                            .where((status) => status.isDownloaded)
                            .map((status) => status.language.name),
                      }.toList(growable: false);
                      return OfflinePacksTile(
                        packs: packs,
                        onManage: _refreshDownloadedPacks,
                        isLoading:
                            snapshot.connectionState == ConnectionState.waiting,
                        hasError: snapshot.hasError,
                      );
                    },
                  ),
                ), // Ends the offline-pack tile.
                const SizedBox(height: 8),
                BlocBuilder<TranslationCubit, TranslationState>(
                  buildWhen: (previous, current) =>
                      previous.wifiOnly != current.wifiOnly,
                  builder: (context, state) => SettingsGroup(
                    children: [
                      SettingsTile(
                        icon: Icons.wifi_outlined,
                        title: 'Wi-Fi only downloads',
                        subtitle:
                            'Use Wi-Fi for first-time language model downloads',
                        onTap: () => context
                            .read<TranslationCubit>()
                            .setWifiOnly(!state.wifiOnly),
                        trailing: Switch.adaptive(
                          value: state.wifiOnly,
                          onChanged: context
                              .read<TranslationCubit>()
                              .setWifiOnly,
                        ),
                      ),
                    ],
                  ),
                ),
              ], // Ends the translation preference contents.
            ), // Ends the translation preferences section.
            const SizedBox(
              height: 16,
            ), // Separates translation settings from interface language.
            SettingsSectionCard(
              // Builds the interface-language section.
              icon: Icons
                  .language, // Shows a language icon in the section heading.
              title: 'Interface Language', // Labels the interface-language section.
              children: [
                // Starts the interface-language controls.
                LanguageDropdown(
                  // Builds the selector for the app's interface language.
                  language: _interfaceLanguage, // Shows the current interface-language selection.
                  languages: AppLanguages.supportedLanguages, // Supplies all supported interface choices.
                  showBadge: false, // Hides translation badges for this settings control.
                  onChanged:
                      (value) => // Handles choosing a new interface language.
                      setState(
                        () => _interfaceLanguage = value,
                      ), // Saves the selection and refreshes the UI.
                ), // Ends the interface language selector.
              ], // Ends the interface-language controls.
            ), // Ends the interface-language section.
          ], // Ends the settings page sections.
        ), // Ends the vertical section layout.
      ), // Ends the scrollable settings body.
    ); // Ends the settings page scaffold.
  } // Ends the settings screen build method.
} // Ends the settings screen state class.

extension on TranslationLanguage {
  Language toAppLanguage() =>
      Language(code: code.toUpperCase(), name: name, nativeName: nativeName);
}
