---
gorev: BY1.1
sahip: busra-yasar
dal: feature/by1-baslangic-formu
oncelik: yuksek
threat_model: done
test_katmanlari: [U, W]
etkilenen_dosyalar:
  - lib/features/pregnancy/domain/pregnancy_validators.dart
  - lib/features/pregnancy/presentation/onboarding_view.dart
  - test/unit/pregnancy/pregnancy_validators_test.dart
  - test/widget/pregnancy/onboarding_view_test.dart
---

# ATDD — BY1.1: Başlangıç formu ve doğrulamaları

Not: Büşra Yaşar'ın yerine, proje yöneticisi Meyrem'in isteğiyle Meyrem'in oturumunda yapıldı.

## Persona ve hedef
Rızasını yeni vermiş, henüz aktif gebeliği olmayan kullanıcı (`/baslangic`) ve gebelik tarihlerini düzeltmek isteyen kullanıcı (`/profil/gebelik`, `showNameField: false`). Hatalı tarih kaydedilmeden yakalanmalı (plan.md BY1.1, data-model §4.4).

## Kullanıcı hikâyesi
Yeni kullanıcı olarak adımı ve son adet tarihimi (ya da doktorumun verdiği tahmini doğum tarihini) girmek istiyorum; böylece uygulama gebelik haftamı tahmin edebilsin.

## Kabul ölçütleri (öncelikli, Given/When/Then)
1. [Kritik] AC-1: Given iki tarih de boş, When "Başla"ya basılır, Then "Son adet tarihini ya da doktorunun verdiği tahmini doğum tarihini gir." görünür ve `onSubmit` çağrılmaz.
2. [Kritik] AC-2: Given SAT bugünden sonra (yarın), When gönderilir, Then "Son adet tarihi bugünden sonra olamaz." görünür ve `onSubmit` çağrılmaz; tarih seçicide SAT için `lastDate = today` olduğundan gelecek tarih seçilemez.
3. [Yüksek] AC-3: Given ad "Ayşe" ve geçerli SAT, When "Başla"ya basılır, Then `onSubmit(OnboardingInput(displayName: 'Ayşe', lmpDate: SAT, doctorDueDate: null))` bir kez çağrılır.
4. [Yüksek] AC-4: Given iki başlangıç tarihi de dolu ve "Doktorumun verdiği tahmini doğum tarihi" seçili, When gönderilir, Then yalnızca `doctorDueDate` gönderilir, `lmpDate == null`.
5. [Yüksek] AC-5: `doctorDueDateError`: `due < today − 28` → "Bu tarih çok eski, kontrol et."; `due > today + 280` → "Tahmini doğum tarihi en fazla 40 hafta sonrası olabilir."; tam sınırlar geçerli.
6. [Orta] AC-6: Given SAT `today − 301`, Then uyarı kutusunda "Bu tarih 42 haftadan eski. Lütfen kontrol et." görünür ve gönderme engellenmez; `today − 300` uyarı vermez.
7. [Orta] AC-7: `pregnancyDatesFormError`: ikisi dolu ve `due <= lmp` → "Tahmini doğum tarihi son adet tarihinden sonra olmalı."
8. [Orta] AC-8: `isSubmitting` iken "Başla" butonu devre dışı; `errorMessage` formun üstünde görünür.
9. [Orta] AC-9: `showNameField: false` iken ad alanı yok, `displayName` olarak `initialDisplayName` (yoksa boş metin) gönderilir; `submitLabel` butonda görünür.
10. [Orta] AC-10: Ad boşsa "Adını yaz." (GC1.2 `displayNameError`), 50 karakter sınırı.
11. [Yüksek] AC-11: Görünüm `flutter_riverpod` ve `supabase_flutter` import etmez.
- AC-S1 (I — bilgi sızıntısı): Görünüm hiçbir tarih veya adı loglamaz (`print`/`debugPrint`/`log` yok); hata metni yalnızca dışarıdan gelen `errorMessage` (ekran `userMessageOf` ile verir) — `/verify` kapı 9 ve widget testi AC-8.
- AC-S2 (T — kurcalama): Uygulama tarafı doğrulama yalnızca kullanıcı kolaylığıdır; yetki/bütünlük DB `CHECK`'lerindedir (`pregnancies_has_a_date`, `pregnancies_due_after_lmp`, BT2.1). Görünüm `user_id` veya `status` taşımaz; `OnboardingInput` yalnızca ad ve iki tarih içerir (birim/derleme ile sabit).
- AC-S3 (D): Ad alanı 50 karakterle sınırlı (`maxLength: 50` + `displayNameError`).

