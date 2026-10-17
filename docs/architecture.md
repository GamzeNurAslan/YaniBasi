# Mimari Genel Bakış

- **Durum:** Proposed
- **Tarih:** 2026-10-17
- **İlgili ADR'ler:** [ADR-001](adr/ADR-001-architecture-and-backend.md), [ADR-002](adr/ADR-002-state-management-and-routing.md), [ADR-003](adr/ADR-003-data-access-and-data-models.md)

Bu belge üst düzey bir özettir. Kararların gerekçeleri ilgili ADR'lerde, ayrıntılar ise konu belgelerinde yer alır.

---

## 1. Mevcut durum (doğrulanmış bulgular)

### 1.1 İncelenen dosyalar

| Dosya / alan | Durum |
|---|---|
| `README.md` | Okundu. Özellik listesi **plan** niteliğindedir; kodda karşılığı yoktur (bkz. 1.3). |
| `pubspec.yaml`, `pubspec.lock` | Okundu. Bağımlılıklar: `flutter`, `cupertino_icons ^1.0.8`, `supabase_flutter ^2.18.3`; geliştirme: `flutter_test`, `flutter_lints ^6.0.0`. |
| `analysis_options.yaml` | Okundu. `flutter_lints` varsayılanları kullanılıyor, platform klasörleri analizden hariç tutulmuş. |
| `lib/main.dart` | Okundu (313 satır). `lib/` altındaki tek dosya. |
| `test/widget_test.dart` | Okundu. Bozuk (bkz. B3). |
| `.gitignore` | Okundu. `.env`, `.env.*`, `env.json`, `lib/supabase_config.dart` hariç tutulmuş, `!.env.example` istisnası var. |
| `android/` yapılandırması | `build.gradle.kts`, `AndroidManifest.xml` (main/debug) okundu. |
| `ios/`, `macos/`, `web/`, `windows/`, `linux/` | Varsayılan `flutter create` çıktısı. iOS dağıtım hedefi 15.0. |
| `integration_test/` | **Yok.** |
| `.github/workflows/` (CI) | **Yok.** |
| `supabase/` (config, migrations, seed, testler) | **Yok.** Repoda hiçbir şema tanımı bulunmuyor. |
| `.env.example` / ortam örneği | **Yok.** |
| Proje kökündeki brif (`docs/arsiv/mimari-brif.md`) ve görev dağılımı (`docs/arsiv/gorev-dagilimi.md`) | Kullanıcının talimatı gereği bağımsız araştırma **bittikten sonra** okundu. Bulgular bölüm 4'te ve [open-questions.md](open-questions.md) içinde karşılaştırılıyor. |

Git geçmişi: 5 commit, en sonuncusu `a7ba9bd` (2026-10-13). Uygulama iskeleti `c03dd75` commit'iyle eklenmiş.

### 1.2 Bulgular (öncelik sırasıyla)

| # | Öncelik | Bulgu | Etki |
|---|---|---|---|
| B1 | **Kritik** | Supabase şeması repoda yok ve bu incelemede veritabanına erişim yoktu (Supabase CLI kurulu değil, kimlik bilgisi yok, migration dosyası yok). | Mevcut tablolar, RLS ve trigger'lar **incelenemedi**. Veri modeli önerisi mevcut şemayla karşılaştırılmadan uygulanmamalı. Bkz. [data-model.md §1](data-model.md#1-mevcut-supabase-şeması). |
| B2 | **Yüksek** | `pubspec.yaml` içindeki `sdk: ^3.13.5`, Flutter 3.47.x serisini gerektiriyor. Bu makinede Flutter 3.44.7 / Dart 3.12.2 kurulu; `flutter pub get --dry-run` *"version solving failed"* hatası verdi ve Flutter 3.47.7 önerdi. | Farklı Flutter sürümü kullanan ekip üyeleri projeyi derleyemez. `flutter analyze` ve `flutter test` bu makinede çalıştırılamadı. |
| B3 | **Yüksek** | `test/widget_test.dart` var olmayan `MyApp` sınıfını ve sayaç senaryosunu test ediyor. | `flutter test` derleme hatasıyla düşer. CI kurulursa ilk çalıştırmada kırmızı olur. |
| B4 | **Yüksek (teslim riski)** | `android/app/src/main/AndroidManifest.xml` içinde `android.permission.INTERNET` **yok**; bu izin yalnızca `debug` manifestinde bulunuyor. Flutter belgeleri, ağ kullanan uygulamaların release derlemesinde bu iznin açıkça eklenmesi gerektiğini söylüyor. | Hafta 7'de üretilecek release APK'da Supabase çağrıları başarısız olur. Sorun debug derlemede görünmez. |
| B5 | Orta | `main()` yapılandırma eksikse `runApp`'tan önce `StateError` fırlatıyor. | Uygulama açılışta çöker; kullanıcı anlamlı bir ekran görmez. Testlerde uygulama kökünü başlatmak zorlaşır. |
| B6 | Orta | Bütün UI `main.dart` içinde. Ekranlarda sabit örnek veri var: "Merhaba Zeynep", "24. haftasındasın", "6 bardak su", acil durum kartı. Rahatla / Takip / Profil ekranları yalnızca yer tutucu metin. | Gerçek işlevi olan ekran yok. README'deki *"temel profil altyapısı hazırlanmıştır"* ifadesi kodda doğrulanmadı (yalnızca veritabanını kastediyor olabilir; bkz. [open-questions.md](open-questions.md) Q1). |
| B7 | Düşük | `applicationId = com.example.yanibasi_app`, uygulama etiketi `yanibasi_app`, web manifest açıklaması "A new Flutter project." | Auth derin bağlantı şeması ve olası mağaza yüklemesi için kalıcı bir kimlik gerekir. Flutter belgelerine göre Play'e yüklendikten sonra `applicationId` değiştirilemez. |
| B8 | Düşük | macOS entitlements dosyalarında `com.apple.security.network.client` yok. | Yalnızca macOS hedeflenirse önem taşır; MVP hedefi Android'dir. |
| B9 | Bilgi | Supabase başlatma `String.fromEnvironment` + `--dart-define` ile yapılıyor ve `publishableKey` parametresi kullanılıyor. | **Doğru ve güncel.** `supabase_flutter` 2.18.3'te `anonKey` *deprecated*, `publishableKey` önerilen parametre. Korunmalı. |

