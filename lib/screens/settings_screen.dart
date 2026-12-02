import 'package:depi_final_project/models/interface_language.dart'; // Models the interface-language selection.
import 'package:depi_final_project/features/translation/translation_feature_dependencies.dart';
import 'package:depi_final_project/presentation/utils/app_colors.dart'; // Supplies screen and selector colors.
import 'package:depi_final_project/presentation/utils/app_interface_languages.dart'; // Supplies interface-language choices.
import 'package:depi_final_project/presentation/widgets/settings_widgets/full_width_icon_outlined_button.dart'; // Supplies the account action button.
import 'package:depi_final_project/presentation/widgets/settings_widgets/interface_language_dropdown.dart'; // Supplies the interface-language menu.
import 'package:depi_final_project/presentation/widgets/settings_widgets/settings_group.dart'; // Groups related settings rows.
import 'package:depi_final_project/presentation/widgets/settings_widgets/settings_section_card.dart'; // Provides each settings section container.
import 'package:depi_final_project/presentation/widgets/settings_widgets/settings_tile.dart'; // Provides reusable account setting rows.
import 'package:depi_final_project/presentation/widgets/settings_widgets/user_info_card.dart'; // Displays the account profile summary.
import 'package:depi_final_project/screens/edit_profile_screen.dart'; // Opens the edit-profile page.
import 'package:depi_final_project/services/auth_service.dart'; // Supplies the signed-in user and logout.
import 'package:firebase_auth/firebase_auth.dart'; // Supplies the User type.
import 'package:flutter/material.dart'; // Supplies Flutter state, layout, and Material widgets.
import 'package:depi_final_project/features/translation/presentation/widgets/translation_settings_section.dart';

class SettingsScreen extends StatefulWidget {
  // Declares the interactive settings page.
  final TranslationFeatureDependencies translationDependencies;
  const SettingsScreen({super.key, required this.translationDependencies});

  @override // Implements the required StatefulWidget state factory.
  State<SettingsScreen> createState() => _SettingsScreenState(); // Creates state for user settings selections.
} // Ends the settings screen widget.

class _SettingsScreenState extends State<SettingsScreen> {
  // Holds selected languages and offline-pack UI state.
  InterfaceLanguage _interfaceLanguage = AppInterfaceLanguages
      .english; // Sets English as the initial interface language.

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
                    SettingsTile(
                      // Builds the password-change action row.
                      icon: Icons.lock_reset, // Shows a lock icon for password settings.
                      title: 'Change Password', // Labels the password-change action.
                      onTap: _sendPasswordReset, // Emails a password reset link.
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
                  onPressed: () => AuthService.instance.signOut(), // Signs out; main.dart then shows the login screen.
                ), // Ends the logout button.
              ], // Ends the account section contents.
            ), // Ends the account section.
            const SizedBox(
              height: 16,
            ), // Separates the account and translation sections.
            TranslationSettingsSection(
              getManagedModelStatuses:
                  widget.translationDependencies.getManagedModelStatuses,
            ),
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
                InterfaceLanguageDropdown(
                  // Builds the selector for the app's interface language.
                  language: _interfaceLanguage, // Shows the current interface-language selection.
                  languages: AppInterfaceLanguages.supportedLanguages, // Supplies all supported interface choices.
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
