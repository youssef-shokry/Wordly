import 'package:depi_final_project/models/language.dart'; // Models the source, target, and interface languages.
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
import 'package:depi_final_project/screens/edit_profile_screen.dart'; // Opens the edit-profile page.
import 'package:depi_final_project/services/auth_service.dart'; // Supplies the signed-in user and logout.
import 'package:firebase_auth/firebase_auth.dart'; // Supplies the User type.
import 'package:flutter/material.dart'; // Supplies Flutter state, layout, and Material widgets.

class SettingsScreen extends StatefulWidget { // Declares the interactive settings page.
  const SettingsScreen({super.key}); // Allows callers to create this screen as a const widget.

  @override // Implements the required StatefulWidget state factory.
  State<SettingsScreen> createState() => _SettingsScreenState(); // Creates state for user settings selections.
} // Ends the settings screen widget.

class _SettingsScreenState extends State<SettingsScreen> { // Holds selected languages and offline-pack UI state.
  /// Packs the user can download (every language except English),
  /// and the size of each one (MB).
  static final List<String> _availablePacks = AppLanguages.supportedLanguages // Starts from every language the app supports.
      .where((l) => l.code != AppLanguages.english.code) // Excludes English because its pack is built in.
      .map((l) => l.name) // Converts each remaining language to its display name.
      .toList(); // Stores the downloadable names in a list.
  static const int _packSizeMb = 42; // Defines the estimated storage size of each pack.

  Language _source = AppLanguages.english; // Sets English as the initial default source language.
  Language _target = AppLanguages.arabic; // Sets Arabic as the initial default target language.
  Language _interfaceLanguage = AppLanguages.english; // Sets English as the initial interface language.

  final Set<String> _downloadedPacks = {'Arabic', 'Spanish', 'German'}; // Tracks which packs currently appear downloaded.


