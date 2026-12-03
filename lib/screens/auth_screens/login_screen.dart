import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/auth_header.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/login_button.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/login_form_card.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/reset_email_sent_snack_bar.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/sign_up_prompt.dart';
import 'package:depi_final_project/screens/auth_screens/forgot_password_screen.dart';
import 'package:depi_final_project/screens/auth_screens/sign_up_screen.dart';
import 'package:depi_final_project/services/auth_service.dart';
import 'package:flutter/material.dart';

/// Login page: header, form card, login button and the sign up link.
///
/// This screen only owns the form state (key + controllers) and the submit
/// logic. All the visuals live in `presentation/widgets/auth_widgets`.
class LoginScreen extends StatefulWidget {
  /// Called after the form passes validation (and, later, after the real
  /// authentication succeeds). The parent decides where to navigate.
  final VoidCallback? onLoginSuccess;

  const LoginScreen({super.key, this.onLoginSuccess});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Lets us validate every field in the form with one call.
  final _formKey = GlobalKey<FormState>();

  // Read the typed values with .text when authenticating.
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // True while the request is running (blocks double taps).
  bool _isLoading = false;

  @override
  void dispose() {
    // Controllers must be released when the screen is removed.
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Validates the form and, if it is valid, signs the user in.
  Future<void> _submitLogin() async {
    if (_isLoading) return;

    // Close the keyboard.
    FocusScope.of(context).unfocus();

    // Stop here if any field shows an error.
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await AuthService.instance.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (!mounted) return;
      widget.onLoginSuccess?.call();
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

  /// Opens the Forgot Password screen. When it comes back with `true`
  /// (the reset email was sent), shows the confirmation snack bar here.
  Future<void> _openForgotPassword() async {
    final resetEmailSent = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
    );

    // The screen may have been closed while we were waiting.
    if (resetEmailSent == true && mounted) {
      ResetEmailSentSnackBar.show(context);
    }
  }

  /// Opens the Sign Up screen. When it comes back with `true` (the account
  /// was created), continues into the app like a successful login.
  Future<void> _openSignUp() async {
    final accountCreated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const SignUpScreen()),
    );

    // The screen may have been closed while we were waiting.
    if (accountCreated == true && mounted) {
      widget.onLoginSuccess?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightBg,
      body: SafeArea(
        // Scrolls when the keyboard hides part of the form.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
          child: Center(
            // Keeps the form a comfortable width on tablets / web.
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AuthHeader(title: 'Welcome back'),
                  const SizedBox(height: 28),
                  LoginFormCard(
                    formKey: _formKey,
                    emailController: _emailController,
                    passwordController: _passwordController,
                    onForgotPasswordPressed: _openForgotPassword,
                    onSubmit: _submitLogin,
                  ),
                  const SizedBox(height: 16),
                  LoginButton(onPressed: _submitLogin),
                  const SizedBox(height: 20),
                  SignUpPrompt(onSignUpPressed: _openSignUp),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
