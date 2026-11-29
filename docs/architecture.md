# Mimari Genel Bakış

- **Durum:** Accepted (2026-10-18; ekip ilk toplantıda itiraz ederse güncellenir)
- **Tarih:** 2026-10-17
- **İlgili ADR'ler:** [ADR-001](adr/ADR-001-architecture-and-backend.md), [ADR-002](adr/ADR-002-state-management-and-routing.md), [ADR-003](adr/ADR-003-data-access-and-data-models.md)

Bu belge üst düzey bir özettir. Kararların gerekçeleri ilgili ADR'lerde, ayrıntılar ise konu belgelerinde yer alır.

---

## 1. Mevcut durum (2026-11-19)

Yanıbaşı, Android öncelikli bir Flutter uygulamasıdır. Uygulama doğrudan
Supabase Auth ve PostgreSQL/RLS ile konuşur; ayrı bir Node.js veya REST API
katmanı yoktur. Gerçek kaynak kodu, migration'lar, pgTAP testleri ve Flutter
testleri aynı depoda tutulur.

### 1.1 Çalışan yapı

| Alan | Uygulanan durum |
|---|---|
| Uygulama | Flutter / Dart; `MaterialApp.router`, Türkçe (`tr_TR`) yerelleştirme ve Material 3 tema |
| Durum | Riverpod 3; `Provider`, `Notifier` ve `AsyncNotifier`; testte `ProviderScope(overrides:)` |
| Yönlendirme | `go_router` + `StatefulShellRoute.indexedStack`; dört alt sekme |
| Kimlik / veri | Supabase Auth, PostgreSQL, RLS, migration'lar ve pgTAP |
| Yerel içerik | `assets/content/`, `assets/checklists/`, Noto Sans fontları |
| Rapor | Cihazda PDF üretimi ve kullanıcı başlatmalı paylaşım |
| Bildirim | Randevular için cihaz içi zamanlama; çıkışta tüm bildirimler iptal edilir |
| Test | Birim, widget, yerel Supabase/pgTAP ve Android emülatöründe E1–E8 entegrasyon testi |

Başlatma `bootstrap()` içindedir: Flutter bağlamı ve Türkçe tarih biçimi
hazırlanır, `SUPABASE_URL` ile `SUPABASE_PUBLISHABLE_KEY` doğrulanır,
Supabase bir kez başlatılır ve uygulama `ProviderScope` içinde açılır.
Yapılandırma hatası uygulamayı çöktürmek yerine `ConfigErrorApp` ile gösterilir.

### 1.2 Gerçek `lib/` dizin ağacı

```text
lib/
  main.dart
  main_gorunumler.dart
  app/
    app.dart
    app_shell.dart
    bootstrap.dart
    config_error_app.dart
    redirect.dart
    router.dart
    theme.dart
  core/
    config/app_config.dart
    dates/calendar_date.dart
    errors/app_failure.dart
    supabase/supabase_providers.dart
    time/clock.dart
    widgets/
      app_button.dart
      app_card.dart
      app_text_field.dart
      async_value_view.dart
      empty_state.dart
      error_state.dart
      info_banner.dart
      section_header.dart
      unsaved_changes_scope.dart
  features/
    appointments/
      data/appointment_question_repository.dart
      data/appointment_repository.dart
      data/reminder_scheduler.dart
      domain/appointment.dart
      domain/appointment_question.dart
      domain/appointment_validators.dart
      domain/reminder_text.dart
      domain/reminder_time.dart
      presentation/appointment_actions_controller.dart
      presentation/appointment_detail_screen.dart
      presentation/appointment_detail_view.dart
      presentation/appointment_form_screen.dart
      presentation/appointment_form_view.dart
      presentation/appointment_format.dart
      presentation/appointment_list_view.dart
      presentation/appointment_questions_controller.dart
      presentation/appointment_questions_view.dart
      presentation/appointment_status_badge.dart
      presentation/appointments_providers.dart
      presentation/appointments_screen.dart
      presentation/reminder_sync.dart
    auth/
      data/auth_error_mapper.dart
      data/auth_repository.dart
      domain/auth_validators.dart
      presentation/auth_controller.dart
      presentation/auth_form_layout.dart
      presentation/password_reset_controller.dart
      presentation/reset_password_screen.dart
      presentation/reset_password_view.dart
      presentation/sign_in_screen.dart
      presentation/sign_in_view.dart
      presentation/sign_out_button.dart
      presentation/sign_up_screen.dart
      presentation/sign_up_view.dart
    checklist/
      data/checklist_repository.dart
      domain/checklist.dart
      presentation/checklist_providers.dart
      presentation/checklist_screen.dart
      presentation/checklist_view.dart
    consent/
      domain/consent_texts.dart
      presentation/consent_screen.dart
      presentation/consent_view.dart
    content/
      data/weekly_content_source.dart
      domain/disclaimers.dart
      domain/weekly_content.dart
      presentation/danger_signs_screen.dart
      presentation/week_detail_screen.dart
      presentation/week_detail_view.dart
      presentation/weekly_content_card.dart
    home/
      presentation/home_screen.dart
      presentation/home_view.dart
    measurements/
      data/measurement_repository.dart
      domain/measurement.dart
      domain/measurement_input.dart
      domain/measurement_limits.dart
      domain/measurement_series.dart
      domain/measurement_type.dart
      domain/measurement_validators.dart
      presentation/measurement_filter.dart
      presentation/measurement_form_controller.dart
      presentation/measurement_form_screen.dart
      presentation/measurement_form_view.dart
      presentation/measurement_format.dart
      presentation/measurement_list_screen.dart
      presentation/measurement_list_view.dart
      presentation/measurements_controller.dart
      presentation/weight_chart.dart
    pregnancy/
      data/pregnancy_repository.dart
      domain/gestational_age.dart
      domain/pregnancy.dart
      domain/pregnancy_validators.dart
      presentation/active_pregnancy_controller.dart
      presentation/end_pregnancy_dialog.dart
      presentation/onboarding_screen.dart
      presentation/onboarding_view.dart
      presentation/pregnancy_calendar_screen.dart
      presentation/pregnancy_calendar_view.dart
      presentation/pregnancy_edit_screen.dart
      presentation/pregnancy_progress_card.dart
      presentation/pregnancy_summary_provider.dart
    profile/
      data/profile_repository.dart
      domain/profile.dart
      presentation/profile_controller.dart
      presentation/profile_screen.dart
      presentation/profile_view.dart
      presentation/withdraw_consent_dialog.dart
    report/
      data/report_pdf_builder.dart
      data/report_share.dart
      domain/report_data.dart
      domain/report_format.dart
      presentation/report_options_screen.dart
      presentation/report_options_view.dart
      presentation/report_preview_screen.dart
      presentation/report_preview_view.dart
      presentation/report_provider.dart
    symptoms/
      data/symptom_repository.dart
      domain/symptom_input.dart
      domain/symptom_log.dart
      domain/symptom_type.dart
      domain/symptom_validators.dart
      presentation/symptom_form_screen.dart
      presentation/symptom_form_view.dart
      presentation/symptom_list_view.dart
      presentation/symptoms_controller.dart
      presentation/symptoms_screen.dart
  showcase/
    gorunum_galerisi.dart
```

