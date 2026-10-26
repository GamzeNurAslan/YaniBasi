---
gorev: BT1.4
sahip: busra-tiras
dal: feature/bt1-auth-ekranlari
oncelik: yuksek
threat_model: done
test_katmanlari: [W]
etkilenen_dosyalar:
  - lib/features/auth/presentation/sign_in_screen.dart
  - lib/features/auth/presentation/sign_up_screen.dart
  - lib/features/auth/presentation/reset_password_screen.dart
  - lib/features/auth/presentation/sign_out_button.dart
  - lib/app/router.dart
  - lib/app/placeholder_screen.dart
---

# ATDD — BT1.4: Auth ekranlarını bağlama

Not: Büşra Tıraş müsait olmadığı için bu görev Meyrem tarafından, onun isteğiyle yapıldı.

## Persona ve hedef
Hesabı olmayan veya oturumu kapalı kullanıcı; giriş, kayıt ve şifre sıfırlama ekranlarını controller'lara bağlı görür ve çıkış yapabilir.

## Kullanıcı hikâyesi
Kullanıcı olarak e-posta ve şifremle girip çıkmak, şifremi kodla sıfırlamak istiyorum; böylece verilerime yalnızca ben ulaşırım.

## Kabul ölçütleri
1. [Kritik] AC-1: Given giriş ekranı, When geçerli bilgilerle "Giriş yap", Then `signIn` çağrılır ve `/ana-sayfa` açılır.
2. [Yüksek] AC-2: Given giriş ekranı, When repository `InvalidCredentials` benzeri bir `AppFailure` atar, Then `userMessageOf` metni (ör. "E-posta veya şifre hatalı.") görünür, ekran değişmez.
3. [Yüksek] AC-3: Given gönderim sürüyor, Then buton devre dışı (çift gönderim yok).
4. [Yüksek] AC-4: Given kayıt ekranı, When geçerli form gönderilir, Then `signUp(displayName, email, password)` çağrılır, `/ana-sayfa` açılır.
5. [Yüksek] AC-5: Given kayıt hatası, Then mesaj görünür, ekran değişmez.
6. [Yüksek] AC-6: Given şifre sıfırlama, When e-posta gönderilir, Then kod alanları görünür; When kod+yeni şifre onaylanır, Then "Şifren güncellendi." gösterilir ve `/ana-sayfa` açılır.
7. [Orta] AC-7: Given sıfırlamada hata, Then hata mesajı görünür, adım ilerlemez.
8. [Yüksek] AC-8: Given `SignOutButton`, When dokunulur, Then onay diyaloğu çıkar; "Çıkış yap" → `signOut` + `/giris`; "Vazgeç" → hiçbir şey olmaz.
- AC-S1: Hata mesajı `e.toString()` değil `userMessageOf`; e-posta/şifre loglanmaz (kodda log yok).
- AC-S2: Şifre alanı `obscureText` (view'da zaten) ve ekran şifreyi kalıcı yerde tutmaz.

## Davranış sözleşmesi
| # | Durum | Dönen / hata | Yan etki | Kullanıcı ne görür | AC |
|---|---|---|---|---|---|
| 1 | Happy path | controller `AsyncData` | repo çağrısı | `/ana-sayfa` | AC-1,4,6 |
| 2 | Girdi geçersiz | form doğrulaması (View) | repo çağrılmaz | alan altı mesaj | mevcut view testleri |
| 4 | Yanlış şifre / yetkisiz | `AppFailure` | yok | `userMessageOf` metni | AC-2 |
| 5 | Ağ hatası | `NetworkFailure` | yok | bağlantı mesajı | AC-2 (aynı yol) |
| 6 | Çakışma (e-posta kayıtlı) | `AppFailure` | yok | mesaj | AC-5 |
| 7 | Kısmi başarı | yok: tek çağrı | — | — | — |
| 8 | Hata yok ama oturum açılmadı | yok: Supabase hata atar | — | — | — |

Satır 3 ve 7–8 uygulanmaz: ekranlar kayıt okumaz; tek repository çağrısıdır. Başarı kararı `state.hasError` olmamasına bağlıdır, yani hata varken yönlendirme yapılmaz.

## Test eşlemesi
| AC | Test kimliği | Dosya | Tür |
|---|---|---|---|
| AC-1,2,3 | W2 | test/widget/auth/sign_in_screen_test.dart | widget |
| AC-4,5 | W2 | test/widget/auth/sign_up_screen_test.dart | widget |
| AC-6,7 | W2 | test/widget/auth/reset_password_screen_test.dart | widget |
| AC-8 | W2 | test/widget/auth/sign_out_button_test.dart | widget |

## Kapsam dışı
- Oturuma göre yönlendirme ve geri tuşu (G1.4).
- Profil ekranı (BT1.5; `SignOutButton` orada taşınır).

## Varsayımlar
- Başarıda ekran `context.go('/ana-sayfa')` yapar; G1.4 sonrası yönlendirme aynı sonucu verir (plan BT1.4 adım 1).
- `/profil` yer tutucusuna `SignOutButton` konur (plan adım 4).

## Bilinmeyenler
- Yerel Supabase ile elle deneme (kabul ölçütleri 1–3 gerçek istekle) bu oturumda yapılmadı; bkz. günlük.