  /// Sends a password reset link to the signed-in user's email.
  Future<void> _sendPasswordReset() async {
    final email = AuthService.instance.currentUser?.email;
    if (email == null) return;
    final messenger = ScaffoldMessenger.of(context);
    String message = 'Password reset link sent to $email';
    try {
      await AuthService.instance.sendPasswordReset(email);
    } on AuthException catch (e) {
      message = e.message;
    }
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _onSourceChanged(Language value) { // Handles the source-language selector callback.
    setState(() { // Rebuilds the screen after changing language state.
      if (value.code == _target.code) _target = _source; // Avoids using the same language on both sides.
      _source = value; // Saves the selected source language.
    }); // Ends the state update.
  } // Ends the source-language handler.

  void _onTargetChanged(Language value) { // Handles the target-language selector callback.
    setState(() { // Rebuilds the screen after changing language state.
      if (value.code == _source.code) _source = _target; // Avoids using the same language on both sides.
      _target = value; // Saves the selected target language.
    }); // Ends the state update.
  } // Ends the target-language handler.

  void _swapLanguages() { // Handles tapping the language-pair swap control.
    setState(() { // Rebuilds both language cards after swapping.
      final temp = _source; // Saves the source value before replacing it.
      _source = _target; // Moves the target language into the source slot.
      _target = temp; // Moves the saved source language into the target slot.
    }); // Ends the swap state update.
  } // Ends the language-pair swap handler.

  @override // Implements the required State build method.
  Widget build(BuildContext context) { // Builds the settings page from reusable sections.

    final packs = _availablePacks.where(_downloadedPacks.contains).toList(); // Selects the packs currently marked downloaded.

    return Scaffold( // Provides the page background and body region.
      backgroundColor: AppColors.lightBg, // Uses the app's light settings background.
      body: SingleChildScrollView( // Allows the settings sections to scroll on smaller screens.
        padding: const EdgeInsets.all(16), // Adds consistent space around the settings content.
        child: Column( // Stacks the settings sections vertically.
          children: [ // Starts the page's section list.
            SettingsSectionCard( // Builds the account settings section.
              icon: Icons.person_outline, // Shows the account icon in the section heading.
              title: 'Account', // Labels this section as account settings.
              children: [ // Starts the account section contents.
                StreamBuilder<User?>( // Rebuilds when the signed-in user changes.
                  stream: AuthService.instance.userChanges, // Emits on sign in/out and profile updates.
                  initialData: AuthService.instance.currentUser, // Avoids a blank first frame.
                  builder: (context, snapshot) => UserInfoCard( // Displays the current user's profile summary.
                    name: AuthService.nameOf(snapshot.data), // Real account name.
                    email: snapshot.data?.email ?? '', // Real account email.
                  ), // Ends the profile summary card.
                ),
                const SizedBox(height: 12), // Separates the profile card from account actions.
                SettingsGroup( // Groups editable account actions together.
                  children: [ // Starts the account action rows.
                    SettingsTile( // Builds the edit-profile action row.
                      icon: Icons.badge_outlined, // Shows an identity icon for editing profile details.
                      title: 'Edit Profile', // Labels the profile-edit action.
                      subtitle: 'Personal details, avatar, display name', // Describes what the action edits.
                      onTap: () => Navigator.of(context).push( // Opens the edit-profile page.
                        MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                      ), // Ends the edit-profile tap handler.
                    ), // Ends the edit-profile row.
                    SettingsTile( // Builds the password-change action row.
                      icon: Icons.lock_reset, // Shows a lock icon for password settings.
                      title: 'Change Password', // Labels the password-change action.
                      onTap: _sendPasswordReset, // Emails a password reset link.
                    ), // Ends the password-change row.
                  ], // Ends the account action rows.
                ), // Ends the account action group.
                const SizedBox(height: 12), // Separates account rows from the logout button.
                FullWidthIconOutlinedButton( // Builds the full-width logout action.
                  icon: Icons.logout, // Shows the logout icon.
                  label: 'Log Out', // Labels the logout action.
                  onPressed: () => AuthService.instance.signOut(), // Signs out; main.dart then shows the login screen.
                ), // Ends the logout button.
              ], // Ends the account section contents.
            ), // Ends the account section.
            const SizedBox(height: 16), // Separates the account and translation sections.
            SettingsSectionCard( // Builds the translation preferences section.
              icon: Icons.translate, // Shows a translation icon in the section heading.
              title: 'Translation Preferences', // Labels the language settings section.
              children: [ // Starts the translation preferences contents.
                Text( // Introduces the default language-pair control.
                  'Default Language Pair', // Labels the pair as the app's default.
                  style: AppStyles.blackInterSemiBoldBlack14, // Applies the standard settings heading style.
                ), // Ends the heading text.
                const SizedBox(height: 8), // Separates the heading from its selector.
                SpeakerLanguagePairSelector( // Uses the reusable speaker-card selector for default languages.
                  source: _source, // Passes the current default source language.
                  target: _target, // Passes the current default target language.
                  languages: AppLanguages.supportedLanguages, // Supplies every supported language option.
                  onSourceChanged: _onSourceChanged, // Updates the source language when selected.
                  onTargetChanged: _onTargetChanged, // Updates the target language when selected.
                  onSwap: _swapLanguages, // Swaps the selected language pair.
                  sourceSpeakerLabel: 'SOURCE', // Shows the source role in uppercase.
                  targetSpeakerLabel: 'TARGET', // Shows the target role in uppercase.
                  speakerLabelColor: AppColors.darkGrey, // Uses the requested gray for both role labels.
                  showSpeakerLabelPill: false, // Renders the role labels as plain text.
                  sourceCardBackgroundColor: AppColors.lavenderBg, // Gives the source card the settings lavender fill.
                  targetCardBackgroundColor: AppColors.lavenderBg, // Gives the target card the same lavender fill.
                  swapButtonBackgroundColor: AppColors.lavenderBg, // Matches the swap button fill to both cards.
                  swapButtonIconColor: AppColors.darkBlue, // Keeps the switch arrows visible on lavender.
                ), // Ends the settings language selector.
                const SizedBox(height: 16), // Separates language choices from offline pack status.
                OfflinePacksTile( // Displays downloaded language pack information.
                  packs: packs, // Passes the pack names currently marked downloaded.
                  sizeInMb: packs.length * _packSizeMb, // Calculates the displayed total pack size.
                  onManage: () { // Receives taps on the pack-management action.
                    // TODO: navigate to the Offline Packs screen.
                  }, // Ends the pack-management tap handler.
                ), // Ends the offline-pack tile.
              ], // Ends the translation preference contents.
            ), // Ends the translation preferences section.
            const SizedBox(height: 16), // Separates translation settings from interface language.
            SettingsSectionCard( // Builds the interface-language section.
              icon: Icons.language, // Shows a language icon in the section heading.
              title: 'Interface Language', // Labels the interface-language section.
              children: [ // Starts the interface-language controls.
                LanguageDropdown( // Builds the selector for the app's interface language.
                  language: _interfaceLanguage, // Shows the current interface-language selection.
                  languages: AppLanguages.supportedLanguages, // Supplies all supported interface choices.
                  showBadge: false, // Hides translation badges for this settings control.
                  onChanged: (value) => // Handles choosing a new interface language.
                      setState(() => _interfaceLanguage = value), // Saves the selection and refreshes the UI.
                ), // Ends the interface language selector.
              ], // Ends the interface-language controls.
            ), // Ends the interface-language section.
          ], // Ends the settings page sections.
        ), // Ends the vertical section layout.
      ), // Ends the scrollable settings body.
    ); // Ends the settings page scaffold.
  } // Ends the settings screen build method.
} // Ends the settings screen state class.