### 1.3 Katman ve veri kuralları

1. Ekranlar `presentation/` altında Riverpod sağlayıcılarını izler; Supabase'i
   doğrudan çağırmaz.
2. Özellik başına somut repository'ler `data/` altındadır. Sorgular
   `guardSupabase` ile kullanıcıya gösterilebilen `AppFailure` türlerine
   dönüştürülür; hassas veri loglanmaz.
3. Saf iş kuralları ve değişmez modeller `domain/` altındadır. Örneğin
   gebelik yaşı, ölçüm doğrulama/seri işlemleri ve randevu doğrulama kuralları
   Flutter, Riverpod veya Supabase import etmez.
4. Son güvenlik ve bütünlük katmanı PostgreSQL'dir: RLS, `CHECK`, FK ve
   bileşik FK'ler. İstemci doğrulaması yalnızca kullanıcı deneyimini iyileştirir.
5. Ortak kod yalnızca birden fazla özellik kullanıyorsa `core/` altına taşınır.
   Tarih hesabı için tek kaynak `CalendarDate`, bugün için tek kaynak
   `clockProvider`dır.

---

## 2. Uygulanan mimari

```text
Flutter ekranları / görünümleri
          │ Riverpod sağlayıcıları ve controller'lar
          ▼
Özellik repository'leri ─── saf domain fonksiyonları
          │
          ▼
Supabase Auth + PostgreSQL (RLS, kısıtlar, migration'lar)

Yerel varlıklar ─── haftalık içerik, hazırlık listesi, PDF fontları
Yerel cihaz servisleri ─── randevu bildirimi, PDF paylaşımı
```

- `YanibasiApp`, `MaterialApp.router` ile uygulama kökünü kurar ve
  `reminderSyncProvider`ı izleyerek oturum değişiminde bildirimleri temizler.
- `AppShell`, `/ana-sayfa`, `/takip`, `/araclar`, `/randevular` ve `/profil` için
  `StatefulShellRoute.indexedStack` kullanır; sekme yığınları korunur.
- Yerel rapor, `report_data.dart` ile kullanıcının kendi verilerinden üretilir;
  `report_pdf_builder.dart` Noto Sans gömülü PDF üretir ve `report_share.dart`
  geçici dosyayı kullanıcı paylaşımı tamamlandığında siler.
- `AppConfig`, yalnızca publishable istemci yapılandırmasını kabul eder.
  Secret/service-role anahtarı uygulama veya test ortamına yazılmaz.
- Android birincil hedeftir. macOS eklenti kaydının son derleme doğrulaması
  macOS ortamında ayrıca yapılmalıdır.

---

## 3. Navigasyon akışı (kodla doğrulandı)

Başlangıç konumu `/ana-sayfa`dır; `redirectFor` oturum, rıza ve aktif gebelik
kapılarını uygulayarak kullanıcıyı doğru ekrana gönderir.

