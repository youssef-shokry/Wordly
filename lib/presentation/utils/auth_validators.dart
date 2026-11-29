/// Form validation rules shared by the authentication screens
/// (login now, sign up and forgot password later).
///
/// Every method returns an error message to show under the field,
/// or `null` when the value is valid. That is exactly the shape
/// `TextFormField.validator` expects.
abstract final class AuthValidators {
  /// Minimum number of characters accepted for a password.
  static const int minPasswordLength = 6;

  // Something@something.something, with no spaces.
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// Checks that the email is filled in and looks like a real address.
  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email is required';
    if (!_emailPattern.hasMatch(email)) return 'Enter a valid email address';
    return null;
  }

  /// Checks that the password is filled in and long enough.
  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < minPasswordLength) {
      return 'Password must be at least $minPasswordLength characters';
    }
    return null;
  }
}
