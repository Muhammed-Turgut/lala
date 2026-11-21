class AuthInputValidators {
  AuthInputValidators._();

  static const int maxEmailLength = 254;
  static const int minPasswordLength = 6;
  static const int maxPasswordLength = 128;

  static String normalizeEmail(String? value) =>
      (value ?? '').trim().toLowerCase();

  static String? email(String? value) {
    final address = (value ?? '').trim();
    if (address.isEmpty) return 'E-posta boş olamaz.';
    if (address.length > maxEmailLength) {
      return 'E-posta en fazla $maxEmailLength karakter olabilir.';
    }

    final parts = address.split('@');
    if (parts.length != 2) return 'Geçerli bir e-posta girin.';

    final localPart = parts.first;
    final domain = parts.last;
    if (localPart.isEmpty ||
        localPart.length > 64 ||
        localPart.startsWith('.') ||
        localPart.endsWith('.') ||
        localPart.contains('..') ||
        !RegExp(r"^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+$").hasMatch(localPart)) {
      return 'Geçerli bir e-posta girin.';
    }

    if (domain.length > 253) return 'Geçerli bir e-posta girin.';
    final labels = domain.split('.');
    final validLabel = RegExp(
      r'^[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?$',
    );
    if (labels.length < 2 ||
        labels.any((label) => !validLabel.hasMatch(label))) {
      return 'Geçerli bir e-posta girin.';
    }

    final topLevelDomain = labels.last;
    if (!RegExp(r'^(?:[A-Za-z]{2,63}|xn--[A-Za-z0-9-]{2,59})$')
        .hasMatch(topLevelDomain)) {
      return 'Geçerli bir e-posta girin.';
    }

    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Şifre boş olamaz.';
    if (value.length < minPasswordLength) {
      return 'Şifre en az $minPasswordLength karakter olmalı.';
    }
    if (value.length > maxPasswordLength) {
      return 'Şifre en fazla $maxPasswordLength karakter olabilir.';
    }
    return null;
  }
}
