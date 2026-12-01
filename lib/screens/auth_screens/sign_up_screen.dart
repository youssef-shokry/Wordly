import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/auth_header.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/log_in_prompt.dart';
import 'package:depi_final_project/presentation/widgets/auth_widgets/sign_up_form_card.dart';
import 'package:depi_final_project/services/auth_service.dart';
import 'package:flutter/material.dart';

/// Sign Up page: logo, form card (name, email, password, checklist and
/// button) and the "Already have an account? Log In" link.
///
/// This screen only owns the form state (key + controllers) and the submit
/// logic. All the visuals live in `presentation/widgets/auth_widgets`.
///
/// When the account is created, the screen closes itself with the result
/// `true`. The login screen listens for that result and continues into the
/// app.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  // Lets us validate every field in the form with one call.
  final _formKey = GlobalKey<FormState>();

  // Read the typed values with .text when creating the account.
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // True while the request is running (blocks double taps).
  bool _isLoading = false;

  @override
  void dispose() {
    // Controllers must be released when the screen is removed.
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Validates the form and, if it is valid, creates the account.
  Future<void> _submitSignUp() async {
    if (_isLoading) return;

    // Close the keyboard.
    FocusScope.of(context).unfocus();

    // Stop here if any field shows an error.
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await AuthService.instance.signUp(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (!mounted) return;
      // Go back to the login screen. `true` tells it the account was created.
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

  /// Goes back to the Login screen without creating an account.
  void _openLogIn() {
    Navigator.of(context).pop();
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
                  // No title on this screen, only the logo.
                  const AuthHeader(),
                  const SizedBox(height: 28),
                  SignUpFormCard(
                    formKey: _formKey,
                    nameController: _nameController,
                    emailController: _emailController,
                    passwordController: _passwordController,
                    onSubmit: _submitSignUp,
                  ),
                  const SizedBox(height: 20),
                  LogInPrompt(onLogInPressed: _openLogIn),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