```text
/acilis
├─ signedOut → /giris ↔ /kayit ↔ /sifre-sifirla
└─ signedIn
   ├─ rıza yükleniyor → /acilis
   ├─ rıza yok → /riza
   ├─ gebelik yükleniyor → /acilis
   ├─ aktif gebelik yok → /baslangic
   └─ aktif gebelik var → beş sekmeli uygulama kabuğu
      ├─ /ana-sayfa
      │  ├─ /takvim
      │  ├─ /hazirlik
      │  ├─ /rapor → /rapor/onizleme
      │  ├─ /tehlike-isaretleri
      │  └─ /hafta/:hafta
      ├─ /takip
      │  ├─ /yeni, /:id
      │  └─ /belirti → /belirti/yeni
      ├─ /araclar
      │  └─ /kasilma, /tekme, /nefes, /yakin, /dogum-plani, /su, /rutin, /isimler
      ├─ /randevular
      │  ├─ /yeni
      │  └─ /:id → /:id/duzenle
      └─ /profil → /gebelik
```

Rota tam yolları sırasıyla şunlardır: `/ana-sayfa/takvim`,
`/ana-sayfa/hazirlik`, `/ana-sayfa/rapor`,
`/ana-sayfa/rapor/onizleme`, `/ana-sayfa/tehlike-isaretleri`,
`/ana-sayfa/hafta/:hafta`, `/takip/yeni`, `/takip/:id`,
`/takip/belirti`, `/takip/belirti/yeni`, `/araclar/kasilma`, `/araclar/tekme`,
`/araclar/nefes`, `/araclar/yakin`, `/araclar/dogum-plani`, `/araclar/su`,
`/araclar/rutin`, `/araclar/isimler`, `/randevular/yeni`,
`/randevular/:id`, `/randevular/:id/duzenle` ve `/profil/gebelik`tir.
`yeni` ve `belirti` statik yolları, `:id` dinamik yolundan önce tanımlanır.
Rapor önizleme seçenekleri URL'ye yazılmaz; `GoRouterState.extra` ile taşınır
ve uygulama yeniden açıldığında seçenek ekranına dönülür.

---

## 4. Gebelik yaşının hesaplanması

Hesap, `features/pregnancy/domain/gestational_age.dart` içindeki saf
`calculateGestationalAge` fonksiyonudur. Fonksiyon saat dilimi/saat farkından
etkilenmemek için tüm girdileri `CalendarDate.dateOnly` ile yalnızca tarih
olarak ele alır ve `DateTime.now()` çağırmaz.

1. Hem SAT hem doktorun TDT'si yoksa `ArgumentError` fırlatılır.
2. Doktor TDT'si verilmişse önceliklidir: `edd = dateOnly(doctorDueDate)`.
3. Aksi hâlde: `edd = addDays(dateOnly(lmpDate), 280)`.
4. `daysToEdd = daysBetween(dateOnly(today), edd)`.
5. `gaDays = 280 - daysToEdd`.
6. `weeks = gaDays ~/ 7`, `days = gaDays % 7`; gebelik başlamadan önce bu iki
   değer `0` gösterilir. Trimester sınırları 98 ve 196 gündür.

Örnek: SAT `2026-01-01`, bugün `2026-01-01` ise TDT `2026-10-08` olur.
`daysToEdd = 280`, `gaDays = 0`; sonuç **0 hafta 0 gün, 1. trimester**dir.
TDT üç gün geçtiğinde `daysToEdd = -3` ve `isPastDue = true` olur. Doktorun
verdiği TDT mevcutsa, SAT'tan hesaplanan tarih yerine her zaman o tarih
kullanılır.

---

## Ek A. 2026-10-17 ilk inceleme kaydı (tarihsel)

### A.1 İncelenen dosyalar

| Dosya / alan | Durum |
|---|---|
| `README.md` | Okundu. Özellik listesi **plan** niteliğindedir; kodda karşılığı yoktur (bkz. 1.3). |
| `pubspec.yaml`, `pubspec.lock` | Okundu. Bağımlılıklar: `flutter`, `cupertino_icons ^1.0.8`, `supabase_flutter ^2.18.3`; geliştirme: `flutter_test`, `flutter_lints ^6.0.0`. |
| `analysis_options.yaml` | Okundu. `flutter_lints` varsayılanları kullanılıyor, platform klasörleri analizden hariç tutulmuş. |
| `lib/main.dart` | Okundu (313 satır). `lib/` altındaki tek dosya. |
| `test/widget_test.dart` | Okundu. Bozuk (bkz. B3). |
| `.gitignore` | Okundu. `.env`, `.env.*`, `env.json`, `lib/supabase_config.dart` hariç tutulmuş, `!.env.example` istisnası var. |
| `android/` yapılandırması | `build.gradle.kts`, `AndroidManifest.xml` (main/debug) okundu. |
| `ios/`, `macos/`, `web/`, `windows/`, `linux/` | Varsayılan `flutter create` çıktısı. iOS dağıtım hedefi 15.0. `macos/`, `web/`, `windows/`, `linux/` 2026-10-18'de kaldırıldı. |
| `integration_test/` | **Yok.** |
| `.github/workflows/` (CI) | **Yok.** |
| `supabase/` (config, migrations, seed, testler) | **Yok.** Repoda hiçbir şema tanımı bulunmuyor. |
| `.env.example` / ortam örneği | **Yok.** |
| Proje kökündeki brif (`docs/arsiv/mimari-brif.md`) ve görev dağılımı (`docs/arsiv/gorev-dagilimi.md`) | Kullanıcının talimatı gereği bağımsız araştırma **bittikten sonra** okundu. Bulgular bölüm 4'te ve [open-questions.md](open-questions.md) içinde karşılaştırılıyor. |

