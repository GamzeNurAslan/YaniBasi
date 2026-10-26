---
gorev: BT1.5
sahip: busra-tiras
dal: feature/bt1-profil
oncelik: yuksek
threat_model: done
test_katmanlari: [U, W]
etkilenen_dosyalar:
  - lib/features/profile/domain/profile.dart
  - lib/features/profile/data/profile_repository.dart
  - lib/features/profile/presentation/profile_controller.dart
  - lib/features/profile/presentation/profile_screen.dart
  - lib/features/auth/data/auth_repository.dart
  - lib/app/router.dart
  - test/fake/fake_profile_repository.dart
---

# ATDD — BT1.5: Profil verisi ve ekranı

Not: Büşra Tıraş müsait olmadığı için bu görev Meyrem tarafından, onun isteğiyle yapıldı.

## Persona ve hedef
Oturumu açık kullanıcı; adını ve e-postasını görür, adını düzenler. Rıza kaydı bu veri katmanından yazılır (M1.3 kullanır).

## Kullanıcı hikâyesi
Kullanıcı olarak profilimi görmek ve adımı değiştirmek istiyorum; böylece uygulama bana adımla hitap eder.

## Kabul ölçütleri
1. [Kritik] AC-1: Given oturum açık ve profil satırı var, When Profil sekmesi açılır, Then ad ve e-posta görünür.
2. [Yüksek] AC-2: Given ad düzenlendi, When "Kaydet", Then repository'ye kırpılmış ad gider ve ekran yeniden okunan adı gösterir.
3. [Yüksek] AC-3: Given 51 karakterlik ad, Then arayüz engeller (mevcut ProfileView doğrulaması) ve repository çağrılmaz; DB `23514` → `ValidationFailure` (pgTAP M1.2'de).
4. [Yüksek] AC-4: `Profile.fromJson` `health_data_consent_at` alanını yerel `DateTime`'a çevirir; `hasConsentFor(version)` yalnızca zaman damgası dolu ve sürüm eşitse true.
5. [Yüksek] AC-5: `recordConsent(version)` zamanı `clockProvider`'dan alır, UTC yazılır, sonra profil yeniden okunur; `withdrawConsent()` iki alanı null yapar.
6. [Orta] AC-6: Yükleniyor / hata (tekrar dene) / veri durumları gösterilir.
- AC-S1: Oturum yoksa `fetchMine` `UnauthorizedFailure` atar; `user_id` istemciden gönderilmez, filtre yalnızca `id = auth uid`.
- AC-S2: Güncelleme 0 satıra dokunduysa (RLS/satır yok) sessiz başarı yok: `UnauthorizedFailure`.
- AC-S3: Ad ve e-posta loglanmaz; hata `userMessageOf` ile gösterilir.

## Davranış sözleşmesi
| # | Durum | Dönen / hata | Yan etki | Kullanıcı ne görür | AC |
|---|---|---|---|---|---|
| 1 | Happy path | `Profile` | — | ad, e-posta | AC-1 |
| 2 | Ad geçersiz (boş/51+) | View engeller; DB `23514` → `ValidationFailure` | yok | alan mesajı / SnackBar | AC-3 |
| 3 | Satır yok | `fetchMine` → `null` | — | "Profil bulunamadı." | AC-6 |
| 4 | Oturum yok / başkası | `UnauthorizedFailure` | yok | hata + tekrar dene | AC-S1 |
| 5 | Ağ hatası | `NetworkFailure` | yok | hata mesajı | AC-6 |
| 7 | Kısmi başarı | yok (tek update) | — | — | — |
| 8 | Update 0 satır | `UnauthorizedFailure` | yok | SnackBar hata mesajı | AC-S2 |

Satır 6 uygulanmaz (profil satırı `id` ile tektir).
Boş sonuç ↔ yetkisizlik: başkasının profili RLS'te 0 satır döner; `fetchMine` yalnızca kendi `id`'sini ister. Ayrım M1.2 pgTAP'ında doğrulanır.

## Test eşlemesi
| AC | Test kimliği | Dosya | Tür |
|---|---|---|---|
| AC-4 | U5 | test/unit/profile/profile_test.dart | birim |
| AC-5 | U5 | test/unit/profile/profile_controller_test.dart | birim |
| AC-1,2,6 | W | test/widget/profile/profile_screen_test.dart | widget |

## Kapsam dışı
- Gebelik düzenleme, rıza ekranı ve "Rızamı geri al" bağlantısı (M1.3).
- Gerçek Supabase'e karşı repository testi (pgTAP M1.2 kapsıyor).

## Varsayımlar
- Fake dosyası mevcut klasörde: `test/fake/fake_profile_repository.dart` (plan `test/fakes/` yazıyor; repoda `test/fake/` var).
- Profil satırı yoksa `null` döner, ekranda boş durum gösterilir.

## Bilinmeyenler
- Yerel Supabase ile elle deneme yapılmadı.
