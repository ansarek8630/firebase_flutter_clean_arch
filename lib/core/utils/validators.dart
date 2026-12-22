class Validators {
  static final _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$',
  );

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Enter your email';
    if (!_emailRegex.hasMatch(v)) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Enter your password';
    if (v.length < 6) return 'Minimum 6 characters';
    return null;
  }

  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }
}

String? notEmpty(String? v) => (v ?? '').trim().isEmpty ? 'Required' : null;

String? validCode(String? v) =>
    notEmpty(v) ?? (v!.contains('/') ? 'No "/" allowed' : null);

String? validAmount(String? v) {
  final n = double.tryParse((v ?? '').trim());
  return n == null || !n.isFinite || n < 0 ? 'Invalid amount' : null;
}