Git geçmişi: 5 commit, en sonuncusu `a7ba9bd` (2026-10-13). Uygulama iskeleti `c03dd75` commit'iyle eklenmiş.

### A.2 Bulgular (öncelik sırasıyla)

| # | Öncelik | Bulgu | Etki |
|---|---|---|---|
| B1 | **Kritik** | Supabase şeması repoda yok ve bu incelemede veritabanına erişim yoktu (Supabase CLI kurulu değil, kimlik bilgisi yok, migration dosyası yok). | Mevcut tablolar, RLS ve trigger'lar **incelenemedi**. Veri modeli önerisi mevcut şemayla karşılaştırılmadan uygulanmamalı. Bkz. [data-model.md §1](data-model.md#1-mevcut-supabase-şeması). |
| B2 | **Yüksek** | `pubspec.yaml` içindeki `sdk: ^3.13.5`, Flutter 3.47.x serisini gerektiriyor. Bu makinede Flutter 3.44.7 / Dart 3.12.2 kurulu; `flutter pub get --dry-run` *"version solving failed"* hatası verdi ve Flutter 3.47.7 önerdi. | Farklı Flutter sürümü kullanan ekip üyeleri projeyi derleyemez. `flutter analyze` ve `flutter test` bu makinede çalıştırılamadı. |
| B3 | **Yüksek** · ✅ Düzeltildi 2026-10-18 | `test/widget_test.dart` var olmayan `MyApp` sınıfını ve sayaç senaryosunu test ediyordu. Artık `YanibasiApp` duman testi. | `flutter test` derleme hatasıyla düşer. CI kurulursa ilk çalıştırmada kırmızı olur. |
| B4 | **Yüksek (teslim riski)** · ✅ Düzeltildi 2026-10-18 | `android/app/src/main/AndroidManifest.xml` içinde `android.permission.INTERNET` **yoktu** (eklendi); bu izin yalnızca `debug` manifestinde bulunuyor. Flutter belgeleri, ağ kullanan uygulamaların release derlemesinde bu iznin açıkça eklenmesi gerektiğini söylüyor. | Hafta 7'de üretilecek release APK'da Supabase çağrıları başarısız olur. Sorun debug derlemede görünmez. |
| B5 | Orta | `main()` yapılandırma eksikse `runApp`'tan önce `StateError` fırlatıyor. | Uygulama açılışta çöker; kullanıcı anlamlı bir ekran görmez. Testlerde uygulama kökünü başlatmak zorlaşır. |
| B6 | Orta | Bütün UI `main.dart` içinde. Ekranlarda sabit örnek veri var: "Merhaba Zeynep", "24. haftasındasın", "6 bardak su", acil durum kartı. Rahatla / Takip / Profil ekranları yalnızca yer tutucu metin. | Gerçek işlevi olan ekran yok. README'deki *"temel profil altyapısı hazırlanmıştır"* ifadesi kodda doğrulanmadı (yalnızca veritabanını kastediyor olabilir; bkz. [open-questions.md](open-questions.md) Q1). |
| B7 | Düşük · Karar: `com.yanibasi.app` (G1.2) | `applicationId = com.example.yanibasi_app`, uygulama etiketi `yanibasi_app`, web manifest açıklaması "A new Flutter project." | Auth derin bağlantı şeması ve olası mağaza yüklemesi için kalıcı bir kimlik gerekir. Flutter belgelerine göre Play'e yüklendikten sonra `applicationId` değiştirilemez. |
| B8 | Düşük | macOS entitlements dosyalarında `com.apple.security.network.client` yok. | Yalnızca macOS hedeflenirse önem taşır; MVP hedefi Android'dir. |
| B9 | Bilgi | Supabase başlatma `String.fromEnvironment` + `--dart-define` ile yapılıyor ve `publishableKey` parametresi kullanılıyor. | **Doğru ve güncel.** `supabase_flutter` 2.18.3'te `anonKey` *deprecated*, `publishableKey` önerilen parametre. Korunmalı. |

### A.3 `main.dart` sorumlulukları

| Sorumluluk | Mevcut | Gerçek / örnek |
|---|---|---|
| Yapılandırma okuma ve doğrulama | `String.fromEnvironment`, boşsa `StateError` | Gerçek |
| Supabase başlatma | `Supabase.initialize(url, publishableKey)` | Gerçek |
| Tema | Material 3, `ColorScheme.fromSeed(0xFF466B57)`, krem arka plan | Gerçek; 2026-10-18'de yeni palete geçilmesine karar verildi ([tasarım kuralları](ui/tasarim-kurallari.md)) |
| Alt navigasyon | `StatefulWidget` + `NavigationBar` + `setState(selectedIndex)` | Gerçek; sekme durumu korunmuyor, geri tuşu ve derin bağlantı desteği yok |
| Ana sayfa | Sabit metin ve kartlar | **Örnek veri** |
| Rahatla / Takip / Profil | Yer tutucu `Text` | **Örnek** |
| Veri erişimi, iş kuralı | Yok | — |
| Auth akışı | Yok (oturum kontrolü olmadan doğrudan `MainShell` açılıyor) | — |

**Korunacaklar:** `NavigationBar` tabanlı kabuk fikri, `FeatureCard` bileşeni, `--dart-define` ve `publishableKey` ile başlatma, `.gitignore` kuralları.

