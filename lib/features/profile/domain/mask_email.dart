/// Profilde gösterilen maskeli e-posta (YT9, PNG 20): ilk iki karakter +
/// `•••••` + `@alan`. Tam adres ekranda görünmez.
///
/// `@` yoksa ya da yerel kısım boşsa yalnızca `•••••` döner (adres sızmaz).
String maskEmail(String email) {
  final at = email.indexOf('@');
  if (at <= 0) return '•••••';
  final local = email.substring(0, at);
  final domain = email.substring(at);
  final head = local.length <= 2
      ? local.substring(0, 1)
      : local.substring(0, 2);
  return '$head•••••$domain';
}
