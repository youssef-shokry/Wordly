/// Form validation rules shared by the authentication screens
/// (login, sign up and forgot password).
///
/// Every method returns an error message to show under the field,
/// or `null` when the value is valid. That is exactly the shape
/// `TextFormField.validator` expects.
abstract final class AuthValidators {
  /// Minimum number of characters accepted for a password on login.
  static const int minPasswordLength = 6;

  /// Minimum number of characters required for a NEW password (sign up).
  static const int minNewPasswordLength = 6;

  // Something@something.something, with no spaces.
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  // At least one digit.
  static final RegExp _digitPattern = RegExp(r'\d');

  // At least one character that is not a letter, a digit or a space.
  static final RegExp _symbolPattern = RegExp(
    r'[^\p{L}\p{N}\s]',
    unicode: true,
  );

  /// Checks that the email is filled in and looks like a real address.
  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email is required';
    if (!_emailPattern.hasMatch(email)) return 'Enter a valid email address';
    return null;
  }

  /// Checks that the password is filled in and long enough (login).
  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < minPasswordLength) {
      return 'Password must be at least $minPasswordLength characters';
    }
    return null;
  }

  /// Checks that the full name is filled in (sign up).
  static String? fullName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Full name is required';
    if (name.length < 2) return 'Enter your full name';
    return null;
  }

  /// True when [value] has at least [minNewPasswordLength] characters.
  /// Also used by the live checklist under the sign up password field.
  static bool hasMinNewPasswordLength(String value) =>
      value.length >= minNewPasswordLength;

  /// True when [value] has at least one number and one special symbol.
  /// Also used by the live checklist under the sign up password field.
  static bool hasNumberAndSymbol(String value) =>
      _digitPattern.hasMatch(value) && _symbolPattern.hasMatch(value);

  /// Checks the password chosen on sign up: filled in, 8+ characters,
  /// and containing a number and a special symbol.
  static String? newPassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (!hasMinNewPasswordLength(value)) {
      return 'Password must be at least $minNewPasswordLength characters';
    }
    if (!hasNumberAndSymbol(value)) {
      return 'Password must contain a number and a special symbol';
    }
    return null;
  }
}