**Ayrıştırılacaklar:** tema, kabuk, ekranlar ve başlatma kodu ayrı dosyalara taşınmalı (bkz. §2). Sabit örnek veriler gerçek veriye bağlanmalı ya da kaldırılmalı.

### A.4 Sürüm uyumluluğu (2026-10-17 itibarıyla kontrol edildi)

| Bileşen | Projede | Güncel durum | Not |
|---|---|---|---|
| Flutter | `pubspec.lock`: `flutter >=3.44.0`; SDK kısıtı Dart `^3.13.5` | En güncel stable 3.47 (Ağustos 2026); 3.50 Kasım 2026'da bekleniyor | Bkz. B2. Proje ortasında 3.50'ye geçilmemeli. |
| Dart | `^3.13.5` | Flutter 3.47 ile Dart 3.13 geliyor | — |
| `supabase_flutter` | 2.18.3 | 2.18.3 en güncel stable (min. Dart 3.9). 3.0.0 yalnızca `dev` ön sürümünde. | 3.x ön sürümüne geçilmemeli. |
| `flutter_riverpod` (aday) | — | 3.4.3, min. Dart 3.12 | Uyumlu. |
| `go_router` (aday) | — | 18.1.0, min. Dart 3.12, flutter.dev yayıncısı | Uyumlu. |

---

## Ek B. İlk önerilen mimari (tarihsel)

### B.1 Bileşenler

```text
┌───────────────────────────── Flutter (Android öncelikli) ─────────────────────────────┐
│  UI (screens, widgets)  →  Controller'lar (Riverpod Notifier / AsyncNotifier)          │
│                               │                                                        │
│                               ▼                                                        │
│                     Repository'ler (özellik başına)  ← saf domain fonksiyonları        │
│                               │                         (gebelik hesabı, doğrulama)    │
└───────────────────────────────┼────────────────────────────────────────────────────────┘
                                │ supabase_flutter (publishable key + kullanıcı JWT'si)
                                ▼
┌──────────────────────────────── Supabase ─────────────────────────────────────────────┐
│  Auth (e-posta/şifre)   PostgreSQL + RLS (+ açık GRANT'lar)   [Sonraki: Edge Function] │
└───────────────────────────────────────────────────────────────────────────────────────┘
Yerel varlıklar: assets/content/*.json (haftalık içerik, hazırlık listesi şablonu)
```

- Ayrı bir Node.js/REST API **yok** ([ADR-001](adr/ADR-001-architecture-and-backend.md)).
- Güvenlik sınırı veritabanıdır: RLS, kısıtlar ve bileşik yabancı anahtarlar. İstemci kontrolleri yalnızca kullanıcı deneyimi içindir ([ADR-004](adr/ADR-004-security-and-rls.md)).
- Haftalık içerik uygulamaya gömülü JSON dosyalarından gelir ([ADR-006](adr/ADR-006-content-strategy.md)).

### B.2 Dizin ağacı (MVP özelliklerine göre)

```text
lib/
  main.dart                       # yalnızca bootstrap() çağrısı
  app/
    bootstrap.dart                # yapılandırmayı doğrula, Supabase.initialize, ProviderScope, runApp
    app.dart                      # MaterialApp.router, tema, Türkçe yerelleştirme
    router.dart                   # go_router: auth redirect + StatefulShellRoute (alt sekmeler)
    theme.dart                    # AppColors + açık ColorScheme (docs/ui/tasarim-kurallari.md)
  core/
    config/app_config.dart        # dart-define okuma + doğrulama (eksikse hata ekranı)
    supabase/supabase_providers.dart         # supabaseClientProvider, authStateProvider, currentUserIdProvider
    time/clock.dart               # Clock, SystemClock, FixedClock, clockProvider ("bugün" tek kaynaktan)
    errors/app_failure.dart       # sealed AppFailure + Supabase hata eşleme
    dates/calendar_date.dart      # yalnızca-tarih yardımcıları (UTC gün farkı, 'YYYY-MM-DD')
    widgets/                      # app_button, app_text_field, app_card (yalnızca tone), icon_badge (yalnızca tone), async_value_view, empty_state, error_state, section_header, app_segmented, eyebrow, date_box, bottom_action_bar, big_circle_button, big_value_field, severity_bars, value_text, info_banner, disclaimer_text, week_ring
    storage/local_store.dart      # cihazda kullanıcıya özel anahtarlı küçük veri (araçlar, hatırlatıcı ayarları)
    notifications/notification_ids.dart  # yerel bildirim kimlik aralıkları (randevu / günlük 900000–900099)
    platform/screen_awake.dart    # nefes ekranında ekranın kararmaması (MainActivity yöntem kanalı)
  features/
    auth/
      data/auth_repository.dart
      presentation/sign_in_screen.dart, sign_up_screen.dart, auth_controller.dart
    profile/
      data/profile_repository.dart
      domain/profile.dart
      presentation/profile_screen.dart
    pregnancy/
      data/pregnancy_repository.dart
      domain/pregnancy.dart, gestational_age.dart     # saf hesaplama, birim testli
      presentation/pregnancy_form_screen.dart, pregnancy_summary_card.dart
    content/
      data/weekly_content_source.dart                 # assets/content/weekly_tr.json okur
      domain/weekly_content.dart
      presentation/week_detail_screen.dart
    measurements/
      data/measurement_repository.dart
      domain/measurement.dart, measurement_validators.dart
      presentation/measurement_list_screen.dart, measurement_form_screen.dart
    appointments/
      data/appointment_repository.dart
      domain/appointment.dart, appointment_question.dart
      presentation/appointment_list_screen.dart, appointment_detail_screen.dart
    checklist/
      data/checklist_repository.dart                  # şablon (asset) + kullanıcı ilerlemesi (DB)
      presentation/checklist_screen.dart
    home/
      presentation/home_view.dart, home_screen.dart   # gebelik + içerik + yaklaşan randevu birleşimi
    consent/
      domain/consent_texts.dart                       # rıza metni ve sürümü (2026-12-v2)
      presentation/consent_view.dart, consent_screen.dart
    symptoms/                                         # (paket S) belirti günlüğü
    report/                                           # (paket P) rapor verisi, önizleme, PDF
assets/
  content/weekly_tr.json
  checklists/hospital_bag_tr.json
supabase/                         # Supabase CLI: config.toml, migrations/, seed.sql, tests/database/
test/                             # unit/ ve widget/ alt klasörleri, test/fakes/
integration_test/                 # çekirdek uçtan uca akış (yerel Supabase'e karşı)
```

