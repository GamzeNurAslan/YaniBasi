import '../../../core/widgets/eyebrow.dart' show trUpper;

/// Saate göre selamlama: 05:00–11:59 "Günaydın", 12:00–17:59 "İyi günler",
/// 18:00–04:59 "İyi akşamlar". Saf fonksiyon; saat dışarıdan verilir.
String greetingFor(DateTime now) {
  final hour = now.hour;
  if (hour >= 5 && hour < 12) return 'Günaydın';
  if (hour >= 12 && hour < 18) return 'İyi günler';
  return 'İyi akşamlar';
}

/// Randevuya kalan gün sayısının kısa metni: "Bugün", "Yarın", "4 gün sonra".
/// Geçmiş gün için boş döner (sıradaki randevu zaten ileridedir).
String relativeDayLabel(int days) {
  if (days < 0) return '';
  if (days == 0) return 'Bugün';
  if (days == 1) return 'Yarın';
  return '$days gün sonra';
}

/// Profil kısayolundaki baş harf (Türkçe büyük harf); ad yoksa boş.
String initialOf(String? name) {
  final trimmed = name?.trim() ?? '';
  if (trimmed.isEmpty) return '';
  return trUpper(String.fromCharCode(trimmed.runes.first));
}