### 1.3 `main.dart` sorumlulukları

| Sorumluluk | Mevcut | Gerçek / örnek |
|---|---|---|
| Yapılandırma okuma ve doğrulama | `String.fromEnvironment`, boşsa `StateError` | Gerçek |
| Supabase başlatma | `Supabase.initialize(url, publishableKey)` | Gerçek |
| Tema | Material 3, `ColorScheme.fromSeed(0xFF466B57)`, krem arka plan | Gerçek, korunmalı |
| Alt navigasyon | `StatefulWidget` + `NavigationBar` + `setState(selectedIndex)` | Gerçek; sekme durumu korunmuyor, geri tuşu ve derin bağlantı desteği yok |
| Ana sayfa | Sabit metin ve kartlar | **Örnek veri** |
| Rahatla / Takip / Profil | Yer tutucu `Text` | **Örnek** |
| Veri erişimi, iş kuralı | Yok | — |
| Auth akışı | Yok (oturum kontrolü olmadan doğrudan `MainShell` açılıyor) | — |

**Korunacaklar:** tema renkleri, `NavigationBar` tabanlı kabuk fikri, `FeatureCard` bileşeni, `--dart-define` ve `publishableKey` ile başlatma, `.gitignore` kuralları.

**Ayrıştırılacaklar:** tema, kabuk, ekranlar ve başlatma kodu ayrı dosyalara taşınmalı (bkz. §2). Sabit örnek veriler gerçek veriye bağlanmalı ya da kaldırılmalı.

### 1.4 Sürüm uyumluluğu (2026-10-17 itibarıyla kontrol edildi)

| Bileşen | Projede | Güncel durum | Not |
|---|---|---|---|
| Flutter | `pubspec.lock`: `flutter >=3.44.0`; SDK kısıtı Dart `^3.13.5` | En güncel stable 3.47 (Ağustos 2026); 3.50 Kasım 2026'da bekleniyor | Bkz. B2. Proje ortasında 3.50'ye geçilmemeli. |
| Dart | `^3.13.5` | Flutter 3.47 ile Dart 3.13 geliyor | — |
| `supabase_flutter` | 2.18.3 | 2.18.3 en güncel stable (min. Dart 3.9). 3.0.0 yalnızca `dev` ön sürümünde. | 3.x ön sürümüne geçilmemeli. |
| `flutter_riverpod` (aday) | — | 3.4.3, min. Dart 3.12 | Uyumlu. |
| `go_router` (aday) | — | 18.1.0, min. Dart 3.12, flutter.dev yayıncısı | Uyumlu. |

---

## 2. Önerilen mimari

### 2.1 Bileşenler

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

### 2.2 Dizin ağacı (MVP özelliklerine göre)