**Kurallar**

1. `main.dart` yalnızca başlatma yapar. Ekran, sorgu veya iş kuralı içermez.
2. `SupabaseClient` yalnızca `features/*/data/` altındaki repository'lerde kullanılır. Ekranlar ve controller'lar Supabase'i doğrudan çağırmaz. Kod incelemesinde bu kural kontrol edilir.
3. `domain/` klasörü yalnızca gerçek iş kuralı olan özelliklerde açılır: `pregnancy` (tarih hesabı), `measurements` (doğrulama) ve model sınıfları. Her özellik için üç katman zorunlu değildir.
4. Repository'ler somut sınıflardır. Dart'ta her sınıf örtük bir arayüz olduğu için testlerde `class FakePregnancyRepository implements PregnancyRepository` yazılabilir; ayrı soyut sınıfa gerek yoktur ([ADR-003](adr/ADR-003-data-access-and-data-models.md)).
5. `core/` yalnızca en az iki özelliğin gerçekten kullandığı kodu barındırır.
6. Ekip sahipliği özellik klasörleriyle örtüşür. Aynı dosyada çakışma riski taşıyan ortak dosyalar şunlardır: `app/router.dart`, `app/theme.dart`, `core/`, `supabase/migrations/`. Bunlar için tek bir sorumlu belirlenmesi önerilir ([open-questions.md](open-questions.md) Q12).

### B.3 Katman sorumlulukları

