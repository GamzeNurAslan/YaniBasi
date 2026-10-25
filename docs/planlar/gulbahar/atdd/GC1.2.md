---
gorev: GC1.2
sahip: gulbahar
dal: feature/gc1-gorunumler
oncelik: yuksek
threat_model: not-applicable   # Görünümler veriye bağlı değil; ağ, depolama, log yok. Yalnızca form doğrulaması.
test_katmanlari: [U, W]
etkilenen_dosyalar:
  - lib/features/auth/domain/auth_validators.dart
  - lib/features/auth/presentation/{sign_in,sign_up,reset_password}_view.dart
  - lib/features/profile/presentation/profile_view.dart
  - lib/features/home/presentation/home_view.dart
  - lib/app/theme.dart, lib/core/widgets/*, lib/core/constants/disclaimers.dart (GC1.1/G1.1 yerine geçici)
  - lib/main_gorunumler.dart, lib/showcase/ (sunum için galeri)
---

# ATDD — GC1.2: Auth, profil ve ana sayfa görünümleri

## Persona ve hedef
Gebelik takibine yeni başlayan kullanıcı; giriş yapar, kayıt olur, şifresini sıfırlar, profilini görür. Ekip: sunumda ekranları gösterebilmek.

## Kabul ölçütleri
1. [Kritik] AC-1: Given geçerli e-posta+şifre, When "Giriş yap", Then `onSubmit(email, password)` bir kez çağrılır.
2. [Kritik] AC-2: Given kayıt ekranı, Then "Bu bir öğrenci projesidir. Gerçek sağlık bilgilerini girme." görünür.
3. [Yüksek] AC-3: Given boş/geçersiz e-posta veya 8 karakterden kısa şifre, When gönder, Then `onSubmit` çağrılmaz ve plandaki hata metni görünür.
4. [Yüksek] AC-4: Given `isSubmitting`, Then gönder butonu devre dışı ve gösterge görünür; `errorMessage` görünür.
5. [Yüksek] AC-5: Given `codeSent` false/true, Then şifre sıfırlama sırasıyla e-posta adımını / kod+yeni şifre adımını gösterir.
6. [Yüksek] AC-6: Given ana sayfa, Then ad yoksa "Merhaba", varsa "Merhaba, {ad}"; `null` bölümler gösterilmez; sabit ad/hafta yok.
7. [Orta] AC-7: Given profil, Then e-posta salt okunur, ad düzenlenip kaydedilir, rıza tarihi Türkçe biçimlenir.
8. [Orta] AC-8: 360 dp / 1.3 yazı ölçeğinde taşma yok.

## Davranış sözleşmesi
| # | Durum | Dönen / çağrı | Kullanıcı ne görür | AC |
|---|---|---|---|---|
| 1 | Geçerli girdi | `onSubmit` çağrılır | — | AC-1 |
| 2 | Geçersiz girdi | çağrılmaz | alan altında hata metni | AC-3 |
| 3 | `isSubmitting` | buton devre dışı | gösterge | AC-4 |
| 4 | Üst katman hata verir | — | `errorMessage` | AC-4 |
| 5 | Ad boş/50+ karakter (profil) | `onSaveDisplayName` çağrılmaz | "Adını yaz." / "Ad en fazla 50 karakter olabilir." | AC-7 |
Satır 5–8 (kayıt, çakışma, kısmi başarı, sessiz başarı) uygulanmaz: görünümler veri işlemez; sonucu `onSubmit` sahibi (BT1.4) yönetir.

## Test eşlemesi
| AC | Dosya |
|---|---|
| doğrulayıcılar | test/unit/auth/auth_validators_test.dart |
| AC-1,3,4 | test/widget/auth/sign_in_view_test.dart |
| AC-2,3 | test/widget/auth/sign_up_view_test.dart |
| AC-5 | test/widget/auth/reset_password_view_test.dart |
| AC-7 | test/widget/profile/profile_view_test.dart |
| AC-6 | test/widget/home/home_view_test.dart |
| bileşenler | test/widget/core/widgets/*_test.dart |

## Kapsam dışı
Ekran bağlama (BT1.4), rotalar, Riverpod, `AsyncValueView`, `intl` (paket planda yok), GC1.1'in `textTheme` ayrıntıları.

## Varsayımlar
- **Karar notu:** G1.1 henüz birleşmediği için GC1.1'in gereken parçaları (tema, AppButton, AppTextField, AppCard, InfoBanner, EmptyState, ErrorState, SectionHeader) plandaki yollarda ve imzalarda geçici yazıldı; Gamze G1.1'i birleştirirken çakışmayı çözer. `AsyncValueView` Riverpod gerektirdiği için yazılmadı.
- `Disclaimers` sabitleri `lib/core/constants/disclaimers.dart` içinde geçici; G1.1 kendi sürümünü getirirse onunki esas alınır.
- Rıza tarihi `intl` olmadan elle biçimlenir (paket yalnızca G1.1'de eklenir).
