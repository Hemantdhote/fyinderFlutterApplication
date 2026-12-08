class Validators {
  static String? emailOrPhone(String? value) {
    final String input = (value ?? '').trim();
    if (input.isEmpty) {
      return 'Please enter email or phone number';
    }
    if (input.contains('@')) {
      final RegExp emailRegex = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,}$');
      return emailRegex.hasMatch(input) ? null : 'Enter a valid email address';
    }
    final String digits = input.replaceAll(RegExp(r'[\s\-\+]'), '');
    if (digits.length < 8 || !RegExp(r'^\d+$').hasMatch(digits)) {
      return 'Enter a valid email or phone number';
    }
    return null;
  }

  static String? password(String? value) {
    final String input = value ?? '';
    if (input.isEmpty) {
      return 'Please enter password';
    }
    if (input.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? confirmPassword(String? value, String originalPassword) {
    if ((value ?? '').isEmpty) {
      return 'Please confirm your password';
    }
    if (value != originalPassword) {
      return 'Passwords do not match';
    }
    return null;
  }
}
