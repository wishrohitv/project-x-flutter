/// Form validators. Each returns an error message, or null when valid.
/// Limits match the backend's database columns.
class Validators {
  Validators._();

  static final _usernamePattern = RegExp(r'^[A-Za-z0-9_]+$');
  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _asciiPattern = RegExp(r'^[\x20-\x7E]+$');

  static const passwordMinLength = 8;
  static const otpLength = 6;

  static String? required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  static String? usernameOrEmail(String? value) =>
      required(value, 'Username or email');

  static String? username(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Username is required';
    if (text.length > 40) return 'Use 40 characters or fewer';
    if (!_usernamePattern.hasMatch(text)) {
      return 'Use letters, numbers and underscores only';
    }
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email is required';
    if (text.length > 40) return 'Use 40 characters or fewer';
    if (!_emailPattern.hasMatch(text)) return 'Enter a valid email address';
    return null;
  }

  static String? name(String? value) {
    if ((value?.trim().length ?? 0) > 30) return 'Use 30 characters or fewer';
    return null;
  }

  /// Login only checks presence; the server decides if it's correct.
  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    return null;
  }

  static String? newPassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Password is required';
    if (text.length < passwordMinLength) {
      return 'Use at least $passwordMinLength characters';
    }
    if (!_asciiPattern.hasMatch(text)) {
      return 'Use letters, numbers and symbols found on a standard keyboard';
    }
    return null;
  }

  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) return 'Confirm your password';
    if (value != password) return "Passwords don't match";
    return null;
  }

  static String? otp(String? value) {
    final text = value?.trim() ?? '';
    if (text.length != otpLength || int.tryParse(text) == null) {
      return 'Enter the $otpLength-digit code';
    }
    return null;
  }

  static String? maxLength(String? value, int max) {
    if ((value?.length ?? 0) > max) return 'Use $max characters or fewer';
    return null;
  }
}
