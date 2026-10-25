final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? emailError(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'E-posta adresini yaz.';
  if (!_emailPattern.hasMatch(email)) return 'Geçerli bir e-posta adresi gir.';
  return null;
}

String? passwordError(String? value) {
  if ((value ?? '').length < 8) return 'Şifre en az 8 karakter olmalı.';
  return null;
}

String? passwordConfirmError(String? password, String? confirm) {
  if (password != confirm) return 'Şifreler aynı değil.';
  return null;
}

String? displayNameError(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Adını yaz.';
  if (name.length > 50) return 'Ad en fazla 50 karakter olabilir.';
  return null;
}
