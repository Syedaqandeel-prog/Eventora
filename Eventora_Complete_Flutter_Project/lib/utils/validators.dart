class Validators {
  Validators._();

  static String? required(String? value, [String label = 'This field']) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) return 'Full name is required';
    if (value.trim().length < 2) return 'Name is too short';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final re = RegExp(r'^[\w.+\-]+@[\w\-]+(\.[\w\-]+)+$');
    if (!re.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  /// Positive whole number (e.g. guest count).
  static String? positiveInt(String? value, [String label = 'Value']) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    final n = int.tryParse(value.trim());
    if (n == null || n <= 0) return 'Enter a valid number';
    return null;
  }

  /// Positive amount (allows decimals).
  static String? amount(String? value, [String label = 'Amount']) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    final n = double.tryParse(value.trim().replaceAll(',', ''));
    if (n == null || n <= 0) return 'Enter a valid amount';
    return null;
  }

  /// Optional amount (blank allowed, otherwise must be >= 0).
  static String? optionalAmount(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final n = double.tryParse(value.trim().replaceAll(',', ''));
    if (n == null || n < 0) return 'Enter a valid amount';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone number is required';
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 7) return 'Enter a valid phone number';
    return null;
  }
}
