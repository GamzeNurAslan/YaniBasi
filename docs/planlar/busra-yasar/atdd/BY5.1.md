---
gorev: BY5.1
sahip: busra-yasar
dal: feature/by5-cevap-notu
oncelik: yuksek
threat_model: not-applicable
test_katmanlari: [W]
etkilenen_dosyalar:
  - lib/features/appointments/presentation/appointment_questions_view.dart
  - lib/features/appointments/presentation/appointment_questions_controller.dart
  - lib/features/appointments/presentation/appointment_detail_screen.dart
  - test/widget/appointments/appointment_questions_view_test.dart
  - test/widget/appointments/appointment_detail_screen_test.dart
---

# ATDD — BY5.1: Randevu sonrası not

threat_model: not-applicable — yeni tablo, kolon veya yetki yok; `answer_note` BT4.2'nin `updateAnswerNote` çağrısıyla yazılır (RLS ve ≤ 2000 kısıtı mevcut). Not metni loglanmaz.

## Persona ve hedef
Muayeneden çıkan kullanıcı, her sorunun karşısına doktorun cevabını veya kendi notunu yazar (plan.md BY5.1).

## Kabul ölçütleri
1. [Kritik] AC-1: Given bir soru, When "Cevap notu ekle" → metin → "Kaydet", Then `onEditAnswerNote(id, metin)` çağrılır (trim edilmiş).
2. [Kritik] AC-2: Given 2001 karakter, When "Kaydet", Then callback çağrılmaz, "Not en fazla 2000 karakter olabilir." görünür; 2000 karakter kabul.
3. [Yüksek] AC-3: Given kayıtlı not, Then soruda görünür; düzenleme diyaloğu mevcut notla açılır; boş kaydedilirse `onEditAnswerNote(id, '')` (ekran bunu `null`'a çevirip notu temizler).
4. [Yüksek] AC-4: Given randevu `completed` (`emphasizeAnswerNote`), Then not alanı belirgin ("Doktorun cevabı / notun" başlığı, boşsa da görünür); değilse yalnızca not varsa görünür ve düğme küçüktür.
5. [Yüksek] AC-5: `readOnly` → not görünür ama düzenleme düğmesi yok.
6. [Yüksek] AC-6 (ekran): Not kaydedilince `updateAnswerNote` çağrılır, ekran yeniden okur ve not görünür (yeniden açınca da).
7. [Orta] AC-7: 360 dp ve yazı ölçeği 1.3'te taşma yok.

## Davranış sözleşmesi
| # | Durum | Etki | Kullanıcı ne görür | AC |
|---|---|---|---|---|
| 1 | Geçerli not | `onEditAnswerNote(id, trim)` | Not soruda görünür | AC-1,6 |
| 2 | >2000 | callback yok | Diyalogda hata | AC-2 |
| 3 | Boş kaydet | `''` → repository'ye `null` | Not kalkar | AC-3 |
| 4 | Ağ/yetki hatası | controller yeniden fırlatır; ekran `userMessageOf` ile SnackBar | Hata mesajı, ekran açık | — |
| 5 | readOnly | callback yok | Yalnız metin | AC-5 |

## Test eşlemesi
| AC | Kimlik | Dosya | Tür |
|---|---|---|---|
| AC-1..5,7 | W6 | test/widget/appointments/appointment_questions_view_test.dart | widget |
| AC-6 | W6 | test/widget/appointments/appointment_detail_screen_test.dart | widget |

## Kapsam dışı
Migration, repository değişikliği (`updateAnswerNote` hazır), rapor.