```text
lib/
  main.dart                       # yalnızca bootstrap() çağrısı
  app/
    bootstrap.dart                # yapılandırmayı doğrula, Supabase.initialize, ProviderScope, runApp
    app.dart                      # MaterialApp.router, tema, Türkçe yerelleştirme
    router.dart                   # go_router: auth redirect + StatefulShellRoute (alt sekmeler)
    theme.dart                    # mevcut renkler buraya taşınır
  core/
    config/app_config.dart        # dart-define okuma + doğrulama (eksikse hata ekranı)
    supabase/supabase_client_provider.dart   # SupabaseClient'a tek giriş noktası
    errors/app_failure.dart       # sealed AppFailure + Supabase hata eşleme
    dates/calendar_date.dart      # yalnızca-tarih yardımcıları (UTC gün farkı, 'YYYY-MM-DD')
    widgets/async_value_view.dart # yükleniyor / boş / hata / veri gösterimi (ortak)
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
      presentation/home_screen.dart                   # gebelik + içerik + yaklaşan randevu birleşimi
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

### 2.3 Katman sorumlulukları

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

### 2.4 Hata yönetimi

- Repository'ler `PostgrestException`, `AuthException` ve ağ hatalarını yakalar ve sealed bir `AppFailure` türüne çevirir: `network`, `unauthorized`, `validation`, `notFound`, `unknown`.
- Kullanıcıya yalnızca Türkçe, teknik olmayan mesaj gösterilir. Örneğin *"Bağlantı kurulamadı, tekrar deneyin."* SQL hatası, token veya kayıt içeriği gösterilmez.
- Geliştirme sırasında `dart:developer` `log()` ile hata türü ve kodu yazılır. **Ölçüm değerleri, notlar, tarihler ve e-posta loglanmaz.** Release derlemede ayrıntılı log kapatılır.
- MVP'de üçüncü taraf hata izleme servisi (Sentry, Crashlytics) **kullanılmaz**, çünkü sağlık verisinin üçüncü tarafa çıkma riski taşır ([security-and-privacy.md §9](security-and-privacy.md#9-üçüncü-taraf-servisler)).
- Hatalar sessizce yutulmaz. Her `AsyncValue.error` durumu, tekrar dene seçeneği olan bir hata görünümüyle gösterilir.

### 2.5 Yapılandırma ve ortamlar

- İstemcide yalnızca `SUPABASE_URL` ve `SUPABASE_PUBLISHABLE_KEY` bulunur. Bu değerler **gizli değildir**; koruma RLS'den gelir ([ADR-004](adr/ADR-004-security-and-rls.md)).
- Önerilen yöntem: `flutter run --dart-define-from-file=env/local.json`. `env/*.json` git dışında tutulur, repoya yalnızca `env/example.json` girer. Mevcut `.gitignore` `env.json` desenini zaten hariç tutuyor; klasör yapısı seçildiğinde `.gitignore` güncellenmelidir. Bu, geliştirme aşamasında yapılacak bir iştir.
- İki ortam yeterlidir: (1) Docker üzerinde **yerel Supabase**, RLS ve entegrasyon testleri için; (2) tek bir **bulut demo projesi**. Ücretsiz plan iki aktif projeyle sınırlıdır, bir hafta hareketsiz kalan projeyi duraklatır ve otomatik yedek içermez ([testing-strategy.md §7](testing-strategy.md#7-test-verisi-ve-ortam-ayrımı)).
- Eksik yapılandırmada uygulama çökmemeli, "Yapılandırma eksik" ekranı göstermelidir (B5).

---

## 3. Navigasyon akışı (özet)

```text
/splash (oturum kontrolü)
 ├─ oturum yok → /sign-in ↔ /sign-up (↔ /reset-password, MVP koşullu)
 └─ oturum var
     ├─ aktif gebelik yok → /onboarding/pregnancy (gebelik bilgisi formu)
     └─ aktif gebelik var → StatefulShellRoute (alt sekmeler)
          ├─ /home            (hafta kartı, haftalık içerik, yaklaşan randevu, hazırlık listesi girişi)
          ├─ /tracking        (ölçüm listesi → /tracking/new, /tracking/:id)
          ├─ /appointments    (liste → /appointments/new, /appointments/:id → sorular)
          └─ /profile         (profil, gebelik bilgisini düzenle, çıkış)
```

Mevcut "Rahatla" sekmesi MVP dışında kalıyor ([mvp-scope.md](mvp-scope.md)). Sekme yapısı bir ürün kararıdır ve onay bekliyor ([open-questions.md](open-questions.md) Q9).

---

## 4. Brifle karşılaştırma özeti

Brifin §14 tablosu, bağımsız araştırma ve proje bulgularıyla karşılaştırılmıştır.

| Konu | Brif önerisi | Bu çalışmanın önerisi | Etiket | Ayrıntı |
|---|---|---|---|---|
| Mobil | Flutter + Dart | Aynı; **ekip Flutter 3.47.x'e sabitlenmeli** | Agree | B2, [ADR-001](adr/ADR-001-architecture-and-backend.md) |
| Auth | Supabase Auth | E-posta/şifre. E-posta doğrulama ve şifre sıfırlama, Supabase'in varsayılan SMTP kısıtı nedeniyle koşullu. | Modify | [ADR-004](adr/ADR-004-security-and-rls.md), [open-questions.md](open-questions.md) Q4 |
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
| PDF raporu | MVP kapsamına göre (brif §23.1'de ertelenecekler arasında) | **Görev dağılımı MVP'ye almış.** Öneri: koşullu, çekirdek akış kapısından sonra | Open | [mvp-scope.md](mvp-scope.md), Q7 |
| AI sağlık önerileri | MVP dışı | Aynı | Agree | — |
| Çoklu gebelik geçmişi | Değerlendir | Veri modeli geçmişi destekler (tek aktif gebelik kuralı DB'de); UI yalnızca aktif gebeliği gösterir | Modify | [data-model.md](data-model.md) |
| CI | `flutter analyze` + `flutter test` | Aynı; önce B3 düzeltilmeli. RLS testleri ikinci iş akışı olarak eklenebilir. | Agree | [testing-strategy.md](testing-strategy.md) |

---

## 5. Kaynaklar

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
