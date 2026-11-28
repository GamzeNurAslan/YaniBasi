# Gamze Nur Aslan — Plan

- **Alan:** Teknik koordinasyon ve uygulama mantığı: uygulama iskeleti, yönlendirme, gebelik hesabı, ölçüm sınırları ve serileri, hatırlatma zamanı, ana sayfa özeti, rapor verisi, uçtan uca test, sürüm.
- **Sahip olduğu dosyalar** ([ANA-PLAN §7](../ANA-PLAN.md#7-ortak-dosya-sahipleri)): `lib/main.dart`, `lib/app/bootstrap.dart`, `lib/app/router.dart`, `lib/app/redirect.dart`, `lib/core/config/`, `lib/core/errors/`, `lib/core/dates/`, `lib/core/time/`, `.github/` (CI `database` işi hariç), `measurement_list_view.dart`, `weight_chart.dart`, `report_preview_view.dart`.
- **PR'larının gözden geçiricisi:** Büşra Tıraş ([ANA-PLAN §8](../ANA-PLAN.md#8-gözden-geçirme-eşleşmeleri)).
- **Ek görev:** Hafta kilometre taşlarını ([ANA-PLAN §4](../ANA-PLAN.md#4-hafta-kilometre-taşları-gamze-haftalık-demo-sonunda-işaretler)) K maddelerinde işaretler; koşullu paket kararlarını (S: hafta 3 çarşamba, P: hafta 5 ilk gün) verir. Büşra Yaşar'ın içerik metinlerini kaynakla karşılaştırır (Q14, G3.R).
- **Günlük:** [gunluk.md](gunluk.md) · **Komut:** `/durum gamze`
- **Duyuru (2026-11-01):** Gülbahar projeden ayrıldı, görevleri dağıtıldı ([ANA-PLAN §2.2](../ANA-PLAN.md#22-gülbaharın-görevlerinin-dağılımı)). Sana geçen görevler: GC3.1, GC3.2, GC5.1, GC7.2. Yeni görev: **G3.R**. İçerik gözden geçirici artık sensin: 37 haftanın hepsi `draft` olduğu için uygulama her haftada "hazırlanıyor" gösteriyor. 9 demo haftasını ve tehlike işaretlerini kaynakla **senin** karşılaştırman gerekiyor; Claude bunun yerine geçemez. Büşra Yaşar'ın PR'larının gözden geçiricisi de sensin. **G3.2 artık başlayabilir:** ölçüm modeli BT3.2 ile birleşti. Bir iş, sahibi yapamadığı için bekliyorsa `/durum <adın> <ID>` ile sen yapabilirsin ([§2.1](../ANA-PLAN.md#21-devralma-kuralı)); izin veya onay beklemen gerekmez.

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

## Hafta 0 (19 Ekim, ilk gün)

- [X] **G0.1 — Kurulum ve ilk PR**
  - **Dal:** `chore/gamze-baslangic` · **Bağımlı:** — · **Süre:** 2 saat
  - **Amaç:** Herkesle aynı araçlarla çalışmak ve PR akışını bir kez denemek.
  - **Adımlar:**
    1. Flutter **3.47.7 stable** kur. Başka projelerin için farklı sürüm gerekiyorsa FVM kullan (`fvm install 3.47.7 && fvm use 3.47.7`) veya Flutter'ı ayrı bir klasöre kur. `flutter --version` → `Flutter 3.47.7`, `Dart 3.13.x`.
    2. `git clone https://github.com/GamzeNurAslan/YaniBasi.git && cd YaniBasi`
    3. `git config core.hooksPath .github/hooks` (main'e push'u engelleyen kanca).
    4. `cp .env.example.json .env.local.json` (Windows PowerShell: `Copy-Item .env.example.json .env.local.json`). Değerleri yerel Supabase kurulunca dolduracaksın.
    5. `flutter pub get && flutter test` → testler geçmeli.
    6. Docker Desktop kur ve çalıştır. Supabase CLI kur: Windows `scoop install supabase`, macOS `brew install supabase/tap/supabase`. `supabase --version` çalışmalı.
    7. Oku: `docs/README.md`, `docs/planlar/ANA-PLAN.md`, `docs/kod-kaliplari.md`, `docs/architecture.md`, bu plan.
    8. `gunluk.md` dosyasına ilk girdini ekle (kurduğun sürümler, okuduğun belgeler).
    9. `git switch -c chore/gamze-baslangic`, commit `G0.1: Kurulum ve günlük başlangıcı`, push, PR aç, Büşra Tıraş onaylasın, squash merge.
  - **Kabul ölçütleri:**
    - [X] `flutter --version` 3.47.7
    - [X] `flutter test` yerelde geçiyor
    - [X] `git config core.hooksPath` çıktısı `.github/hooks`
    - [X] `supabase --version` ve `docker info` çalışıyor
    - [X] PR birleşti
  - **Testler:** `flutter test`
  - **Referans:** [ANA-PLAN §2](../ANA-PLAN.md#2-herkes-için-zorunlu-kurallar), [.claude/CLAUDE.md](../../../.claude/CLAUDE.md)

- [X] **G0.2 — GitHub ayarları**
  - **Dal:** yok (elle, GitHub web arayüzü) · **Bağımlı:** G0.1 · **Süre:** 30 dk
  - **Amaç:** `main` dalını korumak ve squash başlığının görev kimliği olmasını sağlamak (`/durum` biten işi buradan anlar).
  - **Adımlar:**
    1. **Settings → Collaborators** → Büşra Tıraş, Büşra Yaşar, Meyrem Şenge, Gülbahar Çavlı'yı **Write** yetkisiyle davet et; herkesin kabul ettiğini kontrol et.
    2. **Settings → General → Pull Requests:**
       - "Allow merge commits" **kapalı**, "Allow rebase merging" **kapalı**, "Allow squash merging" **açık**.
       - Squash için varsayılan mesaj: **"Default to pull request title"** (ya da "Pull request title and description").
       - "Automatically delete head branches" **açık**.
    3. **Settings → Branches → Add branch protection rule** (veya Rules → Rulesets → New branch ruleset), hedef `main`:
       - "Require a pull request before merging" ✓, "Require approvals: 1" ✓, "Dismiss stale pull request approvals when new commits are pushed" ✓.
       - "Require status checks to pass" ✓ → arama kutusuna `flutter` yaz ve CI işini seç. (İş listede görünmüyorsa önce herhangi bir PR'da CI'ın bir kez çalışmasını bekle.)
       - "Do not allow bypassing the above settings" ✓ (yöneticiler dahil).
       - Force push ve dal silme **engelli** (varsayılan).
    4. Kendi bilgisayarında dene: `git switch main && git commit --allow-empty -m deneme && git push` → önce kanca, kanca kapalı olsa bile GitHub reddetmeli. Ardından `git reset --hard origin/main`.
    5. Günlüğe hangi ayarları yaptığını yaz. Bu maddeyi bir sonraki PR'ında (G0.3) `[x]` yap.
  - **Kabul ölçütleri:**
    - [X] 4 collaborator daveti kabul edildi
    - [X] Yalnızca squash merge açık, başlık = PR başlığı
    - [X] `main` için PR + 1 onay + `flutter` status check zorunlu
    - [X] Doğrudan push denemesi reddedildi
  - **Testler:** Adım 4'teki deneme.
  - **Referans:** [kod-kaliplari §11](../../kod-kaliplari.md#11-git-akışı)

- [X] **G0.3 — Supabase ortamı ve `docs/ortam.md`**
  - **Dal:** `docs/g0-ortam` · **Bağımlı:** G0.1 · **Süre:** 1 saat
  - **Amaç:** Bulut demo projesinin ayarlarını kararlara (Q2, Q4) uydurmak ve kayda geçirmek.
  - **Adımlar:**
    1. Supabase Dashboard → **Organization → Team → Invite**: 4 ekip üyesini davet et (Developer rolü yeterli; Büşra Tıraş'a `db push` için **Owner/Administrator** gerekebilir). Varsayılan SMTP yalnızca organizasyon üyelerine e-posta gönderir.
    2. **Project Settings → General**: bölgeyi (Region) not et. **Project Settings → Infrastructure** (veya Database): Postgres ana sürümünü not et (yerel `config.toml` aynı sürümü kullanacak).
    3. **Project Settings → API Keys**: `sb_publishable_…` anahtarı var mı? Yoksa "Create new API keys" ile publishable key oluştur. Legacy `anon` anahtarını uygulamada kullanma.
    4. **Authentication → Sign In / Providers → Email**: "Confirm email" **kapalı**; "Minimum password length" **8**.
    5. **Authentication → Email Templates → Reset Password**: şablon gövdesine kodu ekle, örnek:
       ```html
       <h2>Yanıbaşı şifre sıfırlama</h2>
       <p>Şifreni sıfırlamak için uygulamaya şu kodu gir:</p>
       <p style="font-size:24px;letter-spacing:4px"><strong>{{ .Token }}</strong></p>
       <p>Bu isteği sen yapmadıysan bu e-postayı yok sayabilirsin.</p>
       ```
    6. URL ve publishable key'i ekibe **özel kanaldan** gönder (WhatsApp/Discord özel grup). Repoya yazma.
    7. `docs/ortam.md` oluştur: bölge, Postgres sürümü, anahtar türü (publishable / yeni oluşturuldu mu), Auth ayarları (Confirm email kapalı, min. şifre 8, recovery şablonunda kod), organizasyon üyeleri (yalnızca adlar), "URL ve anahtar özel kanalda" notu, ücretsiz plan uyarıları (1 hafta hareketsizlikte duraklama, otomatik yedek yok).
    8. G0.2'yi `[x]` yap (yapıldıysa). Commit `G0.3: Supabase ortam kaydı`.
  - **Kabul ölçütleri:**
    - [X] `docs/ortam.md` var ve URL/anahtar **içermiyor**
    - [X] Confirm email kapalı; varsayılan recovery şablonu kullanılıyor, özel SMTP kurulmadı.
    - [X] Ekip organizasyonda
  - **Testler:** Belge PR'ı; CI yeşil.
  - **Referans:** [karar kaydı Q2, Q4](../../open-questions.md), [security-and-privacy §2, §6.2](../../security-and-privacy.md#2-anahtarlar-ve-istemci-yapılandırması)

- [X] **G0.4 — Mevcut şema dökümü ve silme kararı**
  - **Dal:** `docs/g0-mevcut-sema` · **Bağımlı:** G0.3 · **Süre:** 2 saat
  - **Amaç:** Buluttaki eski tabloları görmek ve hangilerinin ilk migration'da silineceğine karar vermek (Q1).
  - **Adımlar:**
    1. Dashboard → **SQL Editor**'de [data-model §2.2](../../data-model.md#22-salt-okunur-katalog-sorguları-sql-editor) sorgularını **tek tek** çalıştır. Yalnızca `select` sorguları; hiçbir şeyi değiştirme.
    2. Ek olarak her tablo için satır sayısı: `select '<tablo>' as t, count(*) from public.<tablo>;` ve `select count(*) from auth.users;`.
    3. `docs/mevcut-sema/katalog.md` oluştur. Her sorgunun çıktısını markdown tablosu olarak yapıştır. **Satır içeriği (e-posta, ad, ölçüm) yapıştırma**; yalnızca şema bilgisi ve sayılar.
    4. [data-model §2.4](../../data-model.md#24-mevcut-ve-önerilen-şema-arasındaki-farklar) fark tablosunu doldur (bu dosyada yalnızca o tabloyu düzenle).
    5. Karar kuralı: data-model §5'teki modele **birebir** uyan tablo korunur, diğerleri silinir. `katalog.md` sonuna **"Silme listesi"** bölümü ekle: silinecek tablolar, `auth.users` üzerindeki eski trigger'lar (`information_schema.triggers` çıktısından) ve eski `public` fonksiyonları. Her satırın yanına "Onay: Gamze, <tarih>" yaz.
    6. `auth.users` içindeki hesaplar ekip deneme hesaplarıysa not et (M7.3'te temizlenecek).
    7. Büşra Tıraş'a ve Meyrem'e PR'da etiketle haber ver (BT1.2 bu listeyi kullanacak).
  - **Kabul ölçütleri:**
    - [X] `katalog.md` bütün §2.2 sorgularının çıktısını içeriyor
    - [X] Fark tablosu dolu
    - [X] Silme listesi onaylı (boş olabilir: "silinecek tablo yok")
    - [X] Kişisel veri yapıştırılmadı
  - **Testler:** Meyrem PR'da kişisel veri olmadığını kontrol eder.
  - **Referans:** [data-model §1–2](../../data-model.md#1-mevcut-supabase-şeması), [karar kaydı Q1](../../open-questions.md#q1--mevcut-supabase-şeması)

## Hafta 1 (19–25 Ekim): Çalışan temel uygulama

- [x] **G1.1 — Uygulama iskeleti** ⚠️ en kritik iş, ilk 2 gün içinde birleşmeli
  - **Dal:** `feature/g1-iskelet` · **Bağımlı:** G0.1 · **Süre:** 2 gün
  - **Amaç:** Herkesin üzerine çalışacağı klasör yapısını, başlatmayı, rotaları ve ortak çekirdek kodu kurmak; sahte veriyi kaldırmak.
  - **Adımlar:**
    1. Paketler:
       ```bash
       flutter pub add flutter_riverpod go_router intl http
       flutter pub add flutter_localizations --sdk=flutter
       ```
       `http` yalnızca `ClientException` türünü yakalamak için doğrudan bağımlılık olarak eklenir (zaten Supabase'in bağımlılığı).
    2. `lib/main.dart` → yalnızca:
       ```dart
       import 'app/bootstrap.dart';

       Future<void> main() => bootstrap();
       ```
    3. `lib/core/config/app_config.dart`:
       - `class AppConfig { const AppConfig({required this.supabaseUrl, required this.supabasePublishableKey}); final String supabaseUrl; final String supabasePublishableKey; }`
       - `class AppConfigException implements Exception { const AppConfigException(this.problems); final List<String> problems; }`
       - `static AppConfig validate({required String url, required String publishableKey})`: değerleri `trim()` eder; `url` boşsa `'SUPABASE_URL eksik'`, `Uri.tryParse` ile şeması `http`/`https` değilse veya host boşsa `'SUPABASE_URL geçerli bir adres değil'`; anahtar boşsa `'SUPABASE_PUBLISHABLE_KEY eksik'`. Sorun varsa `AppConfigException` fırlatır. **Değerlerin kendisi mesajda yer almaz.**
       - `static AppConfig fromEnvironment()` → `validate(url: const String.fromEnvironment('SUPABASE_URL'), publishableKey: const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'))`.
    4. `lib/app/config_error_app.dart`: `ConfigErrorApp({required List<String> problems})` → `MaterialApp` + `Scaffold`: başlık "Yapılandırma eksik", sorun listesi, açıklama "Uygulamayı `flutter run --dart-define-from-file=.env.local.json` ile çalıştır."
    5. `lib/app/bootstrap.dart`:
       ```dart
       Future<void> bootstrap() async {
         WidgetsFlutterBinding.ensureInitialized();
         await initializeDateFormatting('tr_TR');
         final AppConfig config;
         try {
           config = AppConfig.fromEnvironment();
         } on AppConfigException catch (e) {
           runApp(ConfigErrorApp(problems: e.problems));
           return;
         }
         await Supabase.initialize(
           url: config.supabaseUrl,
           publishableKey: config.supabasePublishableKey,
         );
         runApp(const ProviderScope(child: YanibasiApp()));
       }
       ```
    6. `lib/app/theme.dart` ([docs/ui/tasarim-kurallari.md](../../ui/tasarim-kurallari.md) §1–2): `abstract final class AppColors` → `primary 0xFF407C87`, `rose 0xFF89687D`, `peach 0xFFFCD8CC`, `cream 0xFFFFF7EC`, `aqua 0xFFA7E0E9`, `seafoam 0xFFA5DBDD`, `mist 0xFFEEF1F6`, `paper 0xFFF7F2EF`, `stone 0xFFE1DDD2`, `pebble 0xFFBFBBAF`, `ink 0xFF555A54`, `error 0xFF9C4A3F`. `ThemeData buildAppTheme()`: Material 3, belgedeki §2 tablosundaki bütün rollerle **açık** `ColorScheme(brightness: Brightness.light, …)` (**`ColorScheme.fromSeed` kullanma**; `surfaceTint: Colors.transparent`), `scaffoldBackgroundColor: AppColors.cream`. Eski `main.dart`'taki yeşil (`0xFF466B57`) ve lavanta (`0xFFE9E1F0`) dahil hiçbir eski renk taşınmaz. Tipografiyi ve bileşen temalarını Gülbahar GC1.1'de ekler.
    7. `lib/app/app.dart`: `class YanibasiApp extends ConsumerWidget` → `MaterialApp.router(title: 'Yanıbaşı', debugShowCheckedModeBanner: false, theme: buildAppTheme(), routerConfig: ref.watch(routerProvider), locale: const Locale('tr', 'TR'), supportedLocales: const [Locale('tr', 'TR')], localizationsDelegates: GlobalMaterialLocalizations.delegates)` (veya `GlobalMaterialLocalizations.delegate`, `GlobalWidgetsLocalizations.delegate`, `GlobalCupertinoLocalizations.delegate`).
    8. `lib/app/app_shell.dart`: `AppShell({required StatefulNavigationShell navigationShell})` → `Scaffold(body: navigationShell, bottomNavigationBar: NavigationBar(...))`. 4 hedef: **Ana sayfa** (`Icons.home_outlined`/`home`), **Takip** (`Icons.monitor_heart_outlined`/`monitor_heart`), **Randevular** (`Icons.event_outlined`/`event`), **Profil** (`Icons.person_outline`/`person`). `onDestinationSelected: (i) => navigationShell.goBranch(i, initialLocation: i == navigationShell.currentIndex)`.
    9. `lib/app/placeholder_screen.dart`: `PlaceholderScreen({required String title})` → başlık + "Yakında" metni. **Sahte veri yok.**
    10. `lib/app/router.dart`: `final routerProvider = Provider<GoRouter>((ref) => GoRouter(initialLocation: '/ana-sayfa', routes: [...]))`.
        - Üst düzey: `/acilis` (ortada `CircularProgressIndicator`), `/giris`, `/kayit`, `/sifre-sifirla`, `/riza`, `/baslangic` → `PlaceholderScreen`.
        - `StatefulShellRoute.indexedStack(builder: (context, state, shell) => AppShell(navigationShell: shell), branches: [...])`: 4 dal; `/ana-sayfa`, `/takip`, `/randevular`, `/profil` → `PlaceholderScreen`.
        - Rota yolları [architecture §3](../../architecture.md#3-navigasyon-akışı) ile birebir aynı. Yönlendirme (`redirect`) bu görevde **yok** (G1.4).
    11. `lib/core/supabase/supabase_providers.dart`:
        ```dart
        final supabaseClientProvider = Provider<SupabaseClient>((ref) => Supabase.instance.client);
        final authStateProvider = StreamProvider<AuthState>(
          (ref) => ref.watch(supabaseClientProvider).auth.onAuthStateChange,
        );
        final currentUserIdProvider = Provider<String?>((ref) {
          final session = ref.watch(authStateProvider).value?.session;
          return session?.user.id ?? ref.watch(supabaseClientProvider).auth.currentUser?.id;
        });
        ```
    12. `lib/core/errors/app_failure.dart` ([kod-kaliplari §6](../../kod-kaliplari.md#6-hatalar)):
        - `sealed class AppFailure implements Exception { const AppFailure(this.userMessage); final String userMessage; }`
        - Alt sınıflar, her birinin kurucusunda **isteğe bağlı** mesaj ve Türkçe varsayılan: `NetworkFailure` ("Bağlantı kurulamadı. İnternetini kontrol edip tekrar dene."), `UnauthorizedFailure` ("Bu işlem için yetkin yok. Çıkış yapıp tekrar giriş yapmayı dene."), `ConflictFailure` ("Bu kayıt zaten var."), `ValidationFailure` ("Girdiğin bilgiler geçerli değil. Kontrol edip tekrar dene."), `AuthFailure` ("Giriş işlemi tamamlanamadı. Tekrar dene."), `UnknownFailure` ("Bir şeyler ters gitti. Tekrar dene."). Örn. `const ConflictFailure([super.userMessage = 'Bu kayıt zaten var.']);`
        - `Future<T> guardSupabase<T>(Future<T> Function() body)`: `AppFailure` → aynen fırlat; `PostgrestException` → `code` `'42501'` Unauthorized, `'23505'` Conflict, `'23503'`/`'23514'`/`'23502'`/`'22P02'` Validation, diğerleri Unknown; `AuthRetryableFetchException` → Network; `AuthException` → `AuthFailure()`; `SocketException`, `TimeoutException`, `HandshakeException`, `http.ClientException` → Network; diğer her şey → Unknown.
        - Debug modda (`kDebugMode`) `dart:developer` `log('${failure.runtimeType} code=$code', name: 'yanibasi')`. **Mesaj veya istek içeriği loglanmaz.**
        - `String userMessageOf(Object error)` → `AppFailure` ise `userMessage`, değilse `UnknownFailure().userMessage`.
    13. `lib/core/dates/calendar_date.dart` (`abstract final class CalendarDate`):
        - `static DateTime parse(String value)`: yalnızca `^\d{4}-\d{2}-\d{2}$`; `DateTime(y, m, d)` (yerel gece yarısı); `2026-02-30` gibi geçersiz günü kontrol eder (oluşan tarihin yıl/ay/günü girdiyle aynı değilse `FormatException`).
        - `static DateTime? tryParse(String? value)`: `null` → `null`; geçersiz → `null`.
        - `static String format(DateTime date)`: `yyyy-MM-dd`, `year/month/day` alanlarından sıfır doldurarak; **`toUtc()` / `toIso8601String()` kullanmaz**.
        - `static String? formatOrNull(DateTime? date)`.
        - `static DateTime dateOnly(DateTime value)` → `DateTime(value.year, value.month, value.day)`.
        - `static DateTime addDays(DateTime date, int days)` → `DateTime(date.year, date.month, date.day + days)`.
        - `static int daysBetween(DateTime from, DateTime to)` → `DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays` (`to` sonraysa pozitif).
    14. `lib/core/time/clock.dart`: `abstract interface class Clock { DateTime now(); DateTime today(); }`, `class SystemClock implements Clock` (`const` kurucu; `today()` = `CalendarDate.dateOnly(DateTime.now())`), `class FixedClock implements Clock` (`FixedClock(this._now)`), `final clockProvider = Provider<Clock>((ref) => const SystemClock());`.
    15. `lib/core/widgets/app_card.dart`: eski `FeatureCard` → `AppCard({required IconData icon, required String title, String? subtitle, Color? color, VoidCallback? onTap})`. Varsayılan zemin `AppColors.paper`, ikon dairesi `AppColors.seafoam`, ikon `AppColors.primary`; `onTap` null ise ok simgesi gösterilmez.
    16. `lib/features/content/domain/disclaimers.dart` (sahibi bundan sonra Büşra Yaşar): `abstract final class Disclaimers` ile şu `static const String` metinleri:
        - `studentProject`: "Bu bir öğrenci projesidir. Gerçek sağlık bilgilerini girme."
        - `estimate`: "Tahmini hesaplamadır, doktorunun değerlendirmesinin yerine geçmez."
        - `measurements`: "Bu kayıtlar kişisel takip içindir. Değerlerin hakkında doktoruna danış."
        - `contentReview`: "Metinler kaynaklardan özetlenmiştir, bir sağlık profesyoneli tarafından incelenmemiştir."
        - `general`: "Uygulamadaki bilgiler takip ve bilgilendirme amaçlıdır; doktor muayenesinin veya tıbbi önerinin yerine geçmez."
    17. Eski `main.dart` içindeki `MainShell`, `HomeScreen`, `RelaxScreen`, `TrackScreen`, `ProfileScreen`, `FeatureCard` ve sahte veriler ("Merhaba Zeynep", "24. haftasındasın", "6 bardak su", acil durum kartı, Rahatla sekmesi) **silinir**.
    18. `test/widget_test.dart` silinir; yerine aşağıdaki testler.
    19. `.github/workflows/ci.yml` → `flutter` işine `flutter test`'ten önce tasarım denetimi adımı ekle ([tasarım kuralları §6](../../ui/tasarim-kurallari.md#6-kontrol)):
        ```yaml
              - name: Tasarım yasakları
                run: |
                  if git grep -nE "Colors\.(purple|deepPurple|indigo|pink)|fromSeed|Gradient\(|BackdropFilter|ImageFilter\.blur|Icons\.(auto_awesome|smart_toy|psychology)" -- lib; then exit 1; fi
                  if git grep -n "Color(0x" -- lib ':!lib/app/theme.dart'; then exit 1; fi
        ```
        Not: `set -e` altında `! komut` satırı adımı düşürmez; bu yüzden `if … then exit 1` kullanılır.
        (Eski `main.dart` silindiği için bu görevde ilk kez yeşil olur.)
  - **Kabul ölçütleri:**
    - [X] `flutter run` (yapılandırmasız) → çökmüyor, "Yapılandırma eksik" ekranı
    - [X] `flutter run --dart-define-from-file=.env.local.json` → 4 sekmeli kabuk, sekmeler arasında geçiş çalışıyor, her sekmede "Yakında"
    - [X] `lib/` altında "Zeynep", "24. hafta", "bardak su" metni yok (`grep -rn "Zeynep" lib` boş)
    - [X] `lib/main.dart` 3 satır
    - [X] Kodda doğrudan `DateTime.now()` yalnızca `clock.dart` içinde
    - [X] `lib/` altında `fromSeed`, mor tonlar ve `theme.dart` dışında `Color(0x` yok ([tasarım kuralları §6](../../ui/tasarim-kurallari.md#6-kontrol))
  - **Testler:**
    - `test/unit/core/calendar_date_test.dart` (U2): `parse('2026-03-01')`; geçersiz biçimler (`'2026-3-1'`, `'2026-02-30'`, `''`) → `FormatException`; `format(DateTime(2026, 1, 5, 23, 59))` → `'2026-01-05'`; `daysBetween` artık yıl (`2028-02-28` → `2028-03-01` = 2) ve gece yarısına yakın saatler (`DateTime(2026,3,29,0,30)` → `DateTime(2026,3,30,0,30)` = 1); `addDays(DateTime(2026,1,1), 280)` = `2026-10-08`.
    - `test/unit/core/app_config_test.dart`: boş URL, boş anahtar, ikisi de boş (2 sorun), `abc` URL'si, geçerli `http://10.0.2.2:54321`; hata mesajında değerin geçmediği.
    - `test/unit/core/app_failure_test.dart` (U6): her `PostgrestException` kodu doğru türe; `SocketException` → `NetworkFailure`; `userMessageOf(Exception('gizli'))` sonucu `'gizli'` içermiyor.
    - `test/widget/app/app_smoke_test.dart`: `ProviderScope(child: YanibasiApp())` → `NavigationBar` ve 4 etiket görünür; "Takip"e dokununca Takip yer tutucusu görünür. `ConfigErrorApp(problems: ['SUPABASE_URL eksik'])` → "Yapılandırma eksik" ve sorun metni.
  - **Referans:** [architecture §2](../../architecture.md#2-önerilen-mimari), [kod-kaliplari §1, §3, §6](../../kod-kaliplari.md), [ADR-002](../../adr/ADR-002-state-management-and-routing.md)

- [X] **G1.2 — Uygulama kimliği**
  - **Dal:** `chore/g1-uygulama-kimligi` · **Bağımlı:** G1.1 · **Süre:** 3 saat
  - **Amaç:** Kalıcı uygulama kimliğine geçmek (Q16) ve release APK'nın Supabase'e bağlandığını görmek.
  - **Adımlar:**
    1. `android/app/build.gradle.kts`: `namespace = "com.yanibasi.app"`, `applicationId = "com.yanibasi.app"`; `applicationId` üstündeki TODO yorumunu sil.
    2. `android/app/src/main/kotlin/com/example/yanibasi_app/MainActivity.kt` → `android/app/src/main/kotlin/com/yanibasi/app/MainActivity.kt` (`git mv`); ilk satır `package com.yanibasi.app`. Boş kalan `com/example` klasörlerini sil.
    3. `ios/Runner.xcodeproj/project.pbxproj`: `com.example.yanibasiApp` → `com.yanibasi.app`, `com.example.yanibasiApp.RunnerTests` → `com.yanibasi.app.RunnerTests` (6 satır).
    4. `ios/Runner/Info.plist`: `CFBundleDisplayName` → `Yanıbaşı`.
    5. `pubspec.yaml`: `description: "Yanıbaşı: gebelik takip uygulaması (okul projesi)."` (`name: yanibasi_app` **değişmez**; importlar buna bağlı).
    6. (Platform klasörleri `linux/`, `macos/`, `windows/`, `web/` 2026-10-18'de silindi; yalnızca `android/` ve `ios/` var.)
    7. `flutter clean && flutter build apk --release --dart-define-from-file=.env.local.json`. APK'yı telefona kur (`flutter install --release` veya `adb install -r build/app/outputs/flutter-apk/app-release.apk`); yerel Supabase için telefon ve bilgisayar aynı ağda olmalı ve `.env.local.json` içindeki URL bilgisayarın yerel IP'si olmalı ([kod-kaliplari §12](../../kod-kaliplari.md#12-yerel-çalıştırma)). Yerel Supabase hazır değilse `.env.demo.json` ile dene.
  - **Kabul ölçütleri:**
    - [X] `grep -rn "com.example" android ios` sonuç vermiyor
    - [X] Telefonda uygulama adı "Yanıbaşı"
    - [X] Release APK açılıyor ve çökmüyor (auth bağlanınca: giriş isteği ağ hatası vermiyor)
  - **Durum (2026-10-26):** Uygulama kimliği değişiklikleri PR #15 ile `main` dalına birleşti. Android SDK kuruldu ve `Medium Phone API 37.0` emülatöründe debug sürümü başarıyla açıldı.
  - **Testler:** `flutter test` → 17/17 geçti; `grep -rn "com.example" android ios` sonuç vermedi; emülatörde uygulama açıldı.
  - **Kalan doğrulamalar:** Fiziksel Redmi 13 Pro testi yapılamadı; cihaz bilgisayarda görünmedi.
  - **Referans:** [architecture B4, B7](../../architecture.md#12-bulgular-öncelik-sırasıyla), [ANA-PLAN §9.6](../ANA-PLAN.md#96-release-apk-final-teslimi-ve-hocanın-kendi-telefonu)

- [X] **G1.3 — Test yardımcıları ve kalıp doğrulama**
  - **Dal:** `test/g1-test-yardimcilari` · **Bağımlı:** G1.1 · **Süre:** 4 saat
  - **Amaç:** Herkesin widget testini aynı şekilde yazması; `kod-kaliplari.md` örneklerinin gerçekten derlendiğini kanıtlamak (Q13).
  - **Adımlar:**
    1. `test/helpers/pump_app.dart`:
       ```dart
       extension PumpApp on WidgetTester {
         /// Tek bir ekranı/view'u Türkçe yerelleştirme, tema ve isteğe bağlı override'larla açar.
         Future<void> pumpApp(Widget widget, {List<Override> overrides = const []}) async { … }
         /// Uygulamanın gerçek router'ını verilen konumdan açar (rota ve redirect testleri için).
         Future<void> pumpRouterApp({String initialLocation = '/ana-sayfa', List<Override> overrides = const []}) async { … }
       }
       ```
       `pumpApp`: `await initializeDateFormatting('tr_TR')`, ardından `ProviderScope(overrides:, child: MaterialApp(theme: buildAppTheme(), locale: tr_TR, delegates…, home: widget))`. `pumpRouterApp`: `ProviderScope(overrides:, child: YanibasiApp())` ve router'ın `initialLocation`'ı için `routerProvider` yerine `routerProvider`'ın bir `initialLocation` parametresi almasını sağla: `router.dart` içinde `final initialLocationProvider = Provider<String>((ref) => '/ana-sayfa');` ekle ve `GoRouter(initialLocation: ref.watch(initialLocationProvider))` kullan; testte bu sağlayıcıyı override et.
       Riverpod 3'te `Override` türü için gerekirse `import 'package:flutter_riverpod/misc.dart';`.
    2. `test/helpers/test_clock.dart` gerekmez: `FixedClock` `lib/core/time/clock.dart` içinde. Örnek kullanımı `pump_app.dart` dosyasının belge yorumuna yaz.
    3. `test/unit/patterns/riverpod_patterns_test.dart`: [kod-kaliplari §4, §5, §8](../../kod-kaliplari.md#4-repository) kalıplarının **derlenen** bir kopyası, gerçek özellik kodu olmadan:
       - `class _DemoRepository { Future<List<String>> fetch(String id) async => […]; }` + `implements` ile yazılmış `_FakeDemoRepository`
       - `Provider`, `AsyncNotifier` + `AsyncNotifierProvider`, `FutureProvider.autoDispose.family`, kurucu argümanlı `AsyncNotifierProvider.autoDispose.family`, `ref.mounted` kontrolü, `ref.watch(currentUserIdProvider)` ile kullanıcı değişince yeniden kurulma
       - `ProviderContainer(overrides: [...])` ile 4 test: veri gelir; hata `AsyncError` olur; family argümanı iletilir; `currentUserIdProvider` değişince sağlayıcı yeniden çalışır.
    4. Derlenmeyen veya Riverpod 3.4 / go_router 18 API'siyle uyuşmayan her parçayı `docs/kod-kaliplari.md` içinde **düzelt** ve PR açıklamasında listele. Belgenin başındaki "G1.3'te doğrulanacak" notunu "G1.3'te doğrulandı (tarih)" yap.
  - **Kabul ölçütleri:**
    - [X] `pumpApp` ve `pumpRouterApp` en az bir testte kullanılıyor (`app_smoke_test.dart` `pumpRouterApp`'e geçirildi)
    - [X] `riverpod_patterns_test.dart` 4 testle geçiyor
    - [X] `kod-kaliplari.md` doğrulandı notu ve düzeltmeler
  - **Testler:** yukarıdaki dosyalar.
  - **Referans:** [kod-kaliplari §5, §8](../../kod-kaliplari.md#5-controller-riverpod-3-kod-üretimi-yok), [ADR-002](../../adr/ADR-002-state-management-and-routing.md)

- [x] **G1.4 — Auth yönlendirmesi**
  - **Dal:** `feature/g1-yonlendirme` · **Bağımlı:** BT1.4, G1.3 · **Süre:** 1 gün
  - **Amaç:** Oturuma göre doğru ekrana gitmek; çıkışta giriş ekranına dönmek.
  - **Adımlar:**
    1. `lib/core/supabase/supabase_providers.dart` içine: `enum SessionStatus { loading, signedOut, signedIn }` ve
       ```dart
       final sessionStatusProvider = Provider<SessionStatus>((ref) {
         final auth = ref.watch(authStateProvider);
         if (auth.isLoading && !auth.hasValue) return SessionStatus.loading;
         return ref.watch(currentUserIdProvider) == null ? SessionStatus.signedOut : SessionStatus.signedIn;
       });
       ```
    2. `lib/app/redirect.dart`: saf fonksiyon
       ```dart
       String? redirectFor({required String location, required SessionStatus session});
       ```
       Kurallar ([architecture §3](../../architecture.md#3-navigasyon-akışı) madde 1, 2, 3, 6): `loading` → `/acilis` (zaten oradaysa `null`); `signedOut` ve konum `{/giris, /kayit, /sifre-sifirla}` dışında → `/giris`; `signedIn` ve konum `/sifre-sifirla` → `null`; `signedIn` ve konum `{/acilis, /giris, /kayit}` → `/ana-sayfa`; diğer durumlar `null`. Konum karşılaştırması `state.matchedLocation` ile yapılır. M1.3 ve G2.2 bu fonksiyona isimli parametre ekleyecek; parametreleri isimli tut.
    3. `lib/app/router.dart`: `refreshListenable` için `final refresh = ValueNotifier<int>(0); ref.listen(sessionStatusProvider, (_, __) => refresh.value++); ref.onDispose(refresh.dispose);` ve `redirect: (context, state) => redirectFor(location: state.matchedLocation, session: ref.read(sessionStatusProvider))`. Router sağlayıcısı oturum değişince **yeniden oluşturulmamalı** (`ref.read` kullan, `ref.watch` değil).
    4. `/acilis` ekranı: logo yerine uygulama adı + `CircularProgressIndicator`.
  - **Kabul ölçütleri:**
    - [x] Oturumsuz açılış → giriş ekranı; giriş → ana sayfa; çıkış → giriş ekranı, geri tuşu ana sayfaya döndürmüyor
    - [x] Şifre sıfırlama kodunu doğrulayınca ekran `/sifre-sifirla`'da kalıyor (yeni şifre kaydedilmeden ana sayfaya atlamıyor)
    - [x] Uygulama yeniden açılınca oturum sürüyor
  - **Testler:**
    - `test/unit/app/redirect_test.dart`: her kural için en az bir test (W1 mantığı), toplam ≥ 8.
    - `test/widget/app/router_redirect_test.dart` (W1): `pumpRouterApp` + `sessionStatusProvider` override → `signedOut` iken `/takip` açılınca giriş ekranı; `signedIn` iken `/giris` açılınca ana sayfa.
  - **Referans:** [ADR-002](../../adr/ADR-002-state-management-and-routing.md), [security-and-privacy §6.4](../../security-and-privacy.md#64-çıkış-ve-kullanıcı-değişimi)

- [x] **G1.K — Hafta 1 kontrolü**
  - **Dal:** `chore/g1k-kontrol` · **Bağımlı:** G1.1, G1.2, G1.3, G1.4, BT1.5, M1.3 · **Süre:** 2 saat
  - **Adımlar:**
    1. `git switch main && git pull`, ardından `git switch -c chore/g1k-kontrol`.
    2. G1.1–G1.4 kabul ölçütlerini `main` üzerinde tek tek dene.
    3. `flutter analyze && flutter test`; Supabase kuruluysa `supabase db reset && supabase test db`.
    4. Hafta 1 demosunu baştan sona dene: kayıt → giriş → rıza → profil → ana sayfa; şifre sıfırlama (yerelde e-posta yakalayıcıyla); release APK.
    5. Eksik varsa bu maddenin hemen üstüne `G1.F1 — …` düzeltme görevi ekle.
    6. Günlüğe haftalık özet yaz.
    7. [ANA-PLAN §4 Hafta 0 ve Hafta 1](../ANA-PLAN.md#4-hafta-kilometre-taşları-gamze-haftalık-demo-sonunda-işaretler) kilometre taşlarını işaretle.
  - **Kabul ölçütleri:**
    - [x] Bütün hafta 1 maddeleri `[x]` veya F görevi açılmış
    - [x] ANA-PLAN hafta 0–1 işaretlendi

## Hafta 2 (26 Ekim – 1 Kasım): Gebelik takibi

- [x] **G2.1 — Gebelik yaşı hesabı**
  - **Dal:** `feature/g2-gebelik-hesabi` · **Bağımlı:** G1.1 · **Süre:** 1 gün
  - **Amaç:** Uygulamanın çekirdek hesabını saf, kapsamlı test edilmiş bir fonksiyonla yapmak.
  - **Adımlar:**
    1. `lib/features/pregnancy/domain/gestational_age.dart`:
       ```dart
       enum EddSource { doctor, lmp }

       class GestationalAge {
         const GestationalAge({required this.edd, required this.eddSource, required this.gaDays, required this.daysToEdd});
         final DateTime edd;        // tahmini doğum tarihi (yalnızca tarih)
         final EddSource eddSource;
         final int gaDays;          // 280 − (edd − today); negatif olabilir
         final int daysToEdd;       // edd − today; negatifse tarih geçmiş
         int get weeks => gaDays < 0 ? 0 : gaDays ~/ 7;
         int get days => gaDays < 0 ? 0 : gaDays % 7;
         int get trimester => gaDays < 98 ? 1 : (gaDays < 196 ? 2 : 3);
         bool get isPastDue => daysToEdd < 0;
         bool get isBeyond42Weeks => gaDays > 294;
         DateTime get pregnancyStart => CalendarDate.addDays(edd, -280);
       }

       GestationalAge calculateGestationalAge({DateTime? lmpDate, DateTime? doctorDueDate, required DateTime today});
       ```
       - İkisi de `null` → `ArgumentError`.
       - `edd = doctorDueDate ?? CalendarDate.addDays(lmpDate!, 280)` (yalnızca tarih kısmı; `CalendarDate.dateOnly`).
       - `daysToEdd = CalendarDate.daysBetween(today, edd)`, `gaDays = 280 - daysToEdd`.
       - Fonksiyon `DateTime.now()` çağırmaz.
    2. Her alan için belge yorumu (Türkçe).
  - **Kabul ölçütleri:**
    - [x] [data-model §4.5](../../data-model.md#45-zorunlu-birim-test-örnekleri) tablosunun **her** satırı bir testte
    - [x] Fonksiyon saf (Flutter/Riverpod/Supabase importu yok)
  - **Testler:** `test/unit/pregnancy/gestational_age_test.dart` (U1): yalnızca SAT (2026-01-01 → TDT 2026-10-08, 0+0, trimester 1); artık yıl (SAT 2027-06-01 → 2028-03-07); doktor TDT öncelikli (`eddSource == doctor`); trimester sınırları gaDays 97/98/195/196 → 1/2/2/3; TDT günü (40+0, `daysToEdd == 0`); TDT+3 (`isPastDue`, `daysToEdd == -3`); gaDays 294 ve 295 (`isBeyond42Weeks` false/true); gaDays negatif (weeks 0, days 0); `today` 00:30 ve 23:30 aynı sonucu verir; ikisi de null → `ArgumentError`. Toplam ≥ 12 test.
  - **Referans:** [data-model §4](../../data-model.md#4-gebelik-tarihi-hesaplama-kuralları)

- [x] **G2.2 — Gebelik özeti ve başlangıç yönlendirmesi**
  - **Dal:** `feature/g2-gebelik-ozeti` · **Bağımlı:** G2.1, BT2.2, M1.3 · **Süre:** 1 gün
  - **Amaç:** Ana sayfanın gerçek gebelik verisinden beslenmesi; aktif gebeliği olmayan kullanıcının başlangıç formuna gitmesi.
  - **Adımlar:**
    1. `lib/features/pregnancy/presentation/pregnancy_summary_provider.dart`:
       ```dart
       final pregnancySummaryProvider = Provider<AsyncValue<GestationalAge?>>((ref) {
         final today = ref.watch(clockProvider).today();
         return ref.watch(activePregnancyProvider).whenData((p) => p == null
             ? null
             : calculateGestationalAge(lmpDate: p.lmpDate, doctorDueDate: p.doctorDueDate, today: today));
       });
       ```
    2. `redirect.dart`: isimli parametre `PregnancyGate pregnancy` ekle (`enum PregnancyGate { loading, none, active }`). Kural 5: rıza tamam ve `loading` → `/acilis`; `none` ve konum `/baslangic` değil → `/baslangic`; `active` ve konum `/baslangic` → `/ana-sayfa`. `/profil/gebelik` içinde gebelik sonlandırılınca `none` olur ve kullanıcı `/baslangic`'a gider.
    3. `router.dart`: `pregnancyGateProvider` (oturum açık ve rıza var iken `activePregnancyProvider`'dan türetilir; aksi hâlde `loading` değil `none` dönmemeli — oturum yoksa kural 2 zaten önce çalışır) ve `ref.listen` ile `refresh`'e bağla.
    4. `lib/features/home/presentation/home_screen.dart` (`ConsumerWidget`): `HomeView` (GC1.2) çağırır; `displayName` profilden, gebelik bölümü için `AsyncValueView` ile `pregnancySummaryProvider`. Şimdilik bölüm basit bir `AppCard`: "24 hafta 3 gün · 2. trimester" biçiminde gerçek değer (GC2.1 kartı gelince değişecek). Router'da `/ana-sayfa` → `HomeScreen`.
  - **Kabul ölçütleri:**
    - [x] Yeni kullanıcı rıza sonrası başlangıç formuna gidiyor, kayıt sonrası ana sayfada hesaplanan hafta görünüyor (yönlendirme testli; form ekranı BT2.3'te)
    - [x] Sabit "24. hafta" yok; değer fake repository'deki tarihten hesaplanıyor
  - **Testler:**
    - `test/unit/app/redirect_test.dart`: kural 5 için ≥ 4 yeni test.
    - `test/widget/home/home_screen_test.dart` (W4): fake `PregnancyRepository` + `FixedClock(DateTime(2026, 11, 1))` → yükleniyor, hata (tekrar dene), veri (SAT 2026-05-17 → "24 hafta" metni) durumları.
  - **Referans:** [kod-kaliplari §5, §8](../../kod-kaliplari.md#5-controller-riverpod-3-kod-üretimi-yok)

- [x] **G2.K — Hafta 2 kontrolü**
  - **Dal:** `chore/g2k-kontrol` · **Bağımlı:** G2.1, G2.2, BT2.3, M2.1, GC2.1 · **Süre:** 2 saat
  - **Adımlar:** G1.K'deki 1–6. adımlar, bu kez hafta 2 görevleri için. Ek olarak: ana sayfadaki hafta, takvimdeki vurgulu hafta ve haftalık içerik aynı haftayı mı gösteriyor? CI'da `database` işi (M2.2) çalışıyor mu? [ANA-PLAN §4 Hafta 2](../ANA-PLAN.md#hafta-2-gebelik-takibi) kilometre taşlarını işaretle.
  - **Kabul ölçütleri:** [x] Hafta 2 maddeleri `[x]` veya F görevi açılmış · [x] ANA-PLAN hafta 2 işaretlendi

## Hafta 3 (2–8 Kasım): Sağlık günlüğü

- [x] **G3.1 — Ölçüm türleri ve sınırları**
  - **Dal:** `feature/g3-olcum-sinirlari` · **Bağımlı:** G1.1 · **Süre:** 2 saat
  - **Amaç:** Ölçüm türlerini ve giriş aralıklarını tek bir Dart kaynağında tanımlamak (Q15). SQL `CHECK` değerleri bunlarla aynı olacak.
  - **Adımlar:**
    1. `lib/features/measurements/domain/measurement_type.dart`:
       - `enum MeasurementType { weight('weight'), bloodPressure('blood_pressure'), pulse('pulse'), bloodGlucose('blood_glucose'); const MeasurementType(this.dbValue); final String dbValue; static MeasurementType fromDb(String v) => …; }` (bilinmeyen değer → `ArgumentError`). Türkçe etiket: `String get label` → "Kilo", "Tansiyon", "Nabız", "Kan şekeri".
       - `enum GlucoseContext { fasting('fasting'), afterMeal('after_meal'), random('random') }` aynı kalıpla; etiketler "Açlık", "Tokluk", "Rastgele".
    2. `lib/features/measurements/domain/measurement_limits.dart`: `abstract final class MeasurementLimits` → `weightKgMin = 20.0`, `weightKgMax = 300.0`, `systolicMin = 50`, `systolicMax = 260`, `diastolicMin = 30`, `diastolicMax = 160`, `pulseMin = 30`, `pulseMax = 220`, `glucoseMin = 20`, `glucoseMax = 600`, `noteMaxLength = 500`. Dosya başına yorum: "SQL CHECK değerleri (supabase/migrations/*_create_health_measurements.sql) bunlarla aynı olmalı."
  - **Kabul ölçütleri:** [x] değerler [data-model §5.3](../../data-model.md#53-health_measurements-tek-tablo-türe-özgü-kolonlar) ile aynı · [x] enum'lar bilinmeyen değerde hata veriyor
  - **Testler:** `test/unit/measurements/measurement_type_test.dart`: her `dbValue` gidiş-dönüş, bilinmeyen değer hatası.
  - **Referans:** [data-model §5.3](../../data-model.md#53-health_measurements-tek-tablo-türe-özgü-kolonlar)

- [x] **G3.2 — Ölçüm serileri ve tarih aralıkları**
  - **Dal:** `feature/g3-olcum-serileri` · **Bağımlı:** BT3.2 · **Süre:** 4 saat
  - **Amaç:** Liste ile grafiğin aynı aralığı ve aynı veriyi göstermesi.
  - **Adımlar:** `lib/features/measurements/domain/measurement_series.dart`:
    1. `enum MeasurementRange { last7Days, last30Days, sincePregnancyStart }` + Türkçe etiket ("Son 7 gün", "Son 30 gün", "Gebelik başından beri").
    2. `({DateTime from, DateTime to}) rangeBounds(MeasurementRange range, {required DateTime now, required DateTime pregnancyStart})`: `to = now`; `last7Days` → yerel takvimde bugünün 6 gün öncesinin gece yarısı (`CalendarDate.addDays(CalendarDate.dateOnly(now), -6)`); `last30Days` → 29 gün öncesi; `sincePregnancyStart` → `pregnancyStart` (yerel gece yarısı).
    3. `List<Measurement> filterByRange(List<Measurement> items, ({DateTime from, DateTime to}) bounds)`: `measuredAt` sınırlar dahil.
    4. `class WeightPoint { const WeightPoint(this.at, this.kg); final DateTime at; final double kg; }` ve `List<WeightPoint> weightSeries(List<Measurement> items)`: yalnızca `weight` türü, `measuredAt` **artan** sırada.
  - **Kabul ölçütleri:** [x] fonksiyonlar saf · [-] çağıran taraf eşdeğer `CalendarDate.addDays(age.edd, -280)` hesabını kullanıyor; `GestationalAge.pregnancyStart`'a yöneltme davranış değiştirmeyen sonraki bakım düzenlemesine ertelendi
  - **Testler:** `test/unit/measurements/measurement_series_test.dart`: her aralığın sınırları (sınırdaki ölçüm dahil, bir dakika önceki hariç); boş liste; karışık türlerden yalnızca kilo; sıralama.
  - **Referans:** [mvp-scope](../../mvp-scope.md) (tek aralık seçimi)

- [x] **GC3.1 — Ölçüm listesi görünümü** (Gülbahar'dan devralındı, 2026-11-01)
  - **Dal:** `feature/gc3-olcum-listesi` · **Bağımlı:** BT3.2, G3.2 · **Süre:** 1 gün
  - **Adımlar:**
    1. `lib/features/measurements/presentation/measurement_format.dart`: `String formatMeasurementValue(Measurement m)` → "72,5 kg", "120/80 mmHg · nabız 72", "72 atım/dk", "95 mg/dl · açlık"; `String formatMeasuredAt(DateTime local)` → "12 Kas 09:30" (`DateFormat('d MMM HH:mm', 'tr_TR')`). Sayılar `NumberFormat.decimalPattern('tr_TR')`.
    2. `measurement_list_view.dart`: `MeasurementListView({required List<Measurement> items, required MeasurementType? selectedType, required MeasurementRange selectedRange, required void Function(MeasurementType?) onTypeChanged, required void Function(MeasurementRange) onRangeChanged, required VoidCallback onAdd, required void Function(Measurement) onEdit, required Future<void> Function(Measurement) onDelete, Widget? chart})`. Üstte tür çipleri ("Tümü" + 4 tür) ve aralık çipleri; `chart` doluysa listenin üstünde; satır: tür ikonu, değer, tarih, not varsa tek satır özet; kaydırarak veya menüden sil → onay diyaloğu ("Bu ölçümü silmek istiyor musun?"). Boş durum (GC1.0 metni) + "Ölçüm ekle". FAB "+". Altta `Disclaimers.measurements`.
  - **Kabul ölçütleri:** [x] değerler yorumsuz ve renksiz · [x] silme onaylı
  - **Testler:** `test/unit/measurements/measurement_format_test.dart`; `test/widget/measurements/measurement_list_view_test.dart` (W5): boş durum, dört tür satırı, çip seçimi callback'i, silme onayı (Vazgeç → `onDelete` çağrılmaz).


- [x] **GC3.2 — Kilo grafiği** (Gülbahar'dan devralındı, 2026-11-01)
  - **Dal:** `feature/gc3-kilo-grafigi` · **Bağımlı:** G3.2, BT3.3 · **Süre:** 1 gün
  - **Adımlar:**
    1. `flutter pub add fl_chart` (`^1.2.0`).
    2. `lib/features/measurements/presentation/weight_chart.dart`: `WeightChart({required List<WeightPoint> points})`; `LineChart`: x ekseni tarih (kısa Türkçe gün/ay), y ekseni kg (virgüllü), dokununca değer + tarih. `points` boşsa `EmptyState("Grafik için kilo ölçümü ekle.")`; tek noktaysa nokta + "Grafik için en az iki ölçüm gerekli."
    3. `MeasurementListScreen`'de (BT3.3'ün dosyası; Büşra Tıraş'ı PR'a ekle) seçili tür "Tümü" veya "Kilo" iken `chart: WeightChart(points: weightSeries(items))` ver. Liste ve grafik **aynı** filtrelenmiş listeden beslenir.
  - **Kabul ölçütleri:** [x] liste ve grafik aynı aralığı gösteriyor · [x] boş ve tek nokta durumları
  - **Testler:** widget testi: boş, tek nokta, üç nokta (`LineChart` bulunur).


- [x] **G3.R — Demo haftalarının ve tehlike işaretlerinin içerik incelemesi** (Gülbahar'dan devralındı, 2026-11-01)
  - **Dal:** `content/g3-icerik-incelemesi` · **Bağımlı:** BY2.F1, BY4.2 · **Süre:** 4 saat
  - **Amaç:** 37 haftanın hepsi hâlâ `draft`; uygulama her haftada "hazırlanıyor" gösteriyor. Sunumda kullanılacak metinlerin yazandan farklı bir kişi tarafından kaynakla karşılaştırılıp yayımlanması (Q14).
  - **Adımlar:**
    1. 8, 12, 16, 20, 24, 28, 32, 36 ve 40. haftaları [PR #46](https://github.com/GamzeNurAslan/YaniBasi/pull/46) kontrol listesiyle, kaynağın tam sayfasını okuyarak cümle cümle karşılaştır. Bu karşılaştırmayı bir kişi yapar; Claude Code yerine geçmez.
    2. Onaylanan her hafta için `assets/content/weekly_tr.json` içinde `reviewed_by: "Gamze Nur Aslan"`, `reviewed_on: "<tarih>"`, `status: "published"` yap; yanlış cümleleri düzelt.
    3. Tehlike işaretlerini (BY4.2, rehber madde 6.2) kaynakla karşılaştır; sonucu PR açıklamasına yaz.
    4. Kalan 28 hafta `draft` kalabilir; zaman kalırsa aynı yöntemle yayımlanır. Hâlâ taslak olanları BY6.2 listeler.
  - **Kabul ölçütleri:** [x] 9 hafta `published` · [x] `reviewed_by`, `written_by`'dan farklı · [x] tehlike işaretleri incelendi · [x] içerik doğrulama testi geçiyor
  - **Testler:** `flutter test test/unit/content/`.
  - **Referans:** [content-strategy §4–6](../../content-strategy.md#4-gözden-geçirme-süreci), [karar kaydı Q14](../../open-questions.md#q14-sağlık-içeriğini-gözden-geçiren)

- [x] **G3.S — Paket S kararı (hafta 3 çarşamba)**
  - **Dal:** yok (elle) · **Bağımlı:** G3.1 · **En erken:** 2026-11-04 · **Süre:** 15 dk
  - **Adımlar:** `git log origin/main --oneline` içinde `BY3.1:`, `BT3.2:`, `M3.1:` var mı bak. Hepsi varsa paket S **yapılacak**, yoksa **ertelendi**. Kararı günlüğüne yaz ve ekip kanalına duyur; G3.K'de ANA-PLAN §4 Hafta 3'e işle.
  - **Kabul ölçütleri:** [x] Karar günlükte ve kanalda

- [x] **G3.F1 — Takip ekranı küçük ekran taşması**
  - **Dal:** `fix/g3-kucuk-ekran-tasmasi` · **Bağımlı:** G3.K · **Süre:** 2 saat
  - **Bulgu:** 360 dp genişlik ve 1,3 yazı ölçeğinde Takip ekranı `BOTTOM OVERFLOWED BY 857 PIXELS` hatası veriyor.
  - **Kabul ölçütü:** GC3.1 ve GC3.2 ekranları 360 dp / 1,3 yazı ölçeğinde taşmadan görüntüleniyor.

- [x] **G3.K — Hafta 3 kontrolü**
  - **Dal:** `chore/g3k-kontrol` · **Bağımlı:** G3.1, G3.2, BT3.3, GC3.2, M3.1 · **Süre:** 2 saat
  - **Adımlar:** G1.K adımları, hafta 3 için. Ek: dört ölçüm türü eklenip düzenlenip silinebiliyor mu; aynı aralıkta liste ve grafik aynı kilo değerlerini gösteriyor mu; `measurement_limits` ile SQL eşleşme testi (BT3.1) geçiyor mu; GC3.1 ve GC3.2 ekranları 360 dp ve 1,3 yazı ölçeğinde taşmıyor mu (GC3.K'den). ANA-PLAN hafta 3 kilometre taşlarını ve paket S kararını işaretle.
  - **Kabul ölçütleri:** [x] Hafta 3 maddeleri `[x]` veya F görevi · [x] ANA-PLAN hafta 3 işaretlendi

## Hafta 4 (9–15 Kasım): Randevular

- [x] **G4.1 — Hatırlatma zamanı**
  - **Dal:** `feature/g4-hatirlatma-zamani` · **Bağımlı:** G1.1 · **Süre:** 3 saat
  - **Amaç:** Bildirimin ne zaman kurulacağını saf bir fonksiyonla belirlemek.
  - **Adımlar:** `lib/features/appointments/domain/reminder_time.dart`:
    ```dart
    /// Bildirimin zamanı; kurulmaması gerekiyorsa null.
    DateTime? reminderTimeFor({
      required DateTime scheduledAt,   // randevu anı (UTC veya yerel; karşılaştırma mutlak zamanla)
      required int? offsetMinutes,     // null = hatırlatma yok
      required bool isPlanned,         // status == planned
      required DateTime now,
    });
    ```
    `null` döner: `offsetMinutes == null`, `!isPlanned`, `offsetMinutes < 0` veya `> 10080`, ya da hesaplanan an `now`'dan önce veya eşit. Aksi hâlde `scheduledAt.subtract(Duration(minutes: offsetMinutes))`.
    Ek olarak `const reminderOffsetOptions = <int?>[null, 60, 1440, 2880];` ve etiketleri ("Yok", "1 saat önce", "1 gün önce", "2 gün önce") aynı dosyada.
  - **Kabul ölçütleri:** [x] saf fonksiyon · [x] seçenekler tek yerde
  - **Testler:** `test/unit/appointments/reminder_time_test.dart` (U4 parçası): her `null` koşulu; geçerli durum; aynı an için `DateTime.utc` ve yerel `DateTime` girdileri aynı sonucu verir; sınır (hesaplanan an == now → null).
  - **Referans:** [ADR-007 bildirim davranışı](../../adr/ADR-007-external-integrations.md#bildirim-davranışı-mvp)

- [x] **G4.2 — Ana sayfa özeti**
  - **Dal:** `feature/g4-ana-sayfa-ozeti` · **Bağımlı:** BT4.2, BT4.3, GC2.3 · **Süre:** 1 gün
  - **Amaç:** Ana sayfada gebelik, yaklaşan randevu ve hazırlık listesi ilerlemesini birlikte göstermek.
  - **Adımlar:**
    1. `lib/features/home/presentation/home_summary_provider.dart`: `class HomeSummary { final GestationalAge? pregnancy; final Appointment? nextAppointment; final ({int done, int total})? checklist; }` ve `final homeSummaryProvider = FutureProvider<HomeSummary>((ref) async { … })`: `ref.watch(currentUserIdProvider)`; `pregnancySummaryProvider`, BT4.2'nin yaklaşan randevu sağlayıcısı (ilk `planned` ve `scheduledAt > now`) ve BT4.3'ün checklist ilerlemesi.
    2. `HomeView`'a `nextAppointment` ve `checklistProgress` bölümleri: yaklaşan randevu kartı (başlık + "12 Kasım 14:00", dokununca `/randevular/:id`), hazırlık listesi kartı ("Hastane çantası: 12/30", dokununca `/ana-sayfa/hazirlik`), randevu yoksa "Yaklaşan randevun yok" + "Randevu ekle".
    3. `HomeScreen` `homeSummaryProvider`'ı kullanır.
  - **Kabul ölçütleri:** [x] randevu ekleyip ana sayfaya dönünce kart güncel · [x] hiçbir kart sahte veri göstermiyor
  - **Testler:** `test/widget/home/home_screen_test.dart` genişletilir: randevu var/yok, liste ilerlemesi, bir kaynak hata verince diğer bölümlerin görünmesi (hata yalnızca o kartta).
  - **Referans:** [ADR-003 karar 4](../../adr/ADR-003-data-access-and-data-models.md#veri-erişimi)

- [x] **G4.K — Hafta 4 kontrolü**
  - **Dal:** `chore/g4k-kontrol` · **Bağımlı:** G4.1, G4.2, BT4.4, M4.1 · **Süre:** 2 saat
  - **Adımlar:** G1.K adımları, hafta 4 için; tamamlanan görevlerin test, CI ve ANA-PLAN kilometre taşlarını kontrol et. Gerçek Android cihaz bildirim/izin doğrulaması GC4.2 ile proje sonu cihaz kabulüne bırakıldı.
  - **Kabul ölçütleri:** [x] Hafta 4 maddeleri `[x]` veya F görevi · [x] ANA-PLAN'da erteleme kararı kaydedildi
  - **Karar (2026-11-05):** Yerel bildirim, izin reddi ve uygulama yeniden açılışındaki kalıcılık doğrulaması GC4.2 ile proje sonu cihaz kabulüne taşındı.

## Hafta 5 (16–22 Kasım): Kapı, hazırlık ve rapor

- [x] **G5.0 — Kapı kontrolü (hafta 5 ilk gün)**
  - **Dal:** `chore/g5-kapi` · **Bağımlı:** G4.K · **En erken:** 2026-11-05 (takvim kararıyla erkene alındı) · **Süre:** 3 saat
  - **Amaç:** PDF paketine (P) başlanıp başlanmayacağına kanıtla karar vermek (Q7).
  - **Adımlar:**
    1. `main` üzerinde E1–E8 adımlarını ([testing-strategy §6](../../testing-strategy.md#6-entegrasyon-uçtan-uca-testi-integration_test)) yerel Supabase + emülatörde **elle** uygula; her adımın sonucunu günlüğe yaz.
    2. `supabase db reset && supabase test db` → hepsi yeşil mi?
    3. GitHub'da son `main` CI çalışması yeşil mi?
    4. Üçü de evetse: ANA-PLAN §4 Hafta 5'te "PDF ☒ yapılacak". Hayırsa "☒ ertelendi", ANA-PLAN §6'ya nedenini yaz; bu planda G5.1'i `[-]` yap ve ekip kanalına duyur.
  - **Kanıt (2026-11-05):** E1–E8 yerel Supabase ve Android emülatöründe geçti. B istemcisiyle A'nın randevu ve ölçüm kimliklerine doğrudan erişim `[]` döndü. `supabase test db` 208/208 geçti; `main` CI #462’de `flutter` ve `database` işleri yeşil.
  - **Karar (2026-11-05):** Paket P yapılacak. PDF raporu görevleri başlayabilir.
  - **Kabul ölçütleri:** [x] Karar ANA-PLAN'da kanıtıyla · [x] ekip bilgilendirildi
  
- [x] **G5.1 (P) — Rapor verisi**
  - **Dal:** `feature/g5-rapor-verisi` · **Bağımlı:** G5.0 · **Süre:** 1 gün
  - **Amaç:** PDF ve önizleme için içeriği saf bir fonksiyonla hazırlamak.
  - **Adımlar:** `lib/features/report/domain/report_data.dart`:
    1. `class ReportOptions { final DateTime from; final DateTime to; final Set<MeasurementType> types; final bool includeAppointments; final bool includeQuestions; }` (`==`/`hashCode` elle yazılır; family anahtarı olacak).
    2. `class ReportData { final String? displayName; final GestationalAge? pregnancy; final DateTime generatedAt; final List<Measurement> measurements; final List<({Appointment appointment, List<AppointmentQuestion> questions})> appointments; final ReportOptions options; bool get isEmpty; }`
    3. `ReportData buildReportData({required ReportOptions options, required DateTime now, String? displayName, GestationalAge? pregnancy, required List<Measurement> measurements, required List<Appointment> appointments, required Map<String, List<AppointmentQuestion>> questionsByAppointment})`: tarih aralığı ve tür filtresi; ölçümler `measuredAt` artan; randevular `scheduledAt` artan; `includeQuestions == false` ise soru listeleri boş; iptal edilmiş randevular dahil değil.
    4. Raporda e-posta, kullanıcı kimliği, randevu notları (`notes`) **yer almaz**; yalnızca soru ve `answer_note`.
  - **Kabul ölçütleri:** [x] saf · [x] e-posta/kimlik alanı yok
  - **Testler:** `test/unit/report/report_data_test.dart`: boş veri (`isEmpty`); tür filtresi; aralık sınırları; sıralama; `includeQuestions` kapalı; iptal randevusu dışarıda.
  - **Referans:** [ADR-007 PDF](../../adr/ADR-007-external-integrations.md)

- [x] **GC5.1 (P) — Rapor önizleme görünümü** (Gülbahar'dan devralındı, 2026-11-01)
  - **Dal:** `feature/gc5-rapor-onizleme` · **Bağımlı:** G5.1 · **Süre:** 1 gün
  - **Adımlar:** `lib/features/report/presentation/report_preview_view.dart`: `ReportPreviewView({required ReportData data, required VoidCallback onShare, bool isGenerating = false})`. Flutter widget'larıyla PDF'in aynısı: başlık "Yanıbaşı kişisel kayıt özeti", oluşturma tarihi, ad (varsa), gebelik haftası ve TDT, seçilen aralık, ölçüm tablosu (tarih, tür, değer), randevular ve sorular/notlar, alt bilgi "Bu rapor kişisel kayıtlardan oluşturulmuştur, tıbbi değerlendirme içermez." `data.isEmpty` → `EmptyState("Bu aralıkta kayıt yok.")`, paylaş düğmesi devre dışı.
  - **Kabul ölçütleri:** [x] e-posta ve kullanıcı kimliği görünmüyor · [x] yorum/renk yok
  - **Testler:** widget testi: boş ve dolu rapor.

- [x] **G5.K — Hafta 5 kontrolü**
  - **Dal:** `chore/g5k-kontrol` · **Bağımlı:** G5.0, BY5.1 · **Süre:** 2 saat
  - **Adımlar:** G1.K adımları, hafta 5 için. P yapıldıysa: rapor oluşturuluyor, Türkçe karakterler doğru, paylaşımı kullanıcı başlatıyor, dosya adında isim yok, M5.2 testi geçiyor. P ertelendiyse GC5.1 `[-]` (GC5.K'den). ANA-PLAN hafta 5'i işaretle.
  - **Kanıt (2026-11-19):** `flutter analyze` temiz; rapor PDF'i, Türkçe karakterler, kullanıcı onaylı paylaşım, kişisel veri içermeyen dosya adı ve A→B rapor izolasyonu testleri 15/15 geçti. `supabase db reset && supabase test db` sonucu 11 dosya ve 224 pgTAP testi PASS.
  - **Kabul ölçütleri:** [x] Hafta 5 maddeleri `[x]`/`[-]` veya F görevi · [x] ANA-PLAN hafta 5 işaretlendi

## Hafta 6 (23–29 Kasım): Entegrasyon

- [x] **G6.1 — Uçtan uca test (E1–E8)**
  - **Dal:** `test/g6-uctan-uca` · **Bağımlı:** G5.0 · **Süre:** 2 gün
  - **Amaç:** Çekirdek akışı tekrar çalıştırılabilir bir testle kanıtlamak.
  - **Adımlar:**
    1. `flutter pub add 'dev:integration_test:{"sdk":"flutter"}'`
    2. `lib/app/bootstrap.dart`: `bootstrap({List<Override> overrides = const []})` → `ProviderScope(overrides: overrides, …)`. Testten `FixedClock` geçirebilmek için.
    3. `integration_test/helpers/local_only.dart`: `SUPABASE_URL` `http://127.0.0.1`, `http://localhost` veya `http://10.0.2.2` ile başlamıyorsa `fail('Uçtan uca test yalnızca yerel Supabase ile çalışır')`. Her testin ilk satırında çağrılır.
    4. `integration_test/app_flow_test.dart`: E1–E8 ([testing-strategy §6](../../testing-strategy.md#6-entegrasyon-uçtan-uca-testi-integration_test)). Benzersiz e-posta: `a.<zaman damgası>@example.com`. E3'te beklenen değer `calculateGestationalAge` ile aynı girdiden hesaplanır. E6 (yeniden başlatma) uygulamayı yeniden pump ederek yapılır; gerçek süreç yeniden başlatması manuel listede kalır. E8'de B'nin istemcisiyle A'nın ölçüm `id`'sine `select` → boş liste.
    5. Çalıştırma: `supabase start` → emülatör açık → `flutter test integration_test/app_flow_test.dart --dart-define-from-file=.env.local.json`. Komutu `integration_test/README.md` dosyasına yaz.
  - **Kabul ölçütleri:** [x] E1–E8 yerelde geçiyor · [x] bulut URL'siyle çalıştırınca test başlamadan duruyor
  - **Testler:** kendisi; sonuç PR açıklamasında.
  - **Referans:** [testing-strategy §6–7](../../testing-strategy.md#6-entegrasyon-uçtan-uca-testi-integration_test)

- [x] **G6.2 — Hata takibi ve triyaj**
  - **Dal:** `fix/g6-triyaj` (düzeltmeler için) · **Bağımlı:** G6.1 · **Süre:** hafta boyunca
  - **Adımlar:**
    1. GitHub → Issues → Labels: `kritik`, `yüksek`, `orta`, `düşük` ve modül etiketleri (`auth`, `gebelik`, `ölçüm`, `randevu`, `içerik`, `güvenlik`, `arayüz`).
    2. Hafta 6'da gelen her issue'ya öncelik + modül + sorumlu ata. Kritik/yüksek olanlar aynı gün sahibine bildirilir.
    3. Tarih/hesap hatalarını (Gamze'nin alanı) düzelt; her düzeltme için önce kırmızı olan bir test ekle.
  - **Kanıt (2026-11-18):** Öncelik (`kritik`, `yüksek`, `orta`, `düşük`) ve modül etiketleri oluşturuldu. Açık #130, `orta` + `arayüz` olarak GamzeNurAslan'a atandı; açık `kritik` veya `yüksek` issue yok.
  - **Kabul ölçütleri:** [x] açık kritik/yüksek issue yok · [x] her düzeltmede regresyon testi

- [-] **G6.F1 — macOS eklenti kaydı** (Büşra Yaşar'a devredildi, 2026-11-19)
  - **Dal:** `fix/g6f1-macos-eklenti-kaydi` · **Bağımlı:** GC4.2, GC5.2 · **Süre:** 30 dk
  - **Amaç:** macOS'ta bildirim ve PDF paylaşım eklentilerinin kayıtlarının güncel olduğunun doğrulanması.
  - **Adımlar:** macOS'ta `flutter pub get` çalıştır; oluşan `macos/Flutter/GeneratedPluginRegistrant.swift` farkını gözden geçir; `flutter build macos` ile derlemeyi doğrula. Doğrulanmış kayıt değişikliğini ayrı PR ile ekle.
  - **Kanıt (2026-11-19):** Windows'ta `flutter pub get`, bildirim, saat dilimi ve paylaşım eklentilerini `GeneratedPluginRegistrant.swift` dosyasına ekledi. `flutter build macos` Windows'ta desteklenmediği için macOS derlemesi bekliyor.
  - **Kabul ölçütleri:** [-] macOS derlemesi Windows ortamında doğrulanamadı; görev devredildi ve sonraki bakım sürümünde macOS gerekir · [x] üretilmiş eklenti kaydı gözden geçirildi
  - **Devir:** macOS derlemesi ve son doğrulama Büşra Yaşar (`yasarbusra`) tarafından kendi planındaki G6.F1 kapsamında sürdürülecek.

- [x] **G6.K — Hafta 6 kontrolü**
  - **Dal:** `chore/g6k-kontrol` · **Bağımlı:** G6.1, G6.2, M6.1, BT6.1 · **Süre:** 2 saat
  - **Adımlar:** G1.K adımları, hafta 6 için: E1–E8 geçiyor; R1–R16 matrisi çalıştırıldı (M6.1); açık kritik/yüksek issue yok. ANA-PLAN hafta 6'yı işaretle.
  - **Kanıt (2026-11-19):** G6.1'in E1–E8 akışı geçti. Yerelde `supabase db reset && supabase test db` sonucu 11 dosya ve 224 testle başarılı; R1–R16 matrisinde kritik bulgu yok. GitHub Issues'ta açık `kritik` veya `yüksek` issue yok.
  - **Kabul ölçütleri:** [x] ANA-PLAN hafta 6 işaretlendi

## Hafta 7 (30 Kasım – 6 Aralık): Final

- [x] **G7.1 — Mimari belgesinin son hâli**
  - **Dal:** `docs/g7-mimari` · **Bağımlı:** G6.K · **Süre:** 3 saat
  - **Adımlar:** `docs/architecture.md` §1 "Mevcut durum" bölümünü uygulandığı hâliyle yeniden yaz (gerçek dizin ağacı: `find lib -name "*.dart"`), §3 rotaları kontrol et, gebelik hesabı algoritmasını (formüller + örnek) ekle, değişen kararları ilgili ADR'ye "Sonuç" notu olarak yaz.
  - **Kanıt (2026-11-19):** `lib/` altındaki güncel Dart dosyaları, `router.dart` rota tablosu ve `gestational_age.dart` hesap kuralı mimari belgesine işlendi. ADR-001–ADR-007'ye uygulama sonuç notları eklendi.
  - **Kabul ölçütleri:** [x] belgedeki dizin ağacı koddakiyle aynı

- [x] **G7.2 — Demo senaryosu**
  - **Dal:** `docs/g7-demo-senaryosu-v2` · **Bağımlı:** BY7.3 · **Süre:** 2 saat
  - **Adımlar:** `docs/demo-senaryosu.md`: Büşra Yaşar'ın persona metniyle (BY7.3) adım adım sunum akışı, her adımda kim konuşuyor, hangi ekran, hangi demo hesabı; yedek plan ([ANA-PLAN §9.7](../ANA-PLAN.md#97-demo-öncesi-kontrol-listesi-her-haftalık-demodan-önceki-gün)).
  - **Kabul ölçütleri:** [x] senaryo bir prova ile denendi
  - **Kanıt (2026-11-28):** Bulut demo projesine bağlı release APK, Redmi Note 13 Pro 5G (Android 14) üzerinde Ayşe'nin 24+0 senaryosuyla baştan sona denendi. Ölçüm, randevu ve sorular, hazırlık, rapor önizleme, tehlike işaretleri ve yeniden açılışta kalıcılık geçti; Elif hesabında Ayşe verileri görünmedi.

- [x] **GC7.2 — Release APK** (Gülbahar'dan devralındı, 2026-11-01)
  - **Dal:** `chore/gc7-release-apk` · **Bağımlı:** GC7.1 · **Süre:** 3 saat
  - **Adımlar:** `git switch main && git pull` → `flutter clean` → `flutter build apk --release --dart-define-from-file=.env.demo.json` → `build/app/outputs/flutter-apk/app-release.apk`. Gerçek cihaza kur ([ANA-PLAN §9.6](../ANA-PLAN.md#96-release-apk-final-teslimi-ve-hocanın-kendi-telefonu)), demo hesabıyla E1–E8 adımlarını elle dene, sonuçları `docs/test-kayitlari/final-apk.md` dosyasına yaz (cihaz, Android sürümü, APK'nın SHA-256 özeti: `certutil -hashfile app-release.apk SHA256` veya `shasum -a 256`). Bu kayıt dosyası ve günlük girdisiyle PR aç (`GC7.2: Release APK denemesi`). APK'yı G7.3'te Release'e eklemek için sakla. **APK'yı repoya commit'leme.**
  - **İlerleme (2026-11-28):**
    - [x] Güncel `origin/main` (`d860381`) temelinden izole `chore/gc7-release-apk` çalışma alanı oluşturuldu.
    - [x] `flutter clean` çalıştırıldı.
    - [x] Bulut demo yapılandırmasıyla `flutter build apk --release --dart-define-from-file=.env.demo.json` başarılı; APK üretildi.
    - [x] APK SHA-256 özeti çıkarıldı; `docs/test-kayitlari/final-apk.md` ve günlük kaydı eklendi.
    - [x] APK Git dışında saklandı; repoya eklenmedi.
    - [x] Redmi Note 13 Pro 5G (Android 14) üzerinde kurulum, bulut demo bağlantısı ve E1–E8 manuel akışı geçti.
    - [x] Son kayıtla commit, push ve `GC7.2: Release APK denemesi` PR'ı (#194).
  - **Kabul ölçütleri:** [x] APK temiz bir telefonda kuruluyor ve bulut demo projesine bağlanıyor · [x] E1–E8 elle geçti

- [x] **G7.3 — Sürüm `v1.0.0`**
  - **Dal:** yok (etiket ve Release, `main` üzerinden) · **Bağımlı:** GC7.2, G7.1, G7.2 · **Süre:** 1 saat
  - **Adımlar:** `git switch main && git pull && git tag -a v1.0.0 -m "Yanıbaşı v1.0.0" && git push origin v1.0.0` (etiket push'u kanca tarafından engellenmez). GitHub → Releases → `v1.0.0`: sürüm notları (özellikler, bilinen sınırlamalar, kurulum bağlantısı), GC7.2'nin APK'sını ekle.
  - **Kanıt (2026-11-28):** `v1.0.0` açıklamalı etiketi `7974807` commitini işaretliyor. [Yanıbaşı v1.0.0 Release](https://github.com/GamzeNurAslan/YaniBasi/releases/tag/v1.0.0) yayımlandı; `yanibasi-release-d860381-20261128.apk` (66,4 MB) indirilebilir. SHA-256: `41eb007e1167fdc3e6ec06df8b1acc9efadc9084eb4b747571c769be9c01409e`.
  - **Kabul ölçütleri:** [x] Release sayfasında APK indirilebiliyor

- [x] **G7.K — Final kontrolü**
  - **Dal:** `chore/g7k-kontrol` · **Bağımlı:** G7.3, M7.3, BT7.2 · **Süre:** 2 saat
  - **Adımlar:** G1.K adımları, son kez: bütün planlarda açık görev başlığı kalmadı (ertelenen M7.6 `[-]` ve nedeni yazıldı); ANA-PLAN hafta 7 kilometre taşlarını işaretle; günlüğe proje özeti.
  - **Kanıt (2026-11-28):** `flutter analyze` sorunsuz; `flutter test` 741/741; yerel `supabase db reset && supabase test db` 11 dosya/224 test PASS. M7.3 bulut kontrolünde demo dışı hesap 0 ve içerik denetimi temiz çıktı. ANA-PLAN Hafta 7'nin dört kilometre taşı işaretlendi. Plan taramasında kalan `[ ]` satırları yalnızca işaret açıklamaları ve ANA-PLAN §9.7'nin tekrar kullanılabilir demo öncesi kontrol listesi.
  - **Kabul ölçütleri:** [x] ANA-PLAN'daki bütün kilometre taşları işaretli
