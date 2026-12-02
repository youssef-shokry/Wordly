import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/auth_card.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/auth_header.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/email_input_field.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/send_reset_email_button.dart';
import 'package:depi_final_project/services/auth_service.dart';
import 'package:flutter/material.dart';

/// Forgot Password page: asks for the registered email and sends the reset
/// link.
///
/// When the email is sent, the screen closes itself with the result `true`.
/// The login screen listens for that result and shows the
/// "Reset Email Sent" snack bar.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  // Lets us validate the email field with one call.
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  // True while the request is running (blocks double taps).
  bool _isLoading = false;

  @override
  void dispose() {
    // Controllers must be released when the screen is removed.
    _emailController.dispose();
    super.dispose();
  }

  /// Validates the email and, if it is valid, sends the reset email.
  Future<void> _sendResetEmail() async {
    if (_isLoading) return;

    // Close the keyboard.
    FocusScope.of(context).unfocus();

    // Stop here if the email shows an error.
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await AuthService.instance.sendPasswordReset(_emailController.text);
      if (!mounted) return;
      // Go back to the login screen. `true` tells it the email was sent.
      Navigator.of(context).pop(true);
    } on AuthException catch (e) {
      if (mounted) _showError(e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Shows an error message at the bottom of the screen.
  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      // Transparent bar: only there to give the user a back arrow.
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.black,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Logo + email card. Scrolls when the keyboard is open.
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // No title on this screen, only the logo.
                        const AuthHeader(),
                        const SizedBox(height: 36),
                        AuthCard(
                          child: Form(
                            key: _formKey,
                            child: EmailInputField(
                              controller: _emailController,
                              hintText: 'Enter The Registered Email',
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _sendResetEmail(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Button pinned to the bottom of the screen.
            Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: SendResetEmailButton(onPressed: _sendResetEmail),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
