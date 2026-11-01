# Gülbahar Çavlı — Plan

- **Alan:** Kullanıcı deneyimi ve günlük kullanım: ekran akışları, tema, ortak bileşenler, ekran görünümleri, gebelik kartı ve takvimi, ölçüm listesi ve kilo grafiği, randevu görünümleri, yerel bildirimler, hazırlık listesi görünümü, (P) PDF üretimi, release APK, sunum görselleri.
- **Sahip olduğu dosyalar** ([ANA-PLAN §7](../ANA-PLAN.md#7-ortak-dosya-sahipleri)): `lib/app/theme.dart`, `lib/core/widgets/`, `*_view.dart` dosyalarının çoğu, `lib/features/appointments/data/reminder_scheduler.dart`, `lib/features/report/data/report_pdf_builder.dart`, `docs/ui/`, `docs/sunum/`.
- **PR'larının gözden geçiricisi:** Büşra Yaşar ([ANA-PLAN §8](../ANA-PLAN.md#8-gözden-geçirme-eşleşmeleri)).
- **Ek görev:** Büşra Yaşar'ın içerik PR'larını gözden geçirirsin: her metni kaynağıyla cümle cümle karşılaştırır, onaylarsan `reviewed_by: "Gülbahar Çavlı"` ve `reviewed_on` doldurulup `status: "published"` yapılır ([karar kaydı Q14](../../open-questions.md#q14-sağlık-içeriğini-gözden-geçiren)).
- **Günlük:** [gunluk.md](gunluk.md)
- **Durum (2026-11-01):** Açık görevlerin hepsi devredildi; dağılım [ANA-PLAN §2.2](../ANA-PLAN.md#22-gülbaharın-görevlerinin-dağılımı). Kimlikler değişmedi. Bu dosya kayıt olarak kalır, `/durum` buradan iş seçmez.

---

## Çalışma kuralları (herkes için aynı)

1. **`main` dalına doğrudan push YOK.** Her görev, planda yazan dalda yapılır ve Pull Request ile birleştirilir. `pre-push` kancası ve GitHub dal koruması bunu engeller.
2. Her görevden önce:
   ```bash
   git switch main && git pull
   git switch -c <plandaki dal>
   ```
   Dal zaten varsa: `git switch <dal> && git fetch origin && git rebase origin/main`.
3. Push'tan önce:
   ```bash
   dart format lib test
   flutter analyze          # "No issues found!" olmalı
   flutter test             # hepsi geçmeli
   # supabase/ değiştiyse ek olarak:
   supabase db reset && supabase test db
   ```
4. Commit ve PR başlığı `<ID>: <kısa özet>` biçimindedir (örn. `G1.1: Uygulama iskeleti`). PR şablonunu doldur. CI yeşil olunca PR'ı sahibi **squash** ile birleştirir ([.claude/CLAUDE.md](../../../.claude/CLAUDE.md) kural 1).
5. **Onay beklenmez.** Gözden geçirici ([ANA-PLAN §8](../ANA-PLAN.md#8-gözden-geçirme-eşleşmeleri)) sonradan bulgu açarsa düzeltme yeni PR ile yapılır. Tek istisna içerik: yazandan farklı biri incelemeden `published` yapılmaz.
6. Repoya **secret, şifre, `.env.*.json` dosyası, gerçek kişisel veya sağlık verisi girmez.** Loglara sağlık verisi, not, e-posta, token yazılmaz.
7. **Yalnızca kendi `plan.md` ve `gunluk.md` dosyanı düzenle.** (Gamze ayrıca K maddelerinde `ANA-PLAN.md` kilometre taşlarını işaretler; devraldığın görevin satırını sahibinin planında da işaretlersin.)
   - **Kimse kimseyi beklemez:** bir iş, sahibi şu an yapamadığı için bekliyorsa `/durum <adın> <ID>` ile devralabilirsin ([ANA-PLAN §2.1](../ANA-PLAN.md#21-devralma-kuralı)).
8. İşaretler: `[ ]` yapılacak · `[~]` dalda yapıldı, PR açık · `[x]` `main`'e birleşti · `[-]` iptal (nedeni günlükte).
9. Takıldığında günlüğüne "Sorun:" diye yaz ve ekip kanalına sor. Bir kararı sessizce değiştirme; gerekiyorsa ilgili belgeyi güncelleyen bir PR aç.
10. Claude Code'da **`/durum <adın>`** yazarsan (komutun bu planın başında yazar) sıradaki uygun işin seçilir, dalı açılır, iş yapılır, test edilir, plan ve günlük güncellenir, dal push edilir ve PR bağlantısı verilir. `/durum` (isimsiz) herkesin özetini gösterir.

Kod yazmadan önce [docs/kod-kaliplari.md](../../kod-kaliplari.md), ekran yapmadan önce [docs/ui/tasarim-kurallari.md](../../ui/tasarim-kurallari.md) dosyasını oku (mor tonlar, degrade ve yapay zekâ çağrıştıran tasarım yasak). Uygulanmış migration değiştirilmez; paket yalnızca planda yazan görevde eklenir.

Kod görevleri `/atdd` ile başlar (`/durum` bunu kendisi yapar): kabul ölçütleri ve hata sözleşmesi `atdd/<ID>.md` dosyasına yazılır, önce testler sonra kod. Push'tan önce `/verify`; PR'ını inceleyen kişi `/red-team <dal>` kullanabilir. Bütün komutlar: [.claude/CLAUDE.md](../../../.claude/CLAUDE.md).

---

## Görünüm kuralları (yalnızca senin için)

- **Renk, biçim ve yasaklar:** [docs/ui/tasarim-kurallari.md](../../ui/tasarim-kurallari.md). Mor/eflatun tonlar (`rose` dışında), degrade, cam/parlama efekti ve yapay zekâ çağrıştıran ikon/ifadeler **yasak**. Renkler yalnızca `AppColors` ve `colorScheme` rollerinden.

- `*_view.dart` dosyaları **veriye bağlı değildir**: Riverpod, Supabase ve repository import etmez; veriyi ve eylemleri parametre/callback olarak alır ([kod-kaliplari §2](../../kod-kaliplari.md#2-view--screen-ayrımı-paralel-çalışmanın-temeli)). Bunları `*_screen.dart` dosyalarında çoğunlukla Büşra Tıraş bağlar.
- Her görünümde ve ekranda **yükleniyor, boş, hata, veri** durumları düşünülür; asenkron veri `AsyncValueView` ile gösterilir.
- "Sen" dili, kısa cümleler. Sağlık değerleri **yorumlanmaz**: "yüksek/normal/riskli" etiketi, kırmızı/yeşil değer rengi yok ([content-strategy §5](../../content-strategy.md#5-tıbbi-sınırlar)).
- Erişilebilirlik: dokunma alanı en az 48×48 dp, yazı boyutu 1.3 ölçekte taşma yok, renk tek başına bilgi taşımaz, ikonlu butonlarda `tooltip`/`semanticsLabel`.
- Tarih biçimleri `intl` ile Türkçe: "12 Kas 09:30", "8 Ekim 2026". Ondalık ayırıcı virgül: "72,5 kg".

---

## Hafta 0 (19 Ekim, ilk gün)

- [x] **GC0.1 — Kurulum ve ilk PR**
  - **Dal:** `chore/gulbahar-baslangic` · **Bağımlı:** — · **Süre:** 2 saat
  - **Adımlar:**
    1. Flutter **3.47.7 stable** kur (gerekirse FVM: `fvm install 3.47.7 && fvm use 3.47.7`). `flutter --version` → 3.47.7.
    2. `git clone https://github.com/GamzeNurAslan/YaniBasi.git && cd YaniBasi`
    3. `git config core.hooksPath .github/hooks`
    4. `cp .env.example.json .env.local.json` (PowerShell: `Copy-Item .env.example.json .env.local.json`).
    5. `flutter pub get && flutter test` → geçmeli.
    6. Android Studio ile bir emülatör oluştur; gerçek Android telefonunda USB hata ayıklamayı aç ([ANA-PLAN §9.2](../ANA-PLAN.md#92-bir-kez-yapılacak-hazırlık-gösterimi-yapacak-kişinin-bilgisayarında)). Bildirim (GC4.2) ve APK (GC7.2) testleri gerçek telefonda yapılacak.
    7. Oku: `docs/README.md`, `docs/planlar/ANA-PLAN.md`, `docs/kod-kaliplari.md §1, §2, §7, §8`, `docs/architecture.md §3`, `docs/content-strategy.md §5`, bu plan.
    8. `gunluk.md`'ye ilk girdini ekle; commit `GC0.1: Kurulum ve günlük başlangıcı`; push; PR; Büşra Yaşar onaylasın; squash merge.
  - **Kabul ölçütleri:** [x] `flutter test` geçiyor · [x] kanca kurulu · [x] emülatör veya telefonda `flutter run` çalışıyor · [x] PR birleşti
  - **Testler:** `flutter test`
  - **Referans:** [.claude/CLAUDE.md](../../../.claude/CLAUDE.md)

## Hafta 1 (19–25 Ekim)

- [x] **GC1.0 — Ekran akışları**
  - **Dal:** `docs/gc1-ekran-akislari` · **Bağımlı:** GC0.1 · **Süre:** 1 gün
  - **Amaç:** Herkesin aynı ekranları, aynı metinleri ve aynı durumları hedeflemesi.
  - **Adımlar:** `docs/ui/ekran-akislari.md`:
    1. Gezinme haritası: [architecture §3](../../architecture.md#3-navigasyon-akışı) rotalarının hepsi, hangi ekrandan hangisine gidildiği.
    2. Her ekran için tablo satırı: rota, amaç, görünüm dosyası (`*_view.dart`), görünümü yazan / bağlayan kişi ve görev kimliği, durumlar (yükleniyor / boş / hata / veri) ve her durumda gösterilecek **metin** (ör. ölçüm listesi boş: "Henüz ölçüm eklemedin. İlk ölçümünü eklemek için + düğmesine dokun.").
    3. Ortak metin kılavuzu: "sen" dili, buton adları ("Kaydet", "Vazgeç", "Sil", "Tekrar dene"), onay diyalogları, hata mesajı biçimi.
    4. Her ekran için zemin ve vurgu renklerini [tasarım kuralları](../../ui/tasarim-kurallari.md) §1'deki sabit adlarıyla yaz.
    5. Basit tel çerçeveler (ASCII veya Figma/Excalidraw ekran görüntüsü `docs/ui/` altına PNG) — ana sayfa, ölçüm listesi, randevu detayı için.
  - **Kabul ölçütleri:** [x] bütün MVP rotaları belgede · [x] her ekranın dört durum metni yazılı
  - **Testler:** —
  - **Referans:** [mvp-scope](../../mvp-scope.md), [content-strategy §5](../../content-strategy.md#5-tıbbi-sınırlar)

- [x] **GC1.1 — Tema ve ortak bileşenler**
  - **Dal:** `feature/gc1-bilesenler` · **Bağımlı:** G1.1 · **Süre:** 1,5 gün
  - **Adımlar:**
    1. `lib/app/theme.dart` (`AppColors` ve açık `ColorScheme` G1.1'den; [tasarım kuralları](../../ui/tasarim-kurallari.md) §3'e göre): `textTheme` (başlık/gövde boyutları, `FontWeight`), `cardTheme` (elevation 0, köşe 20), `inputDecorationTheme` (dolu, yuvarlak kenar), `filledButtonTheme` (min yükseklik 48), `navigationBarTheme` (`paper` zemin, `seafoam` gösterge), `chipTheme`, `dialogTheme`, `snackBarTheme` (`ink` zemin, `cream` metin). **Palet dışına çıkma:** yeni renk gerekiyorsa önce `docs/ui/tasarim-kurallari.md` dosyasını güncelleyen bir PR aç.
    2. `lib/core/widgets/` ([kod-kaliplari §7](../../kod-kaliplari.md#7-ortak-widgetlar-gülbahar-gc11)):
       - `app_button.dart`: `AppButton({required String label, required VoidCallback? onPressed, bool isLoading = false, AppButtonVariant variant = AppButtonVariant.primary})`; `isLoading` iken devre dışı ve içinde `CircularProgressIndicator`.
       - `app_text_field.dart`: `AppTextField({required String label, TextEditingController? controller, String? Function(String?)? validator, TextInputType? keyboardType, bool obscureText = false, int? maxLength, int maxLines = 1, String? hint, TextInputAction? textInputAction, Iterable<String>? autofillHints})`; şifre alanında göster/gizle düğmesi.
       - `app_card.dart` (G1.1'deki `AppCard`'ı temaya uydur).
       - `async_value_view.dart`: `AsyncValueView<T>({required AsyncValue<T> value, required Widget Function(T data) data, bool Function(T data)? isEmpty, Widget? empty, VoidCallback? onRetry})`; `switch (value) { AsyncData(:final value) => …, AsyncError(:final error) => ErrorState(message: userMessageOf(error), onRetry: onRetry), _ => Center(child: CircularProgressIndicator()) }`. Yeniden yüklemede eski veri varsa veriyi göstermeye devam eder.
       - `empty_state.dart`: `EmptyState({required String message, IconData icon = Icons.inbox_outlined, String? actionLabel, VoidCallback? onAction})`.
       - `error_state.dart`: `ErrorState({required String message, VoidCallback? onRetry})` ("Tekrar dene").
       - `section_header.dart`: `SectionHeader({required String title, String? actionLabel, VoidCallback? onAction})`.
       - `info_banner.dart`: `InfoBanner({required String text, InfoBannerTone tone = InfoBannerTone.info})` (uyarı ve sorumluluk notları için; `warning` tonu sarı, kırmızı **yok**).
  - **Kabul ölçütleri:** [x] bileşenler Riverpod/Supabase import etmiyor (`AsyncValueView` yalnızca `flutter_riverpod`'un `AsyncValue` türünü ve `core/errors`'u kullanır) · [x] 1.3 yazı ölçeğinde taşma yok
  - **Testler:** `test/widget/core/widgets/app_button_test.dart` (`isLoading` iken dokunma callback'i çağırmaz, gösterge görünür), `async_value_view_test.dart` (dört durum + `onRetry`), `empty_state_test.dart`, `error_state_test.dart`, `app_text_field_test.dart` (şifre göster/gizle). Ölçek testi: `MediaQuery(data: MediaQueryData(textScaler: TextScaler.linear(1.3)))` altında `tester.takeException()` null.
  - **Referans:** [kod-kaliplari §7](../../kod-kaliplari.md#7-ortak-widgetlar-gülbahar-gc11)

- [x] **GC1.2 — Auth, profil ve ana sayfa görünümleri**
  - **Dal:** `feature/gc1-gorunumler` · **Bağımlı:** GC1.1 · **Süre:** 2 gün
  - **Adımlar:**
    1. `lib/features/auth/domain/auth_validators.dart`: `emailError(String?)` ("E-posta adresini yaz." / "Geçerli bir e-posta adresi gir."; basit `^[^@\s]+@[^@\s]+\.[^@\s]+$`), `passwordError(String?)` (en az 8 karakter: "Şifre en az 8 karakter olmalı."), `passwordConfirmError(String? password, String? confirm)` ("Şifreler aynı değil."), `displayNameError(String?)` (boş: "Adını yaz."; 50'den uzun: "Ad en fazla 50 karakter olabilir."; `trim` sonrası).
    2. `lib/features/auth/presentation/sign_in_view.dart`: `SignInView({required Future<void> Function(String email, String password) onSubmit, required VoidCallback onGoToSignUp, required VoidCallback onForgotPassword, bool isSubmitting = false, String? errorMessage})`. E-posta + şifre, "Giriş yap", "Hesabın yok mu? Kayıt ol", "Şifremi unuttum". `autofillHints`.
    3. `sign_up_view.dart`: `SignUpView({required Future<void> Function(String displayName, String email, String password) onSubmit, required VoidCallback onGoToSignIn, bool isSubmitting = false, String? errorMessage})`. Ad, e-posta, şifre, şifre tekrar; üstte `InfoBanner(text: Disclaimers.studentProject, tone: warning)`.
    4. `reset_password_view.dart`: `ResetPasswordView({required bool codeSent, required String email, required Future<void> Function(String email) onSendCode, required Future<void> Function(String code, String newPassword) onConfirm, required VoidCallback onResendCode, required VoidCallback onBackToSignIn, bool isSubmitting = false, String? errorMessage, String? infoMessage})`. `codeSent == false`: e-posta + "Kod gönder". `codeSent == true`: 6 haneli kod (`TextInputType.number`, `maxLength: 6`), yeni şifre, tekrar, "Şifremi güncelle", "Kodu tekrar gönder". Görünüm, BT1.3'teki `PasswordResetStep` türünü bilmez; Büşra Tıraş BT1.4'te `codeSent: state.step != PasswordResetStep.enterEmail` olarak bağlar.
    5. `lib/features/profile/presentation/profile_view.dart`: `ProfileView({String? displayName, String? email, required bool hasConsent, DateTime? consentAt, required Future<void> Function(String name) onSaveDisplayName, VoidCallback? onEditPregnancy, VoidCallback? onWithdrawConsent, required Widget signOutButton})`. Ad düzenleme (kalem → alan → Kaydet), e-posta salt okunur, "Açık rıza: 20 Ekim 2026'da verildi", "Gebelik bilgilerini düzenle", `Disclaimers.general`.
    6. `lib/features/home/presentation/home_view.dart`: `HomeView({String? displayName, Widget? pregnancySection, Widget? weeklyContentSection, Widget? appointmentSection, Widget? checklistSection, VoidCallback? onOpenDangerSigns})`. Üstte "Merhaba, {ad}" (ad yoksa "Merhaba"); bölümler `null` ise gösterilmez; altta "Ne zaman hemen yardım almalısın?" kartı (`onOpenDangerSigns`). **Sahte veri yok.**
  - **Kabul ölçütleri:** [x] görünümlerde Riverpod/Supabase importu yok · [x] kayıt ekranında öğrenci projesi uyarısı · [x] ana sayfada sabit ad veya hafta yok
  - **Testler:** `test/unit/auth/auth_validators_test.dart`; `test/widget/auth/sign_in_view_test.dart` (W2: boş/geçersiz e-posta, kısa şifre, gönderimde buton devre dışı, `errorMessage` görünür), `sign_up_view_test.dart` (uyarı görünür, şifre tekrar uyuşmazlığı), `reset_password_view_test.dart` (iki adım), `test/widget/home/home_view_test.dart` (ad var/yok, bölüm `null` iken gizli).
  - **Referans:** [karar kaydı Q4, Q5](../../open-questions.md), [kod-kaliplari §2](../../kod-kaliplari.md#2-view--screen-ayrımı-paralel-çalışmanın-temeli)

- [x] **GC1.F1 — Cihazda çalıştırma ve ekran denemesi**
  - **Dal:** `chore/gc1-f1-cihaz` · **Bağımlı:** GC1.K · **Süre:** 2 saat
  - **Amaç:** Emülatör bu makinede çöktüğü için GC0.1 ve GC1.K'nin elle yapılacak kısımları açıkta kaldı.
  - **Adımlar:**
    1. Android telefonda USB hata ayıklamayı aç ([ANA-PLAN §9.2](../ANA-PLAN.md#92-bir-kez-yapılacak-hazırlık-gösterimi-yapacak-kişinin-bilgisayarında)) ya da çalışan bir emülatör bul; `flutter devices` listesinde görünmeli.
    2. `flutter run` ile uygulamayı aç; giriş, kayıt, şifre sıfırlama, profil ve ana sayfa ekranlarını 360 dp genişlikte ve 1,3 yazı ölçeğinde gez.
    3. Taşan ya da okunmayan yer varsa ekran görüntüsü al ve ayrı görev yaz.
    4. GC0.1 `[x]` yap.
  - **Kabul ölçütleri:** [x] `flutter run` cihazda çalışıyor · [x] ekranlar 360 dp ve 1,3 ölçekte elle denendi
  - **Testler:** —

- [x] **GC1.K — Hafta 1 kontrolü**
  - **Dal:** `chore/gc1k-kontrol` · **Bağımlı:** GC1.0, GC1.1, GC1.2 · **Süre:** 1 saat
  - **Adımlar:**
    1. `git switch main && git pull && git switch -c chore/gc1k-kontrol`.
    2. GC1.0–GC1.2 kabul ölçütlerini `main` üzerinde dene; emülatörde giriş, kayıt, şifre sıfırlama ekranlarını küçük ekranda (360 dp) ve 1.3 yazı ölçeğinde aç.
    3. `flutter analyze && flutter test`; eksikler için `GC1.F1 — …`; günlüğe haftalık özet.
  - **Kabul ölçütleri:** [x] Hafta 1 maddeleri `[x]` veya F görevi

## Hafta 2 (26 Ekim – 1 Kasım)

- [x] **GC2.1 — Gebelik ilerleme kartı**
  - **Dal:** `feature/gc2-gebelik-karti` · **Bağımlı:** G2.2 · **Süre:** 1 gün
  - **Adımlar:**
    1. `lib/features/pregnancy/presentation/pregnancy_progress_card.dart`: `PregnancyProgressCard({required GestationalAge age, VoidCallback? onOpenWeek, VoidCallback? onOpenCalendar})`.
       - Ana satır: "24 hafta 3 gün" (`weeks`/`days`); hafta 42'den büyükse sayı yerine durum metni.
       - "2. trimester"; "Tahmini doğuma 110 gün"; TDT "8 Ekim 2026" ve kaynağı ("doktorunun verdiği tarih" / "son adet tarihine göre").
       - `LinearProgressIndicator(value: (gaDays / 280).clamp(0, 1))` + `Semantics` etiketi.
       - `isPastDue`: "Tahmini tarih 3 gün önceydi."; `isBeyond42Weeks`: `InfoBanner` "Tahmini doğum tarihi geçti. Bilgilerini güncelle ya da gebelik takibini sonlandır." Negatif sayaç gösterilmez.
       - Altta küçük yazıyla `Disclaimers.estimate`.
    2. `HomeScreen`'de (G2.2'nin dosyası) `pregnancySection` olarak bu kartı ver; `onOpenWeek` → `/ana-sayfa/hafta/<weeks>`, `onOpenCalendar` → `/ana-sayfa/takvim` (rotalar henüz yoksa callback'i `null` bırak).
  - **Kabul ölçütleri:** [x] değerler `GestationalAge`'den, kartta hesap yok · [x] TDT günü, sonrası ve 42 hafta sonrası durumları doğru
  - **Testler:** `test/widget/pregnancy/pregnancy_progress_card_test.dart`: 0+0, 24+3, TDT günü (40+0, "Tahmini doğuma 0 gün" yerine "Tahmini doğum tarihi bugün"), TDT+3, gaDays 300.
  - **Referans:** [data-model §4.4](../../data-model.md#44-girdi-doğrulama-uygulama-tarafı)

- [x] **GC2.2 — Gebelik takvimi**
  - **Dal:** `feature/gc2-gebelik-takvimi` · **Bağımlı:** G2.2, BY2.2 · **Süre:** 1 gün
  - **Adımlar:**
    1. `lib/features/pregnancy/presentation/pregnancy_calendar_view.dart`: `PregnancyCalendarView({required int currentWeek, required void Function(int week) onOpenWeek})`; 1–40. haftalar ızgara (`GridView`, 5 sütun), trimester başlıkları, geçmiş haftalar soluk, mevcut hafta vurgulu (renk + kalın + "Bu hafta" `Semantics`).
    2. `pregnancy_calendar_screen.dart` (`ConsumerWidget`): `pregnancySummaryProvider` + `AsyncValueView`; `onOpenWeek` → `context.push('/ana-sayfa/hafta/$week')`. Router: `/ana-sayfa/takvim`.
  - **Kabul ölçütleri:** [x] vurgulu hafta ana sayfa kartıyla aynı (ikisi de `age.weeks`) · [x] dokununca hafta detayı açılıyor
  - **Testler:** widget testi: `currentWeek: 24` vurgulu; dokunma `onOpenWeek(24)`.

- [x] **GC2.3 — Ana sayfa haftalık içerik kartı**
  - **Dal:** `feature/gc2-icerik-karti` · **Bağımlı:** BY2.2, G2.2 · **Süre:** 4 saat
  - **Adımlar:** `lib/features/content/presentation/weekly_content_card.dart`: `WeeklyContentCard({required int week, WeekContent? content, required VoidCallback onOpen})`; yayımlanmış içerik varsa başlık + `baby` metninin ilk ~120 karakteri + "Devamını oku"; yoksa "{hafta}. hafta için içerik hazırlanıyor." `HomeScreen`'de `weeklyContentSection` olarak `weeklyContentProvider` + `pregnancySummaryProvider` ile bağla.
  - **Kabul ölçütleri:** [x] ana sayfadaki hafta = kartın haftası = detay ekranının haftası
  - **Testler:** widget testi: içerik var / taslak / yok.

- [x] **GC2.F1 — Hafta 2 ekranlarını cihazda deneme**
  - **Dal:** `chore/gc2-f1-cihaz` · **Bağımlı:** GC2.K · **Süre:** 1 saat
  - **Amaç:** GC2.1–GC2.3 yalnızca widget testleriyle doğrulandı; telefonda gezilmedi.
  - **Adımlar:**
    1. `flutter run --dart-define-from-file=.env.local.json` ile telefonda aç; yeni kullanıcıyla başlangıç formundan gebelik oluştur (BT2.3 birleşince).
    2. Ana sayfada gebelik kartı, haftalık içerik kartı; "Takvim" ve "Bu haftayı oku" düğmelerini 360 dp ve 1,3 yazı ölçeğinde dene. Taşan ya da okunmayan yer varsa ekran görüntüsü alıp ayrı görev yaz.
    3. Takvimde bu hafta vurgusu ana sayfadaki hafta ile aynı mı bak.
  - **Kabul ölçütleri:** [x] ekranlar telefonda elle denendi · [x] vurgulu hafta = kart haftası = içerik kartı haftası
  - **Testler:** —

- [x] **GC2.K — Hafta 2 kontrolü**
  - **Dal:** `chore/gc2k-kontrol` · **Bağımlı:** GC2.1, GC2.2, GC2.3 · **Süre:** 1 saat
  - **Adımlar:** GC1.K adımları, hafta 2 için.
  - **Kabul ölçütleri:** [x] Hafta 2 maddeleri `[x]` veya F görevi

## Hafta 3 (2–8 Kasım)

- [-] **GC3.1 — Ölçüm listesi görünümü** → devredildi: [Gamze](../gamze/plan.md)
- [-] **GC3.2 — Kilo grafiği** → devredildi: [Gamze](../gamze/plan.md)
- [-] **GC3.K — Hafta 3 kontrolü** → kontrolü G3.K'ye katıldı
## Hafta 4 (9–15 Kasım)

- [-] **GC4.1 — Randevu görünümleri** → devredildi: [Büşra Yaşar](../busra-yasar/plan.md)
- [-] **GC4.2 — Yerel bildirimler** → devredildi: [Meyrem](../meyrem/plan.md)
- [-] **GC4.3 — Hazırlık listesi görünümü** → devredildi: [Büşra Yaşar](../busra-yasar/plan.md)
- [-] **GC4.K — Hafta 4 kontrolü (gerçek cihaz)** → kontrolü BY4.K'ye, cihaz denemesi M4.K'ye katıldı
## Hafta 5 (16–22 Kasım): Rapor (paket P)

- [-] **GC5.1 (P) — Rapor önizleme görünümü** → devredildi: [Gamze](../gamze/plan.md)
- [-] **GC5.2 (P) — PDF üretimi ve paylaşım** → devredildi: [Meyrem](../meyrem/plan.md)
- [-] **GC5.K — Hafta 5 kontrolü** → kontrolü G5.K ve M5.K'ye katıldı
## Hafta 6 (23–29 Kasım)

- [-] **GC6.1 — Arayüz cilası** → devredildi: [Büşra Tıraş](../busra-tiras/plan.md)
- [-] **GC6.2 — Cihaz testleri** → devredildi: [Büşra Yaşar](../busra-yasar/plan.md)
- [-] **GC6.K — Hafta 6 kontrolü** → kontrolü BT6.K ve BY6.K'ye katıldı
## Hafta 7 (30 Kasım – 6 Aralık)

- [-] **GC7.1 — Son düzenlemeler ve uygulama ikonu** → devredildi: [Büşra Tıraş](../busra-tiras/plan.md)
- [-] **GC7.2 — Release APK** → devredildi: [Gamze](../gamze/plan.md)
- [-] **GC7.3 — Sunum görselleri** → devredildi: [Büşra Yaşar](../busra-yasar/plan.md)
- [-] **GC7.K — Final kontrolü** → kontrolü G7.K'ye katıldı