| Sorumluluk | Yeri |
|---|---|
| Ekranlar, widget'lar | `features/*/presentation/` |
| UI durumu (yükleniyor/hata/veri, form gönderimi) | Riverpod `AsyncNotifier` / `Notifier` ([ADR-002](adr/ADR-002-state-management-and-routing.md)) |
| Geçici, tek widget'a ait durum (açık/kapalı, seçili sekme içi filtre) | `setState` |
| İş kuralları (gebelik haftası, TDT, değer aralıkları) | `features/*/domain/` içinde saf fonksiyonlar |
| Supabase sorguları, JSON ↔ model eşleme | `features/*/data/` repository'leri |
| Veri modelleri | `features/*/domain/` içinde elle yazılmış, değişmez (immutable) sınıflar |
| Form doğrulama | Flutter `Form` + `TextFormField.validator`, kurallar `domain/*_validators.dart` içinde. Ek paket yok. |
| Veri bütünlüğü (son savunma hattı) | PostgreSQL `NOT NULL`, `CHECK`, FK, kısmi `UNIQUE`, RLS |
| Yapılandırma | `core/config/app_config.dart` (`--dart-define` / `--dart-define-from-file`) |
| Bildirimler (MVP'de varsa) | `features/appointments/data/reminder_scheduler.dart`: cihaz içi, DB'ye bağımlı değil |

### B.4 Hata yönetimi

- Repository'ler `PostgrestException`, `AuthException` ve ağ hatalarını yakalar ve sealed bir `AppFailure` türüne çevirir: `network`, `unauthorized`, `validation`, `notFound`, `unknown`.
- Kullanıcıya yalnızca Türkçe, teknik olmayan mesaj gösterilir. Örneğin *"Bağlantı kurulamadı, tekrar deneyin."* SQL hatası, token veya kayıt içeriği gösterilmez.
- Geliştirme sırasında `dart:developer` `log()` ile hata türü ve kodu yazılır. **Ölçüm değerleri, notlar, tarihler ve e-posta loglanmaz.** Release derlemede ayrıntılı log kapatılır.
- MVP'de üçüncü taraf hata izleme servisi (Sentry, Crashlytics) **kullanılmaz**, çünkü sağlık verisinin üçüncü tarafa çıkma riski taşır ([security-and-privacy.md §9](security-and-privacy.md#9-üçüncü-taraf-servisler)).
- Hatalar sessizce yutulmaz. Her `AsyncValue.error` durumu, tekrar dene seçeneği olan bir hata görünümüyle gösterilir.

### B.5 Yapılandırma ve ortamlar

- İstemcide yalnızca `SUPABASE_URL` ve `SUPABASE_PUBLISHABLE_KEY` bulunur. Bu değerler **gizli değildir**; koruma RLS'den gelir ([ADR-004](adr/ADR-004-security-and-rls.md)).
- Yöntem: `flutter run --dart-define-from-file=.env.local.json`. Kökteki `.env.example.json` örnektir ve commit'lenir; `.env.local.json` (yerel Supabase) ve `.env.demo.json` (bulut demo projesi) `.gitignore` içindeki `.env.*` kuralıyla git dışında kalır. Android emülatöründen yerel Supabase'e erişim adresi `http://10.0.2.2:54321`'dir.
- İki ortam yeterlidir: (1) Docker üzerinde **yerel Supabase**, RLS ve entegrasyon testleri için; (2) tek bir **bulut demo projesi**. Ücretsiz plan iki aktif projeyle sınırlıdır, bir hafta hareketsiz kalan projeyi duraklatır ve otomatik yedek içermez ([testing-strategy.md §7](testing-strategy.md#7-test-verisi-ve-ortam-ayrımı)).
- Eksik yapılandırmada uygulama çökmemeli, "Yapılandırma eksik" ekranı göstermelidir (B5).

---

## Ek C. İlk navigasyon taslağı (tarihsel)

```text
/acilis                     (oturum, profil ve gebelik yüklenirken bekleme ekranı)
 ├─ oturum yok → /giris ↔ /kayit ↔ /sifre-sifirla
 └─ oturum var
     ├─ geçerli rıza yok          → /riza        (M1.3)
     ├─ aktif gebelik yok         → /baslangic   (BT2.3: ad + SAT veya doktor TDT'si)
     └─ hepsi tamam → StatefulShellRoute.indexedStack (alt sekmeler)
          ├─ /ana-sayfa            hafta kartı, haftalık içerik, yaklaşan randevu, hazırlık listesi girişi
          │    ├─ /ana-sayfa/hafta/:hafta      haftalık içerik detayı (BY2.2)
          │    ├─ /ana-sayfa/takvim            gebelik takvimi (GC2.2)
          │    ├─ /ana-sayfa/hazirlik          hastane çantası listesi (BT4.4)
          │    ├─ /ana-sayfa/tehlike-isaretleri  ne zaman yardım almalı (BY4.2)
          │    └─ /ana-sayfa/rapor, /ana-sayfa/rapor/onizleme   (paket P)
          ├─ /takip                ölçüm listesi + kilo grafiği
          │    ├─ /takip/yeni, /takip/:id      ölçüm formu (BT3.3)
          │    └─ /takip/belirti, /takip/belirti/yeni   (paket S)
          ├─ /araclar              araçlar listesi (kasılma, tekme, nefes, doğum planı, su, rutin, isimler, yakın kişi)
          │    └─ /araclar/<araç>
          ├─ /randevular           yaklaşan / geçmiş randevular
          │    ├─ /randevular/yeni
          │    ├─ /randevular/:id              detay + sorular
          │    └─ /randevular/:id/duzenle
          └─ /profil               ad, rıza durumu, çıkış
               └─ /profil/gebelik  gebelik tarihlerini düzenle / sonlandır
```

**Yönlendirme kuralları** (`lib/app/redirect.dart` içinde saf fonksiyon, birim testli; sırayla uygulanır):

1. Oturum durumu yükleniyorsa → `/acilis`.
2. Oturum yoksa ve konum `/giris`, `/kayit`, `/sifre-sifirla` dışındaysa → `/giris`.
3. Oturum varsa ve konum `/sifre-sifirla` ise → olduğu yerde kalır (kod doğrulandıktan sonra oturum açılır, ama yeni şifre henüz kaydedilmemiştir).
4. Oturum var, profil yükleniyorsa ya da yüklenemediyse → `/acilis` (hata "rıza yok" sayılmaz; mesaj ve "Tekrar dene"); geçerli rıza yoksa → `/riza`.
5. Rıza var, aktif gebelik yükleniyorsa ya da yüklenemediyse → `/acilis` (hata "gebelik yok" sayılmaz); aktif gebelik yoksa → `/baslangic`.
6. Hepsi tamamsa ve konum `/acilis`, `/giris`, `/kayit`, `/riza`, `/baslangic` ise → `/ana-sayfa`.

Kurallar G1.4 (1–3, 6), M1.3 (4) ve G2.2 (5) görevlerinde eklenir.

"Rahatla" sekmesi MVP dışında kalıyor (Q9 kararı). Rota yolları Türkçe ve ASCII karakterlidir.

---

## Ek D. Brifle ilk karşılaştırma özeti (tarihsel)

Brifin §14 tablosu, bağımsız araştırma ve proje bulgularıyla karşılaştırılmıştır.

| Konu | Brif önerisi | Bu çalışmanın önerisi | Etiket | Ayrıntı |
|---|---|---|---|---|
| Mobil | Flutter + Dart | Aynı; **ekip Flutter 3.47.x'e sabitlenmeli** | Agree | B2, [ADR-001](adr/ADR-001-architecture-and-backend.md) |
| Auth | Supabase Auth | E-posta/şifre. E-posta doğrulaması kapalı; şifre sıfırlama e-postayla gelen kodla (Q4 kararı). | Modify | [ADR-004](adr/ADR-004-security-and-rls.md), [open-questions.md](open-questions.md) Q4 |
| Veritabanı | Supabase PostgreSQL | Aynı | Agree | — |
| API | Ayrı Node.js API yok | Aynı. Edge Function yalnızca hesap silme için ve sonraki sürümde. | Agree | [ADR-001](adr/ADR-001-architecture-and-backend.md) |
| Erişim güvenliği | RLS + testler | Ek olarak: bileşik FK'ler, açık `GRANT`'lar (Supabase'in 30 Ekim 2026 değişikliği), pgTAP ile yerel testler | Modify | [ADR-004](adr/ADR-004-security-and-rls.md) |
| Mimari | Özellik bazlı, hafif katmanlı | Aynı; `domain/` yalnızca gerektiğinde, ayrı soyut repository yok | Modify | §2.2 |
| Durum yönetimi | Riverpod adayı | Riverpod 3, **kod üretimi olmadan**, sınırlı sağlayıcı seti | Agree | [ADR-002](adr/ADR-002-state-management-and-routing.md) |
| Navigasyon | `go_router` adayı | `go_router` + `redirect` + `StatefulShellRoute.indexedStack` | Agree | [ADR-002](adr/ADR-002-state-management-and-routing.md) |
| Modeller | Kod üretimi zorunlu değil | Elle yazılmış değişmez modeller; `freezed` kullanılmıyor | Agree | [ADR-003](adr/ADR-003-data-access-and-data-models.md) |
| Test | Unit + widget + kritik entegrasyon + RLS | Aynı. RLS testleri yerel Supabase + pgTAP; uçtan uca akış `integration_test` ile ve manuel kontrol listesiyle | Agree | [ADR-005](adr/ADR-005-testing-strategy.md) |
| İçerik | Kaynaklı, gözden geçirme tarihli | Yerel JSON varlıkları (brifte açık bırakılmıştı, burada karara bağlandı) | Agree | [ADR-006](adr/ADR-006-content-strategy.md) |
| Bildirim | Önce yerel ihtiyacı değerlendir | Randevu için yerel bildirim, sınırlı kapsamla MVP'de; FCM yok | Modify | [ADR-007](adr/ADR-007-external-integrations.md) |
| Harita | Gereksinim doğrulanırsa | MVP dışı | Agree | [ADR-007](adr/ADR-007-external-integrations.md) |
| PDF raporu | MVP kapsamına göre (brif §23.1'de ertelenecekler arasında) | MVP, kapı koşullu: hafta 5 başında G5.0 kontrolü geçerse yapılır (Q7 kararı) | Modify | [mvp-scope.md](mvp-scope.md), Q7 |
| AI sağlık önerileri | MVP dışı | Aynı | Agree | — |
| Çoklu gebelik geçmişi | Değerlendir | Veri modeli geçmişi destekler (tek aktif gebelik kuralı DB'de); UI yalnızca aktif gebeliği gösterir | Modify | [data-model.md](data-model.md) |
| CI | `flutter analyze` + `flutter test` | `.github/workflows/ci.yml` kuruldu (2026-10-18): format + analyze + test. `database` işi (pgTAP) M2.2'de eklenir. | Agree | [testing-strategy.md](testing-strategy.md) |

---

## Ek E. İlk araştırma kaynakları (tarihsel)

| Başlık | URL | Kontrol | Desteklediği karar | Sınırlama |
|---|---|---|---|---|
| Flutter app architecture guide | https://docs.flutter.dev/app-architecture/guide | 2026-10-17 | UI ve veri katmanı ayrımı, repository, isteğe bağlı domain katmanı | Belirli bir paket önermiyor |
| Flutter architecture recommendations | https://docs.flutter.dev/app-architecture/recommendations | 2026-10-17 | Repository (strongly recommend), `go_router` (recommend), `freezed` (recommend), DI (strongly recommend) | Büyük ekipler için yazılmış öneriler de içeriyor; uyarlanarak kullanıldı |
| Flutter release archive / takvim | https://docs.flutter.dev/release/archive | 2026-10-17 | 3.47 güncel, 3.50 Kasım 2026 | Sürüm tabloları sayfada yüklenmedi |
| Flutter 3.47 sürüm özeti (ikincil) | https://www.issoh.co.jp/tech/details/16894/ | 2026-10-17 | 3.47 stable 12 Ağustos 2026, Dart 3.13 | İkincil kaynak; Dart yama sürümü kaynaklar arasında farklı |
| Build and release an Android app | https://docs.flutter.dev/deployment/android | 2026-10-17 | B4 (INTERNET izni), B7 (`applicationId`) | — |
| `supabase_flutter` sürümleri | https://pub.dev/packages/supabase_flutter/versions | 2026-10-17 | 2.18.3 güncel stable, 3.x yalnızca dev | — |
| `Supabase.initialize` API | https://pub.dev/documentation/supabase_flutter/latest/supabase_flutter/Supabase/initialize.html | 2026-10-17 | `publishableKey` doğru, `anonKey` deprecated (B9) | — |
| Yerel `flutter pub get --dry-run` çıktısı | (yerel komut) | 2026-10-17 | B2 | Yalnızca bu makinedeki SDK ile denendi |
