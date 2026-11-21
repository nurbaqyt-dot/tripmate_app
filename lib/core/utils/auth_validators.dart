/// Form rules used by the sign-up screen and the validation tests.
class AuthValidators {
  const AuthValidators._();

  static String? name(String? value, {required bool enabled}) {
    if (!enabled) return null;
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Name is required';
    if (!RegExp(r'^[A-Za-z]+$').hasMatch(name)) {
      return 'Type your name correctly';
    }
    return null;
  }

  static String? phone(String? value, {required bool enabled}) {
    if (!enabled) return null;
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) return 'Phone number is required';
    if (!RegExp(r'^87\d{9}$').hasMatch(phone)) {
      return 'Type your phone number correctly';
    }
    return null;
  }

  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email is required';
    if (!RegExp(r'^[a-z]+@gmail\.com$').hasMatch(email)) {
      return 'Type your email address correctly';
    }
    return null;
  }

  static String? password(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Password is required';
    if (!RegExp(r'^\d{8}$').hasMatch(password)) {
      return 'Password must contain 8 digits';
    }
    return null;
  }

  static String? confirmation(String? value, String password) {
    if ((value ?? '').isEmpty) return 'Password is required';
    if (value != password) return 'Passwords do not match';
    return null;
  }
}