STRIDE: S, R, E bu görevde yok (veri yazma ve yetki BT2.2/BT2.3 ve M2.1'de).

## Davranış sözleşmesi

Saf fonksiyonlar (`today` parametreyle gelir; gün farkı `CalendarDate.daysBetween`):

| # | Fonksiyon / durum | Dönen değer | AC |
|---|---|---|---|
| 1 | `lmpDateError(null)` | `null` | AC-2 |
| 2 | `lmpDateError(today)` / `today − 1` | `null` | AC-2 |
| 3 | `lmpDateError(today + 1)` | "Son adet tarihi bugünden sonra olamaz." | AC-2 |
| 4 | `lmpDateWarning(null)` / `today − 300` | `null` | AC-6 |
| 5 | `lmpDateWarning(today − 301)` | "Bu tarih 42 haftadan eski. Lütfen kontrol et." | AC-6 |
| 6 | `doctorDueDateError(null)` / `today − 28` / `today + 280` | `null` | AC-5 |
| 7 | `doctorDueDateError(today − 29)` | "Bu tarih çok eski, kontrol et." | AC-5 |
| 8 | `doctorDueDateError(today + 281)` | "Tahmini doğum tarihi en fazla 40 hafta sonrası olabilir." | AC-5 |
| 9 | `pregnancyDatesFormError()` ikisi boş | "Son adet tarihini ya da doktorunun verdiği tahmini doğum tarihini gir." | AC-1 |
| 10 | `pregnancyDatesFormError` `due == lmp` / `due < lmp` | "Tahmini doğum tarihi son adet tarihinden sonra olmalı." | AC-7 |
| 11 | `pregnancyDatesFormError` `due = lmp + 1` / yalnızca biri dolu | `null` | AC-7 |

Görünüm:

| # | Durum | `onSubmit` | Kullanıcı ne görür | AC |
|---|---|---|---|---|
| 12 | Happy path (ad + geçerli SAT) | 1 kez, doğru `OnboardingInput` | — | AC-3 |
| 13 | İki tarih boş | çağrılmaz | form hatası tarih alanının altında | AC-1 |
| 14 | Gelecek SAT | çağrılmaz | alan altında hata | AC-2 |
| 15 | Ad boş | çağrılmaz | "Adını yaz." | AC-10 |
| 16 | TDT modu, iki tarih dolu | 1 kez, `lmpDate: null` | — | AC-4 |
| 17 | SAT 42 haftadan eski | 1 kez (engellemez) | uyarı kutusu | AC-6 |
| 18 | `isSubmitting: true` | butona basılamaz | dönen gösterge | AC-8 |
| 19 | `errorMessage` dolu | — | formun üstünde hata metni + ikon | AC-8 |
| 20 | `showNameField: false` | 1 kez, `displayName = initialDisplayName ?? ''` | ad alanı yok, buton `submitLabel` | AC-9 |

Kısmi başarı: Uygulanmaz — görünüm yalnızca `onSubmit`'i çağırır; kaydetme ve yeniden okuma BT2.3 ekranının/BT2.2 controller'ının işidir.
Hiçbir şey olmadı ama hata yok: Doğrulama geçmezse `onSubmit` çağrılmaz **ve** her zaman görünür bir hata metni vardır (satır 13–15); sessiz "hiçbir şey olmadı" yok.
Boş sonuç ↔ yetkisizlik: Uygulanmaz (veri okunmuyor).
Satır 3–8'deki ağ/yetki/çakışma durumları görünümde yoktur; ekran `errorMessage` olarak verir (satır 19).

## Test eşlemesi
| AC | Test kimliği | Dosya | Tür |
|---|---|---|---|
| AC-1, AC-2, AC-5, AC-6, AC-7 (satır 1–11) | U (gebelik doğrulamaları) | test/unit/pregnancy/pregnancy_validators_test.dart | birim |
| AC-1, AC-2, AC-3, AC-4, AC-6, AC-8, AC-9, AC-10 (satır 12–20) | W3 | test/widget/pregnancy/onboarding_view_test.dart | widget |
| AC-2 (seçici aralığı) | W3 | test/widget/pregnancy/onboarding_view_test.dart | widget |
| AC-11 | W3 | test/widget/pregnancy/onboarding_view_test.dart (kaynak dosyada import yok) | widget |
| AC-S1 | — | `/verify` kapı 9 (log) | statik |

## Kapsam dışı
- `onboarding_screen.dart`, controller'a bağlama, `/baslangic` rotası ve kaydetme sonrası yönlendirme (BT2.3).
- `/profil/gebelik` ekranı ve "Gebelik takibini sonlandır" (BT2.3).
- Ad kaydı (profil güncelleme) — BT2.3.

## Varsayımlar
- Başlık "Hoş geldin, birlikte başlayalım" (ekran-akislari §3.2) yalnızca `showNameField: true` iken gösterilir; `/profil/gebelik`'te başlığı ekranın AppBar'ı verir (karar notu, günlükte).
- Ad alanının etiketi "Adın" (ekran-akislari §3.2).
- Başlangıç modu: yalnızca `initialDoctorDueDate` doluysa TDT, aksi hâlde SAT.
- Tarih seçicinin `initialDate` değeri seçili tarih (yoksa bugün), seçici aralığına sıkıştırılır (eski bir başlangıç tarihi seçiciyi çökertmesin).
- Tarih alanı hatası (alan hatası) gönderme denemesinden sonra ya da tarih seçildiğinde gösterilir; uyarı kutusu tarih varken her zaman.
- "Sarı bilgi kutusu" = `InfoBanner(tone: warning)` (`peach` zemin, tasarim-kurallari §5).

## Bilinmeyenler
- Yok.

## Sorular ve cevaplar (kaynaklı)
1. Kim kullanıyor? → Rıza sonrası, aktif gebeliği olmayan kullanıcı (ekran-akislari §1.3).
2. Uyarı kaydetmeyi engeller mi? → Hayır (plan.md BY1.1 adım 1, data-model §4.4).
3. TDT üst sınırı? → +280 gün (data-model §4.4, 2026-10-18 düzeltmesi).
4. Hangi tarih gönderilir? → Yalnızca seçilen; diğeri `null` (plan.md BY1.1 adım 2).
5. Tarih biçimi? → `d MMMM y`, `tr_TR` (ekran-akislari §2.6).
