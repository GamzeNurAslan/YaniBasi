# Gülbahar Çavlı — Plan

- **Alan:** Kullanıcı deneyimi ve günlük kullanım: ekran akışları, tema, ortak bileşenler, ekran görünümleri, gebelik kartı ve takvimi, ölçüm listesi ve kilo grafiği, randevu görünümleri, yerel bildirimler, hazırlık listesi görünümü, (P) PDF üretimi, release APK, sunum görselleri.
- **Sahip olduğu dosyalar** ([ANA-PLAN §7](../ANA-PLAN.md#7-ortak-dosya-sahipleri)): `lib/app/theme.dart`, `lib/core/widgets/`, `*_view.dart` dosyalarının çoğu, `lib/features/appointments/data/reminder_scheduler.dart`, `lib/features/report/data/report_pdf_builder.dart`, `docs/ui/`, `docs/sunum/`.
- **PR'larının gözden geçiricisi:** Büşra Yaşar ([ANA-PLAN §8](../ANA-PLAN.md#8-gözden-geçirme-eşleşmeleri)).
- **Ek görev:** Büşra Yaşar'ın içerik PR'larını gözden geçirirsin: her metni kaynağıyla cümle cümle karşılaştırır, onaylarsan `reviewed_by: "Gülbahar Çavlı"` ve `reviewed_on` doldurulup `status: "published"` yapılır ([karar kaydı Q14](../../open-questions.md#q14-sağlık-içeriğini-gözden-geçiren)).
- **Günlük:** [gunluk.md](gunluk.md) · **Komut:** `/durum gülbahar`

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
4. Commit ve PR başlığı `<ID>: <kısa özet>` biçimindedir (örn. `G1.1: Uygulama iskeleti`). PR şablonunu doldur. Birleştirme **Squash and merge** ile yapılır; en az **1 onay** ve **yeşil CI** gerekir.
5. **Kendi PR'ını onaylamak yok.** Gözden geçirici [ANA-PLAN §8](../ANA-PLAN.md#8-gözden-geçirme-eşleşmeleri)'deki kişidir; 24 saatte dönmezse herhangi bir ekip üyesi onaylayabilir.
6. Repoya **secret, şifre, `.env.*.json` dosyası, gerçek kişisel veya sağlık verisi girmez.** Loglara sağlık verisi, not, e-posta, token yazılmaz.
7. **Yalnızca kendi `plan.md` ve `gunluk.md` dosyanı düzenle.** (Gamze ayrıca K maddelerinde `ANA-PLAN.md` kilometre taşlarını işaretler.)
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

- [ ] **GC2.F1 — Hafta 2 ekranlarını cihazda deneme**
  - **Dal:** `chore/gc2-f1-cihaz` · **Bağımlı:** GC2.K · **Süre:** 1 saat
  - **Amaç:** GC2.1–GC2.3 yalnızca widget testleriyle doğrulandı; telefonda gezilmedi.
  - **Adımlar:**
    1. `flutter run --dart-define-from-file=.env.local.json` ile telefonda aç; yeni kullanıcıyla başlangıç formundan gebelik oluştur (BT2.3 birleşince).
    2. Ana sayfada gebelik kartı, haftalık içerik kartı; "Takvim" ve "Bu haftayı oku" düğmelerini 360 dp ve 1,3 yazı ölçeğinde dene. Taşan ya da okunmayan yer varsa ekran görüntüsü alıp ayrı görev yaz.
    3. Takvimde bu hafta vurgusu ana sayfadaki hafta ile aynı mı bak.
  - **Kabul ölçütleri:** [ ] ekranlar telefonda elle denendi · [ ] vurgulu hafta = kart haftası = içerik kartı haftası
  - **Testler:** —

- [~] **GC2.K — Hafta 2 kontrolü**
  - **Dal:** `chore/gc2k-kontrol` · **Bağımlı:** GC2.1, GC2.2, GC2.3 · **Süre:** 1 saat
  - **Adımlar:** GC1.K adımları, hafta 2 için.
  - **Kabul ölçütleri:** [x] Hafta 2 maddeleri `[x]` veya F görevi

## Hafta 3 (2–8 Kasım)

- [ ] **GC3.1 — Ölçüm listesi görünümü**
  - **Dal:** `feature/gc3-olcum-listesi` · **Bağımlı:** BT3.2, G3.2 · **Süre:** 1 gün
  - **Adımlar:**
    1. `lib/features/measurements/presentation/measurement_format.dart`: `String formatMeasurementValue(Measurement m)` → "72,5 kg", "120/80 mmHg · nabız 72", "72 atım/dk", "95 mg/dl · açlık"; `String formatMeasuredAt(DateTime local)` → "12 Kas 09:30" (`DateFormat('d MMM HH:mm', 'tr_TR')`). Sayılar `NumberFormat.decimalPattern('tr_TR')`.
    2. `measurement_list_view.dart`: `MeasurementListView({required List<Measurement> items, required MeasurementType? selectedType, required MeasurementRange selectedRange, required void Function(MeasurementType?) onTypeChanged, required void Function(MeasurementRange) onRangeChanged, required VoidCallback onAdd, required void Function(Measurement) onEdit, required Future<void> Function(Measurement) onDelete, Widget? chart})`. Üstte tür çipleri ("Tümü" + 4 tür) ve aralık çipleri; `chart` doluysa listenin üstünde; satır: tür ikonu, değer, tarih, not varsa tek satır özet; kaydırarak veya menüden sil → onay diyaloğu ("Bu ölçümü silmek istiyor musun?"). Boş durum (GC1.0 metni) + "Ölçüm ekle". FAB "+". Altta `Disclaimers.measurements`.
  - **Kabul ölçütleri:** [ ] değerler yorumsuz ve renksiz · [ ] silme onaylı
  - **Testler:** `test/unit/measurements/measurement_format_test.dart`; `test/widget/measurements/measurement_list_view_test.dart` (W5): boş durum, dört tür satırı, çip seçimi callback'i, silme onayı (Vazgeç → `onDelete` çağrılmaz).

- [ ] **GC3.2 — Kilo grafiği**
  - **Dal:** `feature/gc3-kilo-grafigi` · **Bağımlı:** G3.2, BT3.3 · **Süre:** 1 gün
  - **Adımlar:**
    1. `flutter pub add fl_chart` (`^1.2.0`).
    2. `lib/features/measurements/presentation/weight_chart.dart`: `WeightChart({required List<WeightPoint> points})`; `LineChart`: x ekseni tarih (kısa Türkçe gün/ay), y ekseni kg (virgüllü), dokununca değer + tarih. `points` boşsa `EmptyState("Grafik için kilo ölçümü ekle.")`; tek noktaysa nokta + "Grafik için en az iki ölçüm gerekli."
    3. `MeasurementListScreen`'de (BT3.3'ün dosyası; Büşra Tıraş'ı PR'a ekle) seçili tür "Tümü" veya "Kilo" iken `chart: WeightChart(points: weightSeries(items))` ver. Liste ve grafik **aynı** filtrelenmiş listeden beslenir.
  - **Kabul ölçütleri:** [ ] liste ve grafik aynı aralığı gösteriyor · [ ] boş ve tek nokta durumları
  - **Testler:** widget testi: boş, tek nokta, üç nokta (`LineChart` bulunur).

- [ ] **GC3.K — Hafta 3 kontrolü**
  - **Dal:** `chore/gc3k-kontrol` · **Bağımlı:** GC3.1, GC3.2 · **Süre:** 1 saat
  - **Adımlar:** GC1.K adımları, hafta 3 için.
  - **Kabul ölçütleri:** [ ] Hafta 3 maddeleri `[x]` veya F görevi

## Hafta 4 (9–15 Kasım)

- [ ] **GC4.1 — Randevu görünümleri**
  - **Dal:** `feature/gc4-randevu-gorunumleri` · **Bağımlı:** BT4.2, G4.1 · **Süre:** 1,5 gün
  - **Adımlar:**
    1. `lib/features/appointments/domain/appointment_validators.dart`: `titleError` (1–120), `doctorNameError` (≤ 120), `locationError` (≤ 200), `notesError` (≤ 2000), `scheduledAtWarning(DateTime at, DateTime now)` (geçmişse "Bu tarih geçmişte. Geçmiş bir randevuyu kaydediyorsan sorun yok.").
    2. `appointment_list_view.dart`: `AppointmentListView({required List<Appointment> upcoming, required List<Appointment> past, required void Function(Appointment) onOpen, required VoidCallback onAdd})`; "Yaklaşan" ve "Geçmiş" bölümleri; durum rozeti (Planlandı / Tamamlandı / İptal edildi; renk + metin); boş durum.
    3. `appointment_form_view.dart`: `AppointmentFormView({required DateTime now, AppointmentInput? initial, required Future<void> Function(AppointmentInput) onSubmit, bool isSubmitting = false, String? errorMessage, bool notificationsDenied = false})`; başlık, tarih + saat seçicileri (Türkçe), doktor adı, yer, notlar, hatırlatma seçimi (`reminderOffsetOptions` + etiketleri, G4.1); altında "Hatırlatma yaklaşık zamanda gelir." ve `notificationsDenied` ise `InfoBanner` "Bildirim izni kapalı; hatırlatma gönderilemez. Ayarlardan açabilirsin."
    4. `appointment_detail_view.dart`: `AppointmentDetailView({required Appointment appointment, required Widget questionsSection, required VoidCallback onEdit, required Future<void> Function(AppointmentStatus) onChangeStatus, required Future<void> Function() onDelete})`; bilgi kartı, "Tamamlandı olarak işaretle" / "İptal et" (onaylı), silme onayı ("Randevu ve soruları silinecek."), iptal edilmişse sorular salt okunur.
  - **Kabul ölçütleri:** [ ] 14:00 seçilen randevu 14:00 görünüyor · [ ] Riverpod/Supabase importu yok
  - **Testler:** `test/unit/appointments/appointment_validators_test.dart` (U4); görünümler için widget testleri (liste bölümleri, form doğrulama, durum değiştirme onayı).

- [ ] **GC4.2 — Yerel bildirimler**
  - **Dal:** `feature/gc4-bildirimler` · **Bağımlı:** G4.1, BT4.2 · **Süre:** 2 gün
  - **Adımlar:**
    1. `flutter pub add flutter_local_notifications timezone flutter_timezone` (sürümler: `^22.3.2`, `^0.11.2`, `^5.1.1`; 23.x ön sürümüne geçme).
    2. `android/app/build.gradle.kts`: `compileOptions { isCoreLibraryDesugaringEnabled = true … }`, `dependencies { coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4") }`; `compileSdk` en az 35 (`flutter.compileSdkVersion` daha düşükse `compileSdk = 35`).
    3. `AndroidManifest.xml`: paket README'sindeki "Scheduled notifications" bölümüne göre `RECEIVE_BOOT_COMPLETED` izni ve `ScheduledNotificationReceiver` + `ScheduledNotificationBootReceiver` (BOOT_COMPLETED, MY_PACKAGE_REPLACED, QUICKBOOT_POWERON intent filtreleri). **`SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM` ekleme.** Android 13+ izni (`POST_NOTIFICATIONS`) README'ye göre.
    4. `lib/features/appointments/data/reminder_scheduler.dart`:
       ```dart
       class ReminderScheduler {
         Future<void> init();                          // tz.initializeTimeZones(); yerel saat dilimi flutter_timezone ile; kanal 'appointments' ("Randevu hatırlatmaları")
         Future<bool> requestPermission();             // Android 13+ izin; reddedilirse false, hata fırlatmaz
         Future<bool> areNotificationsEnabled();
         Future<void> schedule({required String appointmentId, required DateTime at, required DateTime scheduledAtLocal});
         Future<void> cancel(String appointmentId);
         Future<void> cancelAll();
         Future<void> rescheduleAll(List<Appointment> appointments, {required DateTime now}); // önce cancelAll, sonra reminderTimeFor != null olanları kurar
       }
       int notificationIdFor(String uuid) => int.parse(uuid.replaceAll('-', '').substring(0, 8), radix: 16) & 0x7fffffff;
       ```
       - Zamanlama `zonedSchedule` + `androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle` (paket 22.x API'sine göre; README örneğine bak).
       - Metin **nötr**: başlık "Yanıbaşı", gövde "Yaklaşan randevun var: 14:00". Doktor adı, konum, not, başlık **yok** (M4.2 bunu ayrı fonksiyona taşıyacak).
       - `reminderSchedulerProvider` ve testler için `FakeReminderScheduler` (`test/fakes/`).
    5. Senkronizasyon `reminder_sync.dart`: `reminderSyncProvider`: `upcomingAppointmentsProvider`'ı dinler, her değişimde `rescheduleAll`; `currentUserIdProvider` `null` olunca `cancelAll`. `AppShell`'de (Gamze'nin dosyası) `ref.watch(reminderSyncProvider)`. Uygulama açılışında `init()`; izin ilk randevu kaydında istenir.
    6. Gerçek cihazda dene: 2 dakika sonrasına randevu + "1 saat önce" yerine geçici test için kısa ofset (yalnızca yerel denemede, commit'leme); telefonu yeniden başlat → bildirim yine geliyor; izni reddet → uygulama çalışıyor; çıkış yap → bildirim gelmiyor. Sonuçları `docs/test-kayitlari/cihaz-hafta4.md`'ye yaz (cihaz, Android sürümü, üretici pil ayarı).
  - **Kabul ölçütleri:** [ ] bildirim gerçek cihazda geliyor · [ ] yeniden başlatma sonrası geliyor · [ ] izin reddinde çökme yok · [ ] çıkışta iptal · [ ] exact alarm izni yok
  - **Testler:** `test/unit/appointments/notification_id_test.dart` (aynı UUID → aynı kimlik, 31 bit sınırı); `test/unit/appointments/reminder_sync_test.dart` (fake scheduler: liste değişince `rescheduleAll`, kullanıcı `null` olunca `cancelAll`).
  - **Referans:** [ADR-007](../../adr/ADR-007-external-integrations.md#bildirim-davranışı-mvp), [security-and-privacy §6.5](../../security-and-privacy.md#65-bildirim-içeriği)

- [ ] **GC4.3 — Hazırlık listesi görünümü**
  - **Dal:** `feature/gc4-hazirlik-listesi` · **Bağımlı:** BT4.3 · **Süre:** 1 gün
  - **Adımlar:** `lib/features/checklist/presentation/checklist_view.dart`: `ChecklistView({required List<ChecklistEntry> entries, required Map<String, String> groupTitles, required Future<void> Function(String key, bool done) onToggle})` (`StatefulWidget`). Grup başlıkları, üstte ilerleme ("12/30 hazır" + çubuk). **İyimser işaretleme:** dokununca yerel durumda hemen işaretle, `onToggle`'ı bekle; hata fırlatırsa işareti geri al ve SnackBar "Kaydedilemedi, tekrar dene."
  - **Kabul ölçütleri:** [ ] hata olunca işaret geri alınıyor · [ ] ilerleme doğru
  - **Testler:** `test/widget/checklist/checklist_view_test.dart` (W7): işaretle → ilerleme artar; `onToggle` hata fırlatınca işaret geri alınır ve mesaj görünür.

- [ ] **GC4.K — Hafta 4 kontrolü (gerçek cihaz)**
  - **Dal:** `chore/gc4k-kontrol` · **Bağımlı:** GC4.1, GC4.2, GC4.3 · **Süre:** 2 saat
  - **Adımlar:** GC1.K adımları, hafta 4 için; ek olarak **gerçek Android cihazda** [testing-strategy §6.1](../../testing-strategy.md#61-manuel-cihaz-kontrolleri-gerçek-android-cihaz) bildirim maddeleri.
  - **Kabul ölçütleri:** [ ] Hafta 4 maddeleri `[x]` veya F görevi · [ ] cihaz kaydı yazıldı

## Hafta 5 (16–22 Kasım): Rapor (paket P)

- [ ] **GC5.1 (P) — Rapor önizleme görünümü**
  - **Dal:** `feature/gc5-rapor-onizleme` · **Bağımlı:** G5.1 · **Süre:** 1 gün
  - **Adımlar:** `lib/features/report/presentation/report_preview_view.dart`: `ReportPreviewView({required ReportData data, required VoidCallback onShare, bool isGenerating = false})`. Flutter widget'larıyla PDF'in aynısı: başlık "Yanıbaşı kişisel kayıt özeti", oluşturma tarihi, ad (varsa), gebelik haftası ve TDT, seçilen aralık, ölçüm tablosu (tarih, tür, değer), randevular ve sorular/notlar, alt bilgi "Bu rapor kişisel kayıtlardan oluşturulmuştur, tıbbi değerlendirme içermez." `data.isEmpty` → `EmptyState("Bu aralıkta kayıt yok.")`, paylaş düğmesi devre dışı.
  - **Kabul ölçütleri:** [ ] e-posta ve kullanıcı kimliği görünmüyor · [ ] yorum/renk yok
  - **Testler:** widget testi: boş ve dolu rapor.

- [ ] **GC5.2 (P) — PDF üretimi ve paylaşım**
  - **Dal:** `feature/gc5-pdf` · **Bağımlı:** GC5.1, BT5.2 · **Süre:** 1,5 gün
  - **Adımlar:**
    1. `flutter pub add pdf share_plus path_provider` (`pdf` 3.13.1, `share_plus` 13.3.1).
    2. Noto Sans Regular ve Bold TTF dosyalarını (Google Fonts, SIL Open Font License) `assets/fonts/NotoSans-Regular.ttf`, `assets/fonts/NotoSans-Bold.ttf` olarak ekle; lisans metnini `assets/fonts/OFL.txt` olarak koy; `pubspec.yaml` assets'e `- assets/fonts/`.
    3. `lib/features/report/data/report_pdf_builder.dart`: `Future<Uint8List> buildReportPdf(ReportData data, {required pw.Font regular, required pw.Font bold})` — `pw.Document` + `pw.MultiPage`, içerik GC5.1 ile aynı sıra; tablo için `pw.TableHelper.fromTextArray`. Fontlar çağıran tarafta `rootBundle.load` ile yüklenir (`pw.Font.ttf(byteData)`).
    4. `report_share.dart`: `Future<void> shareReportPdf(Uint8List bytes, {required DateTime now})`: dosyayı geçici klasöre yaz ve `SharePlus.instance.share(ShareParams(files: [XFile(path, mimeType: 'application/pdf')]))` (share_plus 13 API'si; README'ye bak). Dosya adı, diyalog ve silme M5.1'de eklenir.
    5. `ReportPreviewScreen`'de (BT5.2'nin dosyası) `onShare` → PDF üret → paylaş; üretim sırasında `isGenerating`.
  - **Kabul ölçütleri:** [ ] Türkçe karakterler (ğ, ş, ı, İ, ö, ü, ç) PDF'te doğru · [ ] paylaşımı kullanıcı başlatıyor · [ ] dosya sunucuya gönderilmiyor
  - **Testler:** `test/unit/report/report_pdf_builder_test.dart`: fontları `File('assets/fonts/…').readAsBytesSync()` ile yükle; çıktı `%PDF` ile başlıyor; boş rapor da PDF üretiyor.

- [ ] **GC5.K — Hafta 5 kontrolü**
  - **Dal:** `chore/gc5k-kontrol` · **Bağımlı:** G5.0 · **Süre:** 1 saat
  - **Adımlar:** GC1.K adımları, hafta 5 için. P ertelendiyse GC5.1/GC5.2 `[-]`.
  - **Kabul ölçütleri:** [ ] Hafta 5 maddeleri `[x]`/`[-]`

## Hafta 6 (23–29 Kasım)

- [ ] **GC6.1 — Arayüz cilası**
  - **Dal:** `feature/gc6-arayuz-cilasi` · **Bağımlı:** G5.0 · **Süre:** 2 gün
  - **Adımlar:** Her ekranı GC1.0 belgesiyle karşılaştır: metinler, boş ve hata durumları, onay diyalogları, geri tuşu davranışı (kaydedilmemiş form → "Değişiklikler kaydedilmesin mi?"), klavye alanları kapatmıyor, 360 dp genişlik, yazı ölçeği 1.3, dokunma alanları ≥ 48 dp, ikon butonlarında `tooltip`. Bulduğun her sorunu düzelt (başkasının dosyasıysa sahibini PR'a ekle).
  - **Kabul ölçütleri:** [ ] GC1.0'daki her ekran kontrol edildi (belgede ✓)
  - **Testler:** mevcut widget testleri yeşil; gerekiyorsa yeni test.

- [ ] **GC6.2 — Cihaz testleri**
  - **Dal:** `test/gc6-cihaz-testleri` · **Bağımlı:** GC6.1 · **Süre:** 1 gün
  - **Adımlar:** En az iki farklı Android cihazda (veya bir cihaz + bir emülatör) **release APK** ile [testing-strategy §6.1](../../testing-strategy.md#61-manuel-cihaz-kontrolleri-gerçek-android-cihaz) listesinin tamamı; sonuçlar `docs/test-kayitlari/cihaz-hafta6.md` (cihaz, Android sürümü, madde, sonuç, not); hatalar GitHub Issue.
  - **Kabul ölçütleri:** [ ] liste eksiksiz · [ ] kritik hata yok veya issue açıldı

- [ ] **GC6.K — Hafta 6 kontrolü**
  - **Dal:** `chore/gc6k-kontrol` · **Bağımlı:** GC6.1, GC6.2 · **Süre:** 1 saat
  - **Adımlar:** Açtığın issue'ların durumu; günlüğe özet.
  - **Kabul ölçütleri:** [ ] kritik/yüksek arayüz issue'su yok

## Hafta 7 (30 Kasım – 6 Aralık)

- [ ] **GC7.1 — Son düzenlemeler ve uygulama ikonu**
  - **Dal:** `feature/gc7-son-duzenlemeler` · **Bağımlı:** GC6.K · **Süre:** 1 gün
  - **Adımlar:** Kalan küçük arayüz düzeltmeleri. Zaman kalırsa uygulama ikonu: 1024×1024 PNG tasarla; `android/app/src/main/res/mipmap-*` ikonlarını Android Studio "Image Asset" aracıyla üret (ek paket yok). Splash rengi `AppColors.background`.
  - **Kabul ölçütleri:** [ ] telefonda ikon ve ad doğru

- [ ] **GC7.2 — Release APK**
  - **Dal:** `chore/gc7-release-apk` · **Bağımlı:** GC7.1 · **Süre:** 3 saat
  - **Adımlar:** `git switch main && git pull` → `flutter clean` → `flutter build apk --release --dart-define-from-file=.env.demo.json` → `build/app/outputs/flutter-apk/app-release.apk`. Gerçek cihaza kur ([ANA-PLAN §9.6](../ANA-PLAN.md#96-release-apk-final-teslimi-ve-hocanın-kendi-telefonu)), demo hesabıyla E1–E8 adımlarını elle dene, sonuçları `docs/test-kayitlari/final-apk.md` dosyasına yaz (cihaz, Android sürümü, APK'nın SHA-256 özeti: `certutil -hashfile app-release.apk SHA256` veya `shasum -a 256`). Bu kayıt dosyası ve günlük girdisiyle PR aç (`GC7.2: Release APK denemesi`). APK'yı Gamze'ye ver (G7.3 Release'e ekler). **APK'yı repoya commit'leme.**
  - **Kabul ölçütleri:** [ ] APK temiz bir telefonda kuruluyor ve bulut demo projesine bağlanıyor · [ ] E1–E8 elle geçti

- [ ] **GC7.3 — Sunum görselleri**
  - **Dal:** `docs/gc7-sunum` · **Bağımlı:** GC7.1 · **Süre:** 4 saat
  - **Adımlar:** Demo hesabıyla (yalnızca sentetik veri) her ana ekranın ekran görüntüsü → `docs/sunum/ekranlar/<sıra>-<ekran>.png` (≤ 500 KB, gerekirse küçült); mimari diyagram ve akış görselleri `docs/sunum/`. BY7.1 kullanıcı rehberi bu görüntüleri kullanır.
  - **Kabul ölçütleri:** [ ] görüntülerde gerçek kişi verisi yok · [ ] her MVP ekranı var

- [ ] **GC7.K — Final kontrolü**
  - **Dal:** `chore/gc7k-kontrol` · **Bağımlı:** GC7.2, GC7.3 · **Süre:** 1 saat
  - **Adımlar:** Planında `[ ]` kalmadı; günlüğe proje özeti.
  - **Kabul ölçütleri:** [ ] plan kapandı
