# Büşra Tıraş — Plan

- **Alan:** Kimlik doğrulama ve veri işlemleri: yerel Supabase, tablo migration'ları, repository'ler, controller'lar, ekranların veriye bağlanması, buluta migration uygulama; arayüz cilası ve son düzenlemeler (GC6.1, GC7.1). Hazırlık listesi verisi (BT4.3) Büşra Yaşar'a devredildi.
- **Sahip olduğu dosyalar** ([ANA-PLAN §7](../ANA-PLAN.md#7-ortak-dosya-sahipleri)): `supabase/config.toml`, `supabase/templates/`, `supabase/seed.sql`, `supabase/README.md`, `supabase/migrations/*_create_*.sql`, `lib/core/supabase/`, `lib/features/*/data/`, `*_screen.dart` dosyalarının çoğu.
- **PR'larının gözden geçiricisi:** Gamze. Migration içeren PR'larda **Meyrem de onaylar** ([ANA-PLAN §8](../ANA-PLAN.md#8-gözden-geçirme-eşleşmeleri)).
- **Ek görev:** Buluta `supabase db push` yalnızca senin tarafından (yedek: Gamze) ve yalnızca `main` dalından yapılır. Her K maddesinde o haftanın migration'larını buluta uygularsın.
- **Günlük:** [gunluk.md](gunluk.md) · **Komut:** `/durum büşra t`
- **Duyuru (2026-11-01):** Gülbahar projeden ayrıldı, görevleri dağıtıldı ([ANA-PLAN §2.2](../ANA-PLAN.md#22-gülbaharın-görevlerinin-dağılımı)). Sana geçen görevler: GC6.1, GC7.1. BT3.2 (#76) birleşti ve modeli de içeriyor, bu yüzden BT3.M kapatıldı; `feature/bt3-olcum-modeli` dalı artık gerekmez. **Açık kalan:** #76 M3.1'den önce birleştiği için gerçek istek denemesi yapılmadı; bu ölçüt BT3.3'e taşındı. BT3.3 ve BT4.2 şu an M3.1, M4.1, GC3.1 ve BT4.M'yi bekliyor; beklemek yerine bunlardan birini devralabilirsin. BT4.3 ve `checklist_screen.dart` Büşra Yaşar'a geçti; BT4.4 artık onları beklemiyor. Bir iş, sahibi yapamadığı için bekliyorsa `/durum <adın> <ID>` ile sen yapabilirsin ([§2.1](../ANA-PLAN.md#21-devralma-kuralı)); izin veya onay beklemen gerekmez.
- **Duyuru (2026-11-19):** M7.1 (RLS son kontrolü: `supabase link` + `db diff`) bulut erişimin olduğu için sana devredildi. Hafta 7 bölümünde, BT7.K'den önce.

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

## Migration kuralları (yalnızca senin için)

- Yeni migration: `supabase migration new <ad>` → `supabase/migrations/<zaman damgası>_<ad>.sql`. Adlar: `create_<tablo>`, `drop_legacy_tables`, `create_common_functions`.
- Tablo migration'ı tabloyu **RLS açık ve kilitli** oluşturur, politika ve GRANT **yazmaz** ([kod-kaliplari §9](../../kod-kaliplari.md#9-migration-büşra-tıraş-ve-rls-meyrem)):
  ```sql
  alter table public.<tablo> enable row level security;
  revoke all on public.<tablo> from anon, authenticated;
  ```
  GRANT ve politikaları Meyrem ayrı bir `rls_<tablo>` migration'ıyla ekler. Bu yüzden tablo PR'ın birleştikten sonra ilgili repository görevine (`BT<n>.2`) ancak Meyrem'in RLS PR'ı birleşince başlanır.
- `main`'e birleşmiş bir migration dosyası **değiştirilmez**; düzeltme yeni migration ile yapılır.
- Her migration PR'ından önce: `supabase db reset` (hatasız) ve `supabase test db` (Meyrem'in testleri yeşil).
- Kolon adları, türleri ve kısıtlar [data-model §5](../../data-model.md#5-önerilen-tablolar) ile **birebir** aynıdır. Farklılaşman gerekiyorsa önce data-model'i güncelleyen PR açılır.

---

## Hafta 0 (19 Ekim, ilk gün)

- [x] **BT0.1 — Kurulum ve ilk PR**
  - **Dal:** `chore/busra-tiras-baslangic` · **Bağımlı:** — · **Süre:** 2–3 saat
  - **Amaç:** Herkesle aynı araçlarla çalışmak; Supabase'i yerelde çalıştırabilecek ortamı kurmak.
  - **Adımlar:**
    1. Flutter **3.47.7 stable** kur (başka projeler için farklı sürüm gerekiyorsa FVM: `fvm install 3.47.7 && fvm use 3.47.7`). `flutter --version` → 3.47.7.
    2. `git clone https://github.com/GamzeNurAslan/YaniBasi.git && cd YaniBasi`
    3. `git config core.hooksPath .github/hooks`
    4. `cp .env.example.json .env.local.json` (PowerShell: `Copy-Item .env.example.json .env.local.json`).
    5. `flutter pub get && flutter test` → geçmeli.
    6. **Docker Desktop** kur ve çalıştır (`docker info` hatasız). **Supabase CLI**: Windows `scoop install supabase` (scoop yoksa önce https://scoop.sh), macOS `brew install supabase/tap/supabase`. `supabase --version`.
    7. Oku: `docs/README.md`, `docs/planlar/ANA-PLAN.md`, `docs/kod-kaliplari.md`, `docs/data-model.md`, `docs/security-and-privacy.md §3–6`, bu plan.
    8. `gunluk.md`'ye ilk girdini ekle; commit `BT0.1: Kurulum ve günlük başlangıcı`; push; PR; Gamze onaylasın; squash merge.
  - **Kabul ölçütleri:**
    - [x] `flutter --version` 3.47.7, `flutter test` geçiyor
    - [x] `git config core.hooksPath` → `.github/hooks`
    - [x] `docker info` ve `supabase --version` çalışıyor
    - [x] PR birleşti
  - **Testler:** `flutter test`
  - **Referans:** [.claude/CLAUDE.md](../../../.claude/CLAUDE.md)

## Hafta 1 (19–25 Ekim): Auth ve profil

- [x] **BT1.1 — Yerel Supabase**
  - **Dal:** `feature/bt1-supabase-yerel` · **Bağımlı:** BT0.1 · **Süre:** 4 saat
  - **Amaç:** Herkesin aynı yerel veritabanıyla geliştirmesi; e-posta doğrulaması kapalı, şifre sıfırlama kodla (Q4).
  - **Adımlar:**
    1. Kökte `supabase init` (VS Code/IntelliJ ayarı sorulursa "N"). `supabase/config.toml` ve `supabase/.gitignore` oluşur.
    2. `supabase/config.toml` düzenle:
       - `project_id = "yanibasi"`
       - `[db]` → `major_version` = Gamze'nin `docs/ortam.md` dosyasına yazdığı bulut Postgres sürümü.
       - `[auth]` → `minimum_password_length = 8`
       - `[auth.email]` → `enable_signup = true`, `enable_confirmations = false`, `otp_length = 6`, `otp_expiry = 3600`
       - Şablon bölümü ekle:
         ```toml
         [auth.email.template.recovery]
         subject = "Yanıbaşı şifre sıfırlama kodun"
         content_path = "./supabase/templates/recovery.html"
         ```
    3. `supabase/templates/recovery.html`: Gamze'nin G0.3'te buluta koyduğu şablonla aynı metin; kod `{{ .Token }}` ile gösterilir. Başka kişisel bilgi yok.
    4. `supabase/seed.sql`: şimdilik yalnızca yorum: `-- Sentetik demo verisi BT7.2'de eklenecek. Gerçek kişi verisi YOK.`
    5. `supabase start` → çıktıdaki **API URL**, **Publishable key**, **Studio URL**, e-posta yakalayıcı (Mailpit/Inbucket) URL'sini not et. `supabase status` aynı bilgiyi tekrar gösterir.
    6. `.env.local.json` (commit'lenmez): `SUPABASE_URL` = `http://10.0.2.2:54321` (emülatör) veya `http://<bilgisayarın yerel IP'si>:54321` (gerçek telefon), `SUPABASE_PUBLISHABLE_KEY` = `supabase status` çıktısındaki publishable key.
    7. `supabase/README.md` yaz (Türkçe): kurulum (Docker + CLI), `supabase start`, `supabase stop`, `supabase status`, `supabase db reset` (bütün migration'lar + seed), `supabase test db`, `supabase migration new <ad>`, Studio ve e-posta yakalayıcı adresleri, emülatör/telefon URL farkı, "buluta yalnızca Büşra Tıraş `main`'den push eder" bölümü (BT1.6'da doldurulacak başlık).
    8. `flutter run --dart-define-from-file=.env.local.json` → uygulama açılıyor (yapılandırma hatası yok).
  - **Kabul ölçütleri:**
    - [x] Temiz bir klonda `supabase start` hatasız
    - [x] Studio'da Authentication → Users boş; Auth ayarlarında e-posta doğrulaması kapalı
    - [x] `supabase/README.md` bütün komutları içeriyor
    - [x] `.env.local.json` commit'lenmedi (`git status` göstermiyor)
  - **Testler:** `supabase db reset` hatasız; `flutter test`.
  - **Referans:** [karar kaydı Q4](../../open-questions.md#q4-e-posta-doğrulama-ve-şifre-sıfırlama), [kod-kaliplari §12](../../kod-kaliplari.md#12-yerel-çalıştırma)

- [x] **BT1.2 — Ortak fonksiyonlar ve `profiles` tablosu**
  - **Dal:** `feature/bt1-profiles-tablosu` · **Bağımlı:** BT1.1, G0.4 · **Süre:** 4 saat
  - **Amaç:** İlk tabloyu, kayıt anında profil oluşturan trigger'ı ve eski şemanın temizliğini migration olarak yazmak.
  - **Adımlar:**
    1. **Yalnızca G0.4 silme listesi boş değilse:** `supabase migration new drop_legacy_tables` → listedeki her tablo için `drop table if exists public.<tablo> cascade;`, her eski trigger için `drop trigger if exists <ad> on auth.users;`, her eski fonksiyon için `drop function if exists public.<ad>(…);`. Dosyanın başına `-- G0.4 silme listesi (docs/mevcut-sema/katalog.md), Gamze onaylı` yorumu. Yerelde bu komutlar etkisizdir; bulutta eski şemayı temizler.
    2. `supabase migration new create_common_functions`:
       ```sql
       create or replace function public.set_updated_at()
       returns trigger language plpgsql set search_path = '' as $$
       begin
         new.updated_at = now();
         return new;
       end;
       $$;
       revoke execute on function public.set_updated_at() from public, anon, authenticated;
       ```
    3. `supabase migration new create_profiles`:
       ```sql
       create table public.profiles (
         id uuid primary key references auth.users (id) on delete cascade,
         display_name text,
         health_data_consent_at timestamptz,
         consent_version text,
         created_at timestamptz not null default now(),
         updated_at timestamptz not null default now(),
         constraint profiles_display_name_length check (display_name is null or char_length(btrim(display_name)) between 1 and 50),
         constraint profiles_consent_version_length check (consent_version is null or char_length(consent_version) <= 20),
         constraint profiles_consent_pair check ((health_data_consent_at is null) = (consent_version is null))
       );
       create trigger profiles_set_updated_at before update on public.profiles
         for each row execute function public.set_updated_at();

       create or replace function public.handle_new_user()
       returns trigger language plpgsql security definer set search_path = '' as $$
       begin
         insert into public.profiles (id, display_name)
         values (new.id, nullif(left(btrim(coalesce(new.raw_user_meta_data ->> 'display_name', '')), 50), ''));
         return new;
       end;
       $$;
       revoke execute on function public.handle_new_user() from public, anon, authenticated;
       create trigger on_auth_user_created after insert on auth.users
         for each row execute function public.handle_new_user();

       -- Bulutta önceden var olan kullanıcılar için profil satırı (yerelde etkisiz).
       insert into public.profiles (id) select id from auth.users on conflict (id) do nothing;

       -- Kilitli başla: GRANT ve politikalar Meyrem'in rls_profiles migration'ında.
       alter table public.profiles enable row level security;
       revoke all on public.profiles from anon, authenticated;
       ```
       `left(btrim(…), 50)` uzun adların kaydı engellemesini önler ([data-model §5.1](../../data-model.md#51-profiles)).
    4. `supabase db reset` → hatasız. Studio → SQL: `insert into auth.users …` yerine Studio → Authentication → "Add user" ile bir deneme kullanıcısı ekle → `select * from public.profiles` bir satır döner. Deneme kullanıcısını sil → profil de silinir (cascade).
    5. PR'da Meyrem'i etiketle: M1.2 bu PR birleşince başlayacak.
  - **Kabul ölçütleri:**
    - [x] `supabase db reset` hatasız
    - [x] Kullanıcı eklenince profil oluşuyor; silinince profil siliniyor
    - [x] `profiles` için `anon` ve `authenticated` yetkisi yok (Studio SQL: `select grantee, privilege_type from information_schema.role_table_grants where table_name = 'profiles';` → `anon`/`authenticated` satırı yok)
  - **Testler:** pgTAP testlerini Meyrem M1.2'de yazar; sen `supabase test db`'nin (M1.1 birleştiyse) geçtiğini kontrol et.
  - **Referans:** [data-model §5.1](../../data-model.md#51-profiles), [security-and-privacy §3.3](../../security-and-privacy.md#33-fonksiyonlar-ve-görünümler)

- [x] **BT1.3 — Auth repository ve controller**
  - **Dal:** `feature/bt1-auth` · **Bağımlı:** G1.1 · **Süre:** 1 gün
  - **Amaç:** Kayıt, giriş, çıkış ve kodla şifre sıfırlama işlemlerini test edilebilir bir katmanda toplamak.
  - **Adımlar:**
    1. `lib/features/auth/data/auth_error_mapper.dart`: `AppFailure mapAuthException(AuthException e)`:
       - `AuthRetryableFetchException` → `NetworkFailure()`
       - `e.code` → `AuthFailure(mesaj)`: `invalid_credentials` "E-posta veya şifre hatalı."; `user_already_exists`, `email_exists` "Bu e-posta ile zaten bir hesap var."; `weak_password` "Şifre en az 8 karakter olmalı."; `over_email_send_rate_limit`, `over_request_rate_limit` "Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene."; `otp_expired` "Kod hatalı ya da süresi dolmuş. Yeni kod iste."; `same_password` "Yeni şifre eskisinden farklı olmalı."; `email_address_invalid`, `validation_failed` "Geçerli bir e-posta adresi gir."; diğer → `AuthFailure()` (varsayılan mesaj).
       - Sunucudan gelen `e.message` kullanıcıya **gösterilmez**.
    2. `lib/features/auth/data/auth_repository.dart`:
       ```dart
       class AuthRepository {
         AuthRepository(this._auth);
         final GoTrueClient _auth;

         Future<void> signUp({required String email, required String password, required String displayName});
         // _auth.signUp(email: email.trim(), password: password, data: {'display_name': displayName.trim()})
         Future<void> signIn({required String email, required String password});   // signInWithPassword
         Future<void> signOut();
         Future<void> sendPasswordResetCode(String email);                          // resetPasswordForEmail
         Future<void> verifyPasswordResetCode({required String email, required String code}); // verifyOTP(type: OtpType.recovery)
         Future<void> updatePassword(String newPassword);                           // updateUser(UserAttributes(password:))
       }
       final authRepositoryProvider = Provider<AuthRepository>(
         (ref) => AuthRepository(ref.watch(supabaseClientProvider).auth),
       );
       ```
       Her metot `try { … } on AuthException catch (e) { throw mapAuthException(e); }` ve kalan hatalar için `guardSupabase` kullanır. E-posta ve şifre loglanmaz.
    3. `lib/features/auth/presentation/auth_controller.dart`: `class AuthController extends AsyncNotifier<void>`; `build()` → `null`. Metotlar `signIn`, `signUp`, `signOut`: başında `if (state.isLoading) return;` (çift tıklama tek istek), `state = const AsyncLoading(); state = await AsyncValue.guard(() => repo.x(...));`. `final authControllerProvider = AsyncNotifierProvider<AuthController, void>(AuthController.new);`
    4. `lib/features/auth/presentation/password_reset_controller.dart`: `enum PasswordResetStep { enterEmail, enterCode, done }`; `class PasswordResetState { final PasswordResetStep step; final String email; final bool isSubmitting; final String? errorMessage; final String? infoMessage; }`; `class PasswordResetController extends Notifier<PasswordResetState>` metotları: `sendCode(String email)` → başarıda `enterCode` + bilgi "E-posta adresin kayıtlıysa 6 haneli bir kod gönderdik."; `confirm({required String code, required String newPassword})` → `verifyPasswordResetCode` sonra `updatePassword`, başarıda `done`; `resendCode()`; `reset()`. Hatalarda `errorMessage = userMessageOf(e)`.
    5. `test/fakes/fake_auth_repository.dart`: `class FakeAuthRepository implements AuthRepository` — çağrı sayaçları (`signInCalls`), `Object? errorToThrow`, son girilen değerler.
  - **Kabul ölçütleri:**
    - [x] Repository dışında `supabase_flutter` import'u yok (`lib/features/auth/presentation/` içinde Supabase kullanılmıyor)
    - [x] Kullanıcıya giden hiçbir mesaj `e.message` veya `toString()` değil
  - **Testler:**
    - `test/unit/auth/auth_error_mapper_test.dart`: listedeki her kod + bilinmeyen kod + `AuthRetryableFetchException` (`AuthException('x', code: 'invalid_credentials')` biçiminde oluşturulur).
    - `test/unit/auth/auth_controller_test.dart` (W2 mantığı): `ProviderContainer(overrides: [authRepositoryProvider.overrideWithValue(fake)])`; başarı → `AsyncData`; hata → `AsyncError` ve `AuthFailure`; yükleniyorken ikinci `signIn` çağrısı fake'e ulaşmıyor.
    - `test/unit/auth/password_reset_controller_test.dart`: adımlar `enterEmail → enterCode → done`; hatalı kodda `enterCode`'da kalır ve mesaj gösterir; `updatePassword` yalnızca kod doğrulanınca çağrılır.
  - **Referans:** [karar kaydı Q4](../../open-questions.md#q4-e-posta-doğrulama-ve-şifre-sıfırlama), [kod-kaliplari §4–6](../../kod-kaliplari.md#4-repository)

- [x] **BT1.4 — Auth ekranlarını bağlama**
  - **Dal:** `feature/bt1-auth-ekranlari` · **Bağımlı:** BT1.3, GC1.2 · **Süre:** 1 gün
  - **Amaç:** Gülbahar'ın görünümlerini controller'lara bağlayıp çalışan giriş, kayıt ve şifre sıfırlama ekranları elde etmek.
  - **Adımlar:**
    1. `lib/features/auth/presentation/sign_in_screen.dart` (`ConsumerWidget`): `SignInView`'a `isSubmitting: ref.watch(authControllerProvider).isLoading`, `errorMessage` (hata varsa `userMessageOf`), `onSubmit` → `authController.signIn`, `onGoToSignUp` → `context.go('/kayit')`, `onForgotPassword` → `context.go('/sifre-sifirla')`. Başarıda `context.go('/ana-sayfa')` (G1.4 birleşince yönlendirme bunu zaten yapar; ikisi çakışmaz).
    2. `sign_up_screen.dart`: `SignUpView` → `authController.signUp`. E-posta doğrulaması kapalı olduğu için kayıt sonrası oturum açılır → `/ana-sayfa`.
    3. `reset_password_screen.dart`: `ResetPasswordView`'a `passwordResetControllerProvider` durumunu ver (`codeSent: state.step != PasswordResetStep.enterEmail`, `email: state.email`, `isSubmitting`, `errorMessage`, `infoMessage`); `done` olunca SnackBar "Şifren güncellendi." ve `context.go('/ana-sayfa')`.
    4. `lib/features/auth/presentation/sign_out_button.dart`: `SignOutButton` (`ConsumerWidget`): onay diyaloğu ("Çıkış yapmak istiyor musun?") → `authController.signOut()`. Şimdilik `/profil` yer tutucusunun altına koy (BT1.5'te `ProfileScreen`'e taşınır).
    5. `lib/app/router.dart`: `/giris`, `/kayit`, `/sifre-sifirla` yer tutucularını bu ekranlarla değiştir (Gamze gözden geçirir).
    6. Yerelde dene: kayıt → giriş → çıkış; şifre sıfırlama: kodu e-posta yakalayıcıdan (`http://127.0.0.1:54324`) al.
  - **Kabul ölçütleri:**
    - [x] Yerel Supabase'e karşı kayıt, giriş, çıkış çalışıyor (BT2.K'de gerçek Android cihazda denendi)
    - [x] Şifre sıfırlama kodla çalışıyor, yeni şifreyle giriş yapılabiliyor (BT2.K'de gerçek Android cihazda denendi)
    - [x] Yanlış şifrede "E-posta veya şifre hatalı." görünüyor
  - **Testler:** `test/widget/auth/sign_in_screen_test.dart` (W2): fake repository ile başarı ve hata; gönderim sırasında buton devre dışı. `sign_up_screen_test.dart`, `reset_password_screen_test.dart`: iki adım ve hata mesajı.
  - **Referans:** [kod-kaliplari §2](../../kod-kaliplari.md#2-view--screen-ayrımı-paralel-çalışmanın-temeli)

- [x] **BT1.5 — Profil verisi ve ekranı**
  - **Dal:** `feature/bt1-profil` · **Bağımlı:** BT1.2, M1.2, GC1.2, BT1.4 · **Süre:** 1 gün
  - **Amaç:** Profilin okunması, adın düzenlenmesi ve rıza kaydının yazılabilmesi.
  - **Adımlar:**
    1. `lib/features/profile/domain/profile.dart`: `class Profile { final String id; final String? displayName; final DateTime? healthDataConsentAt; final String? consentVersion; bool hasConsentFor(String version) => healthDataConsentAt != null && consentVersion == version; }` + `fromJson` (`health_data_consent_at` → `DateTime.parse(s).toLocal()`).
    2. `lib/features/profile/data/profile_repository.dart`: `ProfileRepository(SupabaseClient)`; kolonlar `'id, display_name, health_data_consent_at, consent_version'`.
       - `Future<Profile?> fetchMine()` → `.from('profiles').select(cols).eq('id', uid).maybeSingle()` (`uid` = `_client.auth.currentUser?.id`; null ise `UnauthorizedFailure`).
       - `Future<void> updateDisplayName(String name)` → `update({'display_name': name.trim()}).eq('id', uid)`.
       - `Future<void> recordConsent({required String version, required DateTime at})` → `update({'health_data_consent_at': at.toUtc().toIso8601String(), 'consent_version': version})`.
       - `Future<void> withdrawConsent()` → iki alan `null`.
       - Hepsi `guardSupabase` içinde. `profileRepositoryProvider`.
    3. `lib/features/profile/presentation/profile_controller.dart`: `ProfileController extends AsyncNotifier<Profile?>`; `build()` → `ref.watch(currentUserIdProvider)` null ise `null`, değilse `fetchMine()`. Metotlar `updateDisplayName`, `recordConsent(String version)` (zaman: `ref.read(clockProvider).now()`), `withdrawConsent()`; her biri sonra `fetchMine()` ile durumu yeniler. `profileControllerProvider`.
    4. `lib/features/profile/presentation/profile_screen.dart`: `ProfileView` (GC1.2) + `AsyncValueView`. E-posta için `AuthRepository`'ye `String? get currentEmail => _auth.currentUser?.email;` getter'ı ekle ve ekranda `ref.watch(authRepositoryProvider).currentEmail` kullan (ekran Supabase'i doğrudan çağırmaz). Çıkış için `SignOutButton`.
    5. Router: `/profil` → `ProfileScreen`.
    6. `test/fakes/fake_profile_repository.dart`.
  - **Kabul ölçütleri:**
    - [x] Profil sekmesi gerçek adı ve e-postayı gösteriyor; ad değişikliği kalıcı (BT2.K'de gerçek Android cihazda denendi)
    - [x] 51 karakterlik ad arayüzde engelleniyor (görünüm doğrulaması) ve DB'de reddediliyor
  - **Testler:** `test/unit/profile/profile_test.dart` (U5: `fromJson`, `hasConsentFor`); `test/widget/profile/profile_screen_test.dart`: yükleniyor/hata/veri, ad kaydetme fake'e ulaşıyor.
  - **Referans:** [data-model §5.1](../../data-model.md#51-profiles), [security-and-privacy §3.1](../../security-and-privacy.md#31-işlem-matrisi)

- [x] **BT1.6 — Buluta ilk uygulama**
  - **Dal:** `docs/bt1-bulut-proseduru` (yalnızca `supabase/README.md` için) · **Bağımlı:** BT1.2, M1.2 · **Süre:** 2 saat
  - **Amaç:** Bulut demo projesinin şemasını migration'larla kurmak ve prosedürü yazmak.
  - **Adımlar:**
    1. `git switch main && git pull` (**yalnızca `main`'den** push edilir; çalışma ağacı temiz olmalı).
    2. `supabase login` (kişisel erişim belirteci; tarayıcı açılır).
    3. `supabase link --project-ref <ref>` (`ref`, bulut URL'sindeki alt alan adı; veritabanı şifresini Gamze'den özel kanaldan iste).
    4. `supabase db push --dry-run` → uygulanacak migration listesini kontrol et (silme migration'ı varsa G0.4 listesiyle aynı mı?). Ardından `supabase db push`.
    5. Dashboard → Table Editor: `profiles` var, eski tablolar yok. Authentication ayarları: Confirm email kapalı, recovery şablonunda `{{ .Token }}` (G0.3).
    6. `.env.demo.json` (commit'lenmez) ile uygulamada kayıt ol → Dashboard'da profil satırı oluştu mu bak. Hesabın e-postası `<ad>.demo@example.com` biçiminde olsun.
    7. Yeni dalda `supabase/README.md` → "Buluta uygulama" bölümü: adım 1–5, "yalnızca Büşra Tıraş (yedek Gamze), yalnızca main'den, önce --dry-run" kuralı. Commit `BT1.6: Bulut uygulama prosedürü`.
  - **Kabul ölçütleri:**
    - [x] `supabase migration list --linked` yerel ve uzak sütunları aynı
    - [x] Prosedür README'de
  - **Testler:** Adım 6'daki elle kayıt denemesi.
  - **Referans:** [karar kaydı Q12](../../open-questions.md#q12-migration-ve-ortak-dosya-sahipliği)

- [x] **BT1.F1 — Router'ı ekran dosyalarına bağlama**
  - **Dal:** `feature/bt1-f1-router-ekranlari` · **Bağımlı:** BT1.K · **Süre:** 2 saat
  - **Amaç:** BT1.K'de bulundu: `/giris`, `/kayit`, `/sifre-sifirla` ve `/profil` rotaları BT1.4/BT1.5 ekranlarını değil, `router.dart` içindeki özel kopyaları (`_SignInRoute`, `_SignUpRoute`, `_ResetPasswordRoute`, `_ProfileRoute`) kullanıyor. Sonuç: profilde ad kaydı çalışmıyor (`onSaveDisplayName: (_) async {}`), rızayı geri alma bağlı değil, şifre sıfırlamada `codeSent` `step == enterCode` (plan: `!= enterEmail`); ekran testleri gerçek akışı sınamıyor.
  - **Adımlar:**
    1. `ProfileScreen`'e `onEditPregnancy: () => context.go('/profil/gebelik')` ekle (kopyada var, ekranda yok).
    2. `router.dart`: dört rotayı `SignInScreen`, `SignUpScreen`, `ResetPasswordScreen`, `ProfileScreen` ile değiştir; özel kopyaları ve kullanılmayan import'ları sil (Gamze gözden geçirir).
    3. Yönlendirme ve akış testleri (`router_redirect_test`, `pregnancy_flow_test`, `app_smoke_test`) geçmeye devam etmeli.
  - **Kabul ölçütleri:** [x] profilde ad kaydı fake repository'ye ulaşıyor (router üzerinden) · [x] "Gebelik bilgilerini düzenle" `/profil/gebelik`'e gidiyor · [x] `router.dart` içinde `_SignInRoute`/`_SignUpRoute`/`_ResetPasswordRoute`/`_ProfileRoute` yok
  - **Testler:** `test/widget/app/profile_route_test.dart`: router üzerinden `/profil` ad kaydı ve gebelik düzenleme bağlantısı.

- [x] **BT1.K — Hafta 1 kontrolü**
  - **Dal:** `chore/bt1k-kontrol` · **Bağımlı:** BT1.1, BT1.2, BT1.3, BT1.4, BT1.5, BT1.6 · **Süre:** 2 saat
  - **Adımlar:**
    1. `git switch main && git pull && git switch -c chore/bt1k-kontrol`.
    2. BT1.1–BT1.6 kabul ölçütlerini `main` üzerinde tek tek dene; temiz klonda `supabase db reset && supabase test db`.
    3. `flutter analyze && flutter test`.
    4. Bu haftanın yeni migration'ları buluta uygulandı mı? (`supabase migration list --linked`). Uygulanmadıysa BT1.6 adımlarıyla uygula.
    5. Eksikler için bu maddenin üstüne `BT1.F1 — …` görevleri ekle; günlüğe haftalık özet.
  - **Kabul ölçütleri:** [x] Hafta 1 maddeleri `[x]` veya F görevi · [x] bulut ve yerel migration listesi aynı

## Hafta 2 (26 Ekim – 1 Kasım): Gebelik

- [x] **BT2.1 — `pregnancies` tablosu**
  - **Dal:** `feature/bt2-pregnancies-tablosu` · **Bağımlı:** BT1.2 · **Süre:** 2 saat
  - **Adımlar:**
    1. `supabase migration new create_pregnancies` → [kod-kaliplari §9](../../kod-kaliplari.md#9-migration-büşra-tıraş-ve-rls-meyrem) içindeki tablo migration'ı **aynen** (kısıt adları dahil).
    2. `supabase db reset`. PR'da Meyrem'i etiketle (M2.1).
  - **Kabul ölçütleri:** [x] [data-model §5.2](../../data-model.md#52-pregnancies) ile birebir · [x] tablo kilitli (GRANT yok)
  - **Testler:** `supabase db reset`; `supabase test db` (mevcut testler bozulmadı).
  - **Referans:** [data-model §5.2](../../data-model.md#52-pregnancies)

- [x] **BT2.2 — Gebelik modeli, repository ve controller**
  - **Dal:** `feature/bt2-gebelik-verisi` · **Bağımlı:** M2.1 · **Süre:** 1 gün
  - **Adımlar:**
    1. `lib/features/pregnancy/domain/pregnancy.dart`: [kod-kaliplari §3](../../kod-kaliplari.md#3-model) örneği **aynen** (`PregnancyStatus`, `fromJson`, `toWriteJson`).
    2. `lib/features/pregnancy/data/pregnancy_repository.dart`: [kod-kaliplari §4](../../kod-kaliplari.md#4-repository) örneği + şu metotlar:
       - `Future<void> create({DateTime? lmpDate, DateTime? doctorDueDate})`: `ConflictFailure` yakalanırsa `throw const ConflictFailure('Zaten aktif bir gebelik kaydın var.')`.
       - `Future<void> updateDates({required String id, DateTime? lmpDate, DateTime? doctorDueDate})`.
       - `Future<void> end({required String id, required PregnancyStatus status, required DateTime endedOn})`: `status` yalnızca `completed`/`ended` (aksi `ArgumentError`), `ended_on` = `CalendarDate.format(endedOn)`.
    3. `lib/features/pregnancy/presentation/active_pregnancy_controller.dart`: [kod-kaliplari §5](../../kod-kaliplari.md#5-controller-riverpod-3-kod-üretimi-yok) örneği + `updateDates` ve `end` metotları (sonunda `fetchActive()`).
    4. `test/fakes/fake_pregnancy_repository.dart`: [kod-kaliplari §8](../../kod-kaliplari.md#8-testler) örneği, bütün metotlarla.
  - **Kabul ölçütleri:** [x] `user_id` gönderilmiyor · [x] tarih alanları `CalendarDate` ile
  - **Testler:** `test/unit/pregnancy/pregnancy_test.dart` (U5: gidiş-dönüş, `null` tarihler, bilinmeyen `status` → hata); `test/unit/pregnancy/active_pregnancy_controller_test.dart`: oluşturma sonrası veri; çakışmada mesaj "Zaten aktif bir gebelik kaydın var."; `currentUserIdProvider` değişince yeniden yükleme.
  - **Referans:** [ADR-003](../../adr/ADR-003-data-access-and-data-models.md)

- [x] **BT2.3 — Başlangıç formu ve gebelik düzenleme**
  - **Dal:** `feature/bt2-baslangic-formu` · **Bağımlı:** BY1.1, BT2.2, BT1.5, G2.2 · **Süre:** 1 gün
  - **Adımlar:**
    1. `lib/features/pregnancy/presentation/onboarding_screen.dart`: `OnboardingView` (BY1.1) ile; `today` = `clock.today()`; `initialDisplayName` profilden. `onSubmit(input)`: ad değiştiyse `profileController.updateDisplayName`, sonra `activePregnancyController.create(...)`. Yönlendirme (G2.2) kullanıcıyı ana sayfaya götürür.
    2. `pregnancy_edit_screen.dart` (`/profil/gebelik`): aynı görünüm, `showNameField: false`, `submitLabel: 'Kaydet'`, mevcut tarihlerle → `updateDates`. Altında "Gebelik takibini sonlandır" butonu → diyalog: iki seçenek "Doğum gerçekleşti" (`completed`) ve "Takibi sonlandır" (`ended`), ek açıklama istemez, metin nazik ve yargısız; onay → `end(status:, endedOn: today)`.
    3. Router: `/baslangic` → `OnboardingScreen`; `/profil/gebelik` → `PregnancyEditScreen`. `ProfileView`'daki "Gebelik bilgilerini düzenle" → `context.go('/profil/gebelik')`.
  - **Kabul ölçütleri:** [x] yeni kullanıcı formu doldurunca ana sayfada hafta görünüyor · [x] düzenleme kalıcı (fake repository'de; BT2.K'de yerel veritabanına gerçek istekle doğrulandı) · [x] sonlandırınca başlangıç formuna dönülüyor
  - **Testler:** `test/widget/pregnancy/onboarding_screen_test.dart` (W3): kaydetme fake'e doğru tarihleri iletiyor; çakışma hatası mesajı görünüyor.
  - **Referans:** [data-model §5.2 durum anlamı](../../data-model.md#52-pregnancies)

- [x] **BT2.K — Hafta 2 kontrolü**
  - **Dal:** `chore/bt2k-kontrol` · **Bağımlı:** BT2.1, BT2.2, BT2.3 · **Süre:** 2 saat
  - **Adımlar:** BT1.K adımları, hafta 2 için; `pregnancies` migration'larını buluta uygula (BT1.6 prosedürü).
  - **Kabul ölçütleri:** [x] Hafta 2 maddeleri `[x]` veya F görevi · [x] bulut güncel

## Hafta 3 (2–8 Kasım): Ölçümler

- [x] **BT3.1 — `health_measurements` tablosu**
  - **Dal:** `feature/bt3-olcum-tablosu` · **Bağımlı:** BT2.1, G3.1 · **Süre:** 3 saat
  - **Adımlar:**
    1. `supabase migration new create_health_measurements`:
       ```sql
       create table public.health_measurements (
         id uuid primary key default gen_random_uuid(),
         user_id uuid not null default auth.uid(),
         pregnancy_id uuid not null,
         type text not null check (type in ('weight', 'blood_pressure', 'pulse', 'blood_glucose')),
         measured_at timestamptz not null,
         weight_kg numeric(5,2) check (weight_kg between 20 and 300),
         systolic_mmhg smallint check (systolic_mmhg between 50 and 260),
         diastolic_mmhg smallint check (diastolic_mmhg between 30 and 160),
         pulse_bpm smallint check (pulse_bpm between 30 and 220),
         glucose_mg_dl smallint check (glucose_mg_dl between 20 and 600),
         glucose_context text check (glucose_context in ('fasting', 'after_meal', 'random')),
         note text check (char_length(note) <= 500),
         created_at timestamptz not null default now(),
         updated_at timestamptz not null default now(),
         constraint health_measurements_pregnancy_fk foreign key (pregnancy_id, user_id)
           references public.pregnancies (id, user_id) on delete cascade,
         constraint health_measurements_shape check (
           (type = 'weight' and weight_kg is not null and systolic_mmhg is null and diastolic_mmhg is null
             and pulse_bpm is null and glucose_mg_dl is null and glucose_context is null)
           or (type = 'blood_pressure' and systolic_mmhg is not null and diastolic_mmhg is not null
             and systolic_mmhg > diastolic_mmhg and weight_kg is null and glucose_mg_dl is null and glucose_context is null)
           or (type = 'pulse' and pulse_bpm is not null and weight_kg is null and systolic_mmhg is null
             and diastolic_mmhg is null and glucose_mg_dl is null and glucose_context is null)
           or (type = 'blood_glucose' and glucose_mg_dl is not null and glucose_context is not null
             and weight_kg is null and systolic_mmhg is null and diastolic_mmhg is null and pulse_bpm is null)
         )
       );
       create index health_measurements_user_type_time_idx on public.health_measurements (user_id, type, measured_at desc);
       create index health_measurements_pregnancy_idx on public.health_measurements (pregnancy_id, user_id);
       create trigger health_measurements_set_updated_at before update on public.health_measurements
         for each row execute function public.set_updated_at();
       alter table public.health_measurements enable row level security;
       revoke all on public.health_measurements from anon, authenticated;
       ```
    2. `test/unit/measurements/measurement_limits_sync_test.dart`: `supabase/migrations/` içinde adı `_create_health_measurements.sql` ile biten dosyayı `File` ile oku; `MeasurementLimits` değerlerinden üretilen `'weight_kg between 20 and 300'` gibi beş metnin dosyada geçtiğini ve `char_length(note) <= 500` olduğunu doğrula. (Sayılar `MeasurementLimits`'ten okunur; `20.0` → `20` biçimlendirmesine dikkat.)
    3. PR'da Meyrem'i etiketle (M3.1).
  - **Kabul ölçütleri:** [x] [data-model §5.3](../../data-model.md#53-health_measurements-tek-tablo-türe-özgü-kolonlar) ile birebir · [x] eşleşme testi geçiyor
  - **Testler:** yukarıdaki; `supabase db reset`.
  - **Referans:** [data-model §5.3](../../data-model.md#53-health_measurements-tek-tablo-türe-özgü-kolonlar), [security-and-privacy §5](../../security-and-privacy.md#5-dolaylı-erişim-ve-bileşik-yabancı-anahtarlar)

- [-] **BT3.M — Ölçüm modeli** → BT3.2 (#76) içinde birleşti; ATDD: [atdd/BT3.M.md](atdd/BT3.M.md)

- [x] **BT3.2 — Ölçüm modeli ve repository**
  - **Dal:** `feature/bt3-olcum-verisi` · **Bağımlı:** BY3.1 · **Süre:** 1 gün
  - **Adımlar:**
    1. `lib/features/measurements/domain/measurement.dart` (model bu görevde birleşti; BT3.M kapatıldı).
    2. `lib/features/measurements/data/measurement_repository.dart`: kolonlar açıkça (`id, pregnancy_id, type, measured_at, weight_kg, systolic_mmhg, diastolic_mmhg, pulse_bpm, glucose_mg_dl, glucose_context, note`).
       - `Future<List<Measurement>> list({MeasurementType? type, DateTime? from, DateTime? to, int limit = 100})` → `.order('measured_at', ascending: false).limit(limit)`; filtreler `eq('type', …)`, `gte/lte('measured_at', x.toUtc().toIso8601String())`.
       - `Future<void> create({required String pregnancyId, required MeasurementInput input})`, `update({required String id, required MeasurementInput input})`, `delete(String id)`.
       - `Map<String, dynamic> _toWriteJson(MeasurementInput input)`: türe göre yalnızca ilgili kolonlar dolu, diğerleri açıkça `null` (güncellemede tür değişirse eski değer kalmasın); `measured_at` UTC ISO.
    3. `measurementRepositoryProvider`; `test/fakes/fake_measurement_repository.dart`.
  - **Kabul ölçütleri:** [x] `select('*')` yok · [x] liste sınırlı (100)
  - **Testler:** `_toWriteJson` için test (tür değişince diğer kolonlar `null`).
  - **Referans:** [kod-kaliplari §3–4](../../kod-kaliplari.md#3-model)

- [x] **BT3.3 — Ölçüm ekranlarını bağlama**
  - **Dal:** `feature/bt3-olcum-ekranlari` · **Bağımlı:** BT3.2, M3.1, GC3.1, G3.2 · **Süre:** 1 gün
  - **Adımlar:**
    1. `lib/features/measurements/presentation/measurement_filter.dart`: `class MeasurementFilter { final MeasurementType? type; final MeasurementRange range; }` + **`==` ve `hashCode`** (family anahtarı).
    2. `measurements_controller.dart`: `final measurementsProvider = FutureProvider.autoDispose.family<List<Measurement>, MeasurementFilter>((ref, filter) { ref.watch(currentUserIdProvider); … rangeBounds(filter.range, now: clock.now(), pregnancyStart: summary.pregnancyStart) … repo.list(type:, from:, to:) })`. Gebelik yoksa boş liste.
    3. `measurement_form_controller.dart`: `MeasurementFormController extends AsyncNotifier<void>`: `save({String? id, required MeasurementInput input})` (aktif gebeliğin `id`'si ile `create` ya da `update`), `delete(String id)`; başarıdan sonra `ref.invalidate(measurementsProvider)`.
    4. `measurement_list_screen.dart` (`/takip`): `MeasurementListView` (GC3.1); seçili tür ve aralık ekran durumunda (`setState` veya küçük bir `Notifier`); `onAdd` → `/takip/yeni`, `onEdit` → `/takip/:id`; `onDelete` → controller.
    5. `measurement_form_screen.dart` (`/takip/yeni`, `/takip/:id`): `MeasurementFormView` (BY3.1); düzenlemede mevcut kayıt listeden bulunur (yoksa `repo` ile tek kayıt getir: `fetch(String id)` metodu ekle); `now` = `clock.now()`; kaydedince `context.pop()`.
    6. Router'a rotalar.
  - **Kabul ölçütleri:** [x] dört tür eklenip düzenlenip silinebiliyor · [x] tür ve aralık filtresi çalışıyor · [x] DB reddettiğinde (ör. aralık dışı) kullanıcı dostu mesaj · [x] yerel Supabase'de gerçek istekle denendi (2026-11-01, 9/9; günlük): list, sıra, limit, filtre, başkasının kaydında update 0 satır, B'nin gebeliği → `23503` (BT3.2 M3.1'den önce birleştiği için buraya taşındı; `/supabase-check`)
  - **Testler:** `test/widget/measurements/measurement_list_screen_test.dart` (W5): boş durum, veri, hata; `measurement_form_screen_test.dart`: kaydet → fake'e doğru girdi, listeye dönüş.
  - **Referans:** [testing-strategy W5](../../testing-strategy.md#5-widget-testleri-testwidget)

- [x] **BT3.4 (S) — `symptom_logs` tablosu**
  - **Paket S kararı (2026-11-01):** **yapılacak.** Karar: Meyrem (proje yöneticisi); Q8 koşulu (BY3.1, BT3.2, M3.1 birleşti) sağlandı. Tasarım: [data-model §5.8](../../data-model.md), ATDD: [atdd/BT3.4.md](atdd/BT3.4.md).
  - **Dal:** `feature/bt3-belirti-tablosu` · **Bağımlı:** BT3.1 · **Süre:** 2 saat
  - **Adımlar:** `supabase migration new create_symptom_logs`: `id`, `user_id uuid not null default auth.uid()`, `pregnancy_id uuid not null` + bileşik FK `(pregnancy_id, user_id) → pregnancies(id, user_id) on delete cascade`, `logged_at timestamptz not null`, `symptom text not null check (symptom in ('nausea','vomiting','headache','back_pain','abdominal_pain','fatigue','swelling','heartburn','contractions','other'))`, `severity smallint not null check (severity between 1 and 5)`, `note text check (char_length(note) <= 500)`, `created_at`, `updated_at` + trigger, indeks `(user_id, logged_at desc)`, RLS açık + kilitli. Anahtar listesi BY3.2'nin `SymptomType` enum'uyla **aynı**.
  - **Kabul ölçütleri:** [x] `supabase db reset` · [x] tablo kilitli
  - **Testler:** `supabase db reset`; Meyrem M3.3'te RLS testlerini yazar.
  - **Referans:** [data-model §7](../../data-model.md#7-mvp-dışı-tablolar-ileride-gerekirse)

- [x] **BT3.5 (S) — Belirti verisi ve ekranı**
  - **Dal:** `feature/bt3-belirti-verisi` · **Bağımlı:** M3.3, BY3.2 · **Süre:** 1 gün
  - **Adımlar:** `lib/features/symptoms/domain/symptom_log.dart` (model + `fromJson`); `data/symptom_repository.dart` (`list(limit 100)`, `create`, `delete`); `presentation/symptoms_screen.dart` (`/takip/belirti`, liste + sil) ve `symptom_form_screen.dart` (`/takip/belirti/yeni`, BY3.2 görünümü); `MeasurementListScreen` üstüne "Belirti günlüğü" girişi.
  - **Kabul ölçütleri:** [x] belirti eklenip siliniyor (yerel Supabase gerçek istek, 2026-11-01) · [x] uyarı metni görünüyor (liste boş/dolu ve form)
  - **Testler:** model gidiş-dönüş; ekran yükleniyor/boş/veri.
  - **Referans:** [karar kaydı Q8](../../open-questions.md#q8-belirti-günlüğü)

- [x] **BT3.K — Hafta 3 kontrolü**
  - **Dal:** `chore/bt3k-kontrol` · **Bağımlı:** BT3.1, BT3.2, BT3.3 · **Süre:** 2 saat
  - **Adımlar:** BT1.K adımları, hafta 3 için; paket S yapıldıysa BT3.4/BT3.5 de; migration'ları buluta uygula.
  - **Kabul ölçütleri:** [x] Hafta 3 maddeleri `[x]`/`[-]` veya F görevi (BT3.1–BT3.5 `[x]`, BT3.M `[-]`; paket S Meyrem kararıyla yapıldı; F görevi gerekmedi) · [x] bulut güncel (2026-11-01, 16/16)

## Hafta 4 (9–15 Kasım): Randevular ve hazırlık listesi

- [x] **BT4.1 — Randevu, soru ve hazırlık listesi tabloları**
  - **Dal:** `feature/bt4-randevu-tablolari` · **Bağımlı:** BT2.1 · **Süre:** 4 saat
  - **Adımlar:** Üç ayrı migration ([data-model §5.4–5.6](../../data-model.md#54-appointments)), her biri ortak alanlar + `set_updated_at` trigger + RLS açık ve kilitli:
    1. `create_appointments`: alanlar §5.4; `title` `char_length(btrim(title)) between 1 and 120`; `doctor_name <= 120`, `location <= 200`, `notes <= 2000`; `status default 'planned' check in ('planned','completed','cancelled')`; `reminder_offset_minutes smallint check (between 0 and 10080)`; bileşik FK → `pregnancies`; `constraint appointments_id_user_unique unique (id, user_id)`; indeks `(user_id, scheduled_at)`.
    2. `create_appointment_questions`: §5.5; bileşik FK `(appointment_id, user_id) → appointments(id, user_id) on delete cascade`; `question` 1–500, `answer_note <= 2000`, `is_asked boolean not null default false`, `position smallint not null default 0`; indeks `(appointment_id, position)`.
    3. `create_checklist_progress`: §5.6; `list_key check in ('hospital_bag')`, `item_key check (item_key ~ '^[a-z0-9_]{1,64}$')`, `completed_at timestamptz not null default now()`, `unique (pregnancy_id, list_key, item_key)`, bileşik FK → `pregnancies`. (`updated_at` gerekmez; satır güncellenmez. Ortak alanlardan yalnızca `id` ve `created_at`.)
    PR'da Meyrem'i etiketle (M4.1).
  - **Kabul ölçütleri:** [x] üç tablo data-model ile birebir · [x] kilitli
  - **Testler:** `supabase db reset`, `supabase test db`.

- [x] **BT4.2 — Randevu ve soru verisi**
  - **Dal:** `feature/bt4-randevu-verisi` · **Bağımlı:** BT4.M, M4.1 · **Süre:** 1,5 gün
  - **Adımlar:**
    1. Modeller BT4.M'da yazıldı; burada kullanılır.
    3. `data/appointment_repository.dart`: `listUpcoming({required DateTime now})` (`scheduled_at >= now`, artan), `listPast({required DateTime now, int limit = 50})` (azalan), `fetch(String id)`, `create({required String pregnancyId, required AppointmentInput input})` (yeni `id`'yi döndür: `.insert(...).select('id').single()`), `update`, `setStatus`, `delete`.
    4. `data/appointment_question_repository.dart`: `list(String appointmentId)` (`position` artan), `add({appointmentId, question})` (`position` = mevcut en büyük + 1), `updateText({id, question})`, `updateAnswerNote({id, answerNote})`, `setAsked({id, isAsked})`, `reorder(List<String> orderedIds)` (her satır için `position` = indeks; tek tek `update`), `delete(id)`.
    5. Sağlayıcılar: `upcomingAppointmentsProvider`, `pastAppointmentsProvider`, `appointmentProvider.family(id)`, `appointmentQuestionsProvider.family(appointmentId)`, `nextAppointmentProvider` (ilk yaklaşan `planned`; G4.2 kullanır). Hepsi `currentUserIdProvider`'ı izler.
    6. Fake'ler: `test/fakes/fake_appointment_repository.dart`, `fake_appointment_question_repository.dart`.
  - **Kabul ölçütleri:** [x] `scheduled_at` UTC yazılıp yerel okunuyor · [x] 14:00 yerel kaydedilen randevu 14:00 görünüyor (yerel Supabase gerçek istek, 2026-11-01)
  - **Testler:** repository ve sağlayıcılar için fake'lerle birim testleri; model testleri BT4.M'da.

- [-] **BT4.3 — Hazırlık listesi verisi** → devredildi: [Büşra Yaşar](../busra-yasar/plan.md) (GC4.3 ile aynı kişide, BT4.4 bunu beklemez)
- [x] **BT4.4 — Randevu ve liste ekranlarını bağlama**
  - **Dal:** `feature/bt4-randevu-ekranlari` · **Bağımlı:** BT4.2, BY4.1, GC4.1 · **Süre:** 1 gün
  - **Adımlar:** `appointments_screen.dart` (`/randevular`: yaklaşan + geçmiş), `appointment_form_screen.dart` (`/randevular/yeni`, `/randevular/:id/duzenle`), `appointment_detail_screen.dart` (`/randevular/:id`: GC4.1 detay görünümü + BY4.1 sorular görünümü, durum değiştirme, silme onayı). `checklist_screen.dart` GC4.3'e taşındı. Router'a rotalar. Kaydetme/silme sonrası ilgili sağlayıcıları `invalidate` et.
  - **Kabul ölçütleri:** [x] randevu + iki soru eklenip işaretlenip sıralanabiliyor · [x] uygulama yeniden açılınca hepsi yerinde (yerel Supabase gerçek istek, 2026-11-01)
  - **Testler:** `test/widget/appointments/appointment_detail_screen_test.dart` (W6): soru ekleme, işaretleme, iptal edilmiş randevu görünümü.

- [x] **BT4.K — Hafta 4 kontrolü**
  - **Dal:** `chore/bt4k-kontrol` · **Bağımlı:** BT4.1, BT4.2, BT4.3, BT4.4 · **Süre:** 2 saat
  - **Adımlar:** BT1.K adımları, hafta 4 için; migration'ları buluta uygula.
  - **Kabul ölçütleri:** [x] Hafta 4 maddeleri `[x]` veya F görevi (BT4.1, BT4.2, BT4.4 `[x]`; BT4.3 `[-]` devredildi, Büşra Yaşar #83 ile bitirdi; F görevi gerekmedi) · [x] bulut güncel (2026-11-02, 16/16; hafta 4 yeni migration eklemedi)

## Hafta 5 (16–22 Kasım): Rapor (paket P)

- [x] **BT5.1 (P) — Rapor veri sağlayıcısı**
  - **Dal:** `feature/bt5-rapor-saglayicisi` · **Bağımlı:** G5.1 · **Süre:** 4 saat
  - **Adımlar:** `lib/features/report/presentation/report_provider.dart`: `reportDataProvider = FutureProvider.autoDispose.family<ReportData, ReportOptions>`: `currentUserIdProvider`'ı izler; profil, gebelik özeti, `measurementRepository.list(from:, to:, limit: 500)`, randevular (aralıktaki) ve sorularını alır; `buildReportData(...)` çağırır.
  - **Kabul ölçütleri:** [x] veri yalnızca oturumdaki kullanıcıdan (RLS; yerel Supabase gerçek istek, 2026-11-17) · [x] sorgu sayısı randevu başına 1'i geçmiyor (iptal randevu için 0)
  - **Testler:** fake repository'lerle: seçenekler doğru repository çağrılarına dönüşüyor.

- [x] **BT5.2 (P) — Rapor ekranlarını bağlama**
  - **Dal:** `feature/bt5-rapor-ekranlari` · **Bağımlı:** BT5.1, BY5.3, GC5.1 · **Süre:** 4 saat
  - **Adımlar:** `report_options_screen.dart` (`/ana-sayfa/rapor`: BY5.3 görünümü; varsayılan aralık son 30 gün, bütün türler) → "Önizle" → `report_preview_screen.dart` (`/ana-sayfa/rapor/onizleme`: GC5.1 görünümü + `AsyncValueView`; seçenekler `extra` ile aktarılır). Ana sayfaya "Doktor için rapor" girişi.
  - **Kabul ölçütleri:** [x] seçim → önizleme akışı çalışıyor (router testi: ana sayfa → seçim → önizleme; seçim değişince farklı seçenekler) · [x] boş veri durumunda "Bu aralıkta kayıt yok" ("Paylaş" devre dışı)
  - **Testler:** widget testi: seçim değişince önizleme farklı seçeneklerle açılıyor.

- [x] **BT5.K — Hafta 5 kontrolü**
  - **Dal:** `chore/bt5k-kontrol` · **Bağımlı:** G5.0 · **Süre:** 1 saat
  - **Adımlar:** BT1.K adımları, hafta 5 için. P ertelendiyse BT5.1/BT5.2'yi `[-]` yap ve hafta 5'i G5.0'da açılan düzeltme görevlerine ayır.
  - **Kabul ölçütleri:** [x] Hafta 5 maddeleri `[x]`/`[-]` (BT5.1 #129, BT5.2 #141; F görevi gerekmedi)

## Hafta 6 (23–29 Kasım): Regresyon

- [x] **BT6.1 — Veri katmanı regresyonu**
  - **Dal:** `test/bt6-regresyon` · **Bağımlı:** G5.0 · **Süre:** 1 gün
  - **Adımlar:**
    1. Temiz klonda `supabase db reset` baştan sona hatasız; `supabase test db` yeşil.
    2. `supabase db diff --linked` → bulut ile migration'lar arasında fark yok (fark varsa nedenini günlüğe yaz, düzeltme migration'ı aç).
    3. Her özellik için elle CRUD (ekle, listele, düzenle, sil) yerel ve bulutta.
    4. Ağ kesintisi: uçak modunda her ekranı aç → çökme yok, `NetworkFailure` mesajı ve "Tekrar dene" var; ağ gelince tekrar dene çalışıyor.
    5. Bulguları `docs/test-kayitlari/veri-hafta6.md` dosyasına yaz; hataları GitHub Issue olarak aç (etiket: öncelik + modül).
  - **Kabul ölçütleri:** [x] fark yok (`supabase db diff --linked` → "No schema changes found", migration listesi 16/16; 2026-11-18) · [x] ağ kesintisinde çökme yok (veri katmanı denemesi ve 12/12 ekran testi; emülatörde uçak modu yerel emülatör çöktüğü için atlandı) · [x] kayıt dosyası var (`docs/test-kayitlari/veri-hafta6.md`)
  - **Testler:** yukarıdaki elle testler.

- [x] **GC6.1 — Arayüz cilası** (Gülbahar'dan devralındı, 2026-11-01)
  - **Dal:** `feature/gc6-arayuz-cilasi` · **Bağımlı:** G5.0 · **Süre:** 2 gün
  - **Not:** Büşra Yaşar'ın GC6.2'si (cihaz testleri) bu göreve bağlı; hafta 6'nın başında bitir.
  - **BT6.1'den gelen (B2):** `PregnancyEditScreen` (`/profil/gebelik`) gebelik hiç yüklenemezse sürekli yükleniyor göstergesi gösteriyor; `AsyncValueView` ile hata ve "Tekrar dene" göster ([kayıt](../../test-kayitlari/veri-hafta6.md#bulgular)).
  - **Adımlar:** Her ekranı GC1.0 belgesiyle karşılaştır: metinler, boş ve hata durumları, onay diyalogları, geri tuşu davranışı (kaydedilmemiş form → "Değişiklikler kaydedilmesin mi?"), klavye alanları kapatmıyor, 360 dp genişlik, yazı ölçeği 1.3, dokunma alanları ≥ 48 dp, ikon butonlarında `tooltip`. Bulduğun her sorunu düzelt (başkasının dosyasıysa sahibini PR'a ekle; `lib/app/theme.dart` ve `lib/core/widgets/` artık Büşra Yaşar'ın).
  - **Kabul ölçütleri:** [x] GC1.0'daki her ekran kontrol edildi (belgede ✓; [ekran-akislari §6](../../ui/ekran-akislari.md#6-gc61-kontrolü-2026-11-18); rapor ekranları BT5.2'de)
  - **Testler:** mevcut widget testleri yeşil; gerekiyorsa yeni test.

- [x] **BT6.K — Hafta 6 kontrolü**
  - **Dal:** `chore/bt6k-kontrol` · **Bağımlı:** BT6.1, GC6.1 · **Süre:** 1 saat
  - **Adımlar:** Açık issue'larından kritik/yüksek kalmadı mı; düzeltmeler birleşti mi; GC6.1'in kontrol listesi GC1.0 belgesinde tamam mı; açık kritik/yüksek arayüz issue'su kalmadı mı (GC6.K'den).
  - **Kabul ölçütleri:** [x] kritik/yüksek issue yok (2026-11-18: tek açık issue #130, orta; karar Gamze'de)

## Hafta 7 (30 Kasım – 6 Aralık): Final

- [x] **BT7.1 — Kurulum rehberi**
  - **Dal:** `docs/bt7-kurulum` · **Bağımlı:** BT6.1 · **Süre:** 3 saat
  - **Adımlar:** `docs/kurulum.md`: sıfırdan bir bilgisayarda (Windows ve macOS) Flutter 3.47.7, Android Studio, Docker, Supabase CLI kurulumu; klonlama; kanca; `.env.local.json`; `supabase start`; `flutter run`; testler; sık hatalar (SDK sürüm hatası, emülatörde `127.0.0.1`, Docker kapalı). Bir ekip arkadaşına uygulat ve takıldığı yerleri düzelt.
  - **Kabul ölçütleri:** [-] bağımsız bir bilgisayarda yeniden kurulum, v1.0.0 teslim süresinde yapılamadı; rehber hazır, sonraki bakım sürümünde ayrıca doğrulanacak

- [x] **BT7.2 — Sentetik demo verisi**
  - **Dal:** `feature/bt7-demo-verisi` · **Bağımlı:** BT6.1 · **Süre:** 4 saat
  - **Adımlar:**
    1. `supabase/seed.sql`: iki sentetik kullanıcı (`ayse.demo@example.com`, `elif.demo@example.com`, şifre `Demo1234!`): Supabase'in yerel seed kalıbıyla `auth.users` (`crypt(…, gen_salt('bf'))`, `email_confirmed_at = now()`, `raw_user_meta_data = '{"display_name":"Ayşe"}'`) **ve** `auth.identities` satırı; sabit UUID'ler; ardından rıza, gebelik (Ayşe 24. hafta: SAT, `current_date - 168` gibi göreli tarih), 10 kilo ölçümü, 3 tansiyon, 2 randevu + sorular, birkaç liste işareti. Gerçek kişi adı, telefon, adres yok.
    2. `supabase db reset` → Ayşe ile giriş yapılıyor ve veriler görünüyor.
    3. Bulut demo hesapları için `supabase/README.md` → "Demo hesapları" bölümü: hesaplar uygulamadan kayıt olunarak oluşturulur, veriler elle girilir (bulutta seed çalıştırılmaz); hesap listesi ve şifreler özel kanalda.
  - **Kabul ölçütleri:** [x] `db reset` sonrası demo hesaplarıyla giriş · [x] seed'de gerçek veri yok (Meyrem onaylayıp birleştirdi, #88)

- [x] **GC7.1 — Son düzenlemeler ve uygulama ikonu** (Gülbahar'dan devralındı, 2026-11-01)  (devralındı → Büşra Yaşar, 2026-11-25)
  - **Dal:** `feature/gc7-son-duzenlemeler` · **Bağımlı:** BT6.K, BY6.K · **Süre:** 1 gün
  - **Adımlar:** Kalan küçük arayüz düzeltmeleri. Zaman kalırsa uygulama ikonu: 1024×1024 PNG tasarla; `android/app/src/main/res/mipmap-*` ikonlarını Android Studio "Image Asset" aracıyla üret (ek paket yok). Splash rengi `AppColors.background`.
  - **Kabul ölçütleri:** [x] telefonda ikon ve ad doğru (Büşra Yaşar, Samsung SM-A245F, 2026-11-25)

- [x] **M7.1 — RLS son kontrolü** (Meyrem'den devralındı, 2026-11-19)
  - **Dal:** `chore/m7-rls-son-kontrol` · **Bağımlı:** M6.K · **Süre:** 3 saat
  - **Adımlar:** `supabase link` (kendi erişiminle) → `supabase db diff --linked --schema public` → fark yok. Bulut Dashboard'da her tablonun politikalarını ve `anon`/`authenticated` yetkilerini [data-model §2.2](../../data-model.md#22-salt-okunur-katalog-sorguları-sql-editor) sorgularıyla listele; yerel migration'larla karşılaştır. Sonuç `docs/guvenlik/test-sonuclari.md`'ye ("M7.1" başlığıyla; tarih, komut, sonuç). Politikalar yerelden farklıysa `docs/guvenlik/guvenlik-raporu.md` §6 (Bekleyenler) tablosuna da not düş; Meyrem raporu kapatır.
  - **Kabul ölçütleri:** [x] fark yok (2026-11-25) · [x] `anon` için hiçbir tabloda yetki yok (7 tablo × 7 yetki = 49 kontrol)

- [x] **BT7.F1 — Ağ yokken açılışta sonsuz yükleme (#178)** (Büşra Tıraş üstlendi, 2026-11-25)
  - **Dal:** `fix/bt7-acilis-ag-hatasi` · **Bağımlı:** GC6.2 · **Süre:** 3 saat
  - **Adımlar:** `redirect.dart` ve `router.dart` kapılarına `error`; `lib/app/splash_screen.dart` (hata veya 20 sn sonra mesaj ve "Tekrar dene"; otomatik denemeler sürer). ATDD: [atdd/BT7.F1.md](atdd/BT7.F1.md)
  - **Kabul ölçütleri:** [x] ağ yokken açılışta mesaj ve "Tekrar dene" (otomatik test) · [x] hata rıza ya da başlangıç ekranına düşürmüyor · [x] ağ gelince kendiliğinden açılıyor · [x] gerçek telefonda uçak moduyla denendi (Büşra Tıraş, 2026-11-25; mesaj 6 sn)

- [x] **BT7.F2 — Ağ yokken ekranlar uzun süre yükleniyor (#130)** (Büşra Tıraş üstlendi, 2026-11-28)
  - **Dal:** `fix/130-ag-yok-bekleme` · **Bağımlı:** BT7.F1 · **Süre:** 4 saat
  - **Adımlar:** `bootstrap.dart`: `postgrestOptions` (yeniden deneme kapalı, deneme başına 10 sn); repository'lerde `_client.from` → `_client.rest.from` (supabase 2.16.5'te `from` bu ayarı yok sayıyor); `AsyncValueView`: Riverpod arka planda yeniden denerken hata hemen, "Tekrar dene"de gösterge.
  - **Kabul ölçütleri:** [x] ağ yokken okuma hatası birkaç saniyede (yerel ölçüm 15 sn → 2 sn) · [x] ekranlarda mesaj ve "Tekrar dene" beklemeden (önce ~39 sn + istek süreleri) · [x] gerçek veritabanında CRUD bozulmadı (7/7) · [x] gerçek telefonda denendi (Samsung SM-A245F, 2026-11-28: uçak modunda başka ekrana geçince mesaj hemen çıktı)

- [x] **BT7.K — Final kontrolü**
  - **Dal:** `chore/bt7k-kontrol` · **Bağımlı:** BT7.1, BT7.2 · **Süre:** 1 saat
  - **Adımlar:** Bütün migration'lar bulutta (`supabase migration list --linked`); açık görev başlığı kalmadı; günlüğe proje özeti.
  - **Kabul ölçütleri:** [x] bulut ve yerel aynı (16/16, "No schema changes found"; 2026-11-25) · [x] plan kapandı (BT7.1'in bağımsız kurulum denemesi gerekçeli olarak sonraki bakım sürümüne ertelendi)

### Health Connect (hoca isteği, 2026-11-28)

Ders hocası, uygulamada elle girilen dört değerin (kilo, tansiyon, kan şekeri, nabız) Health Connect'ten alınmasını istedi; adım ve uyku kapsam dışı. Kapsam bu nedenle değişti (BT7.H0). Prototip (yalnızca kilo): `feat/health-connect-prototype` (`d59992c`). Meyrem, bu iş için migration, RLS, rıza ve gizlilik konularında Büşra Tıraş'a yetki verdi (2026-11-28). Hedef: 2026-11-29 pazar akşamı (sunum 2026-12-01 salı).

- [x] **BT7.H0 — Health Connect kapsam kararı (hoca isteği)** (2026-11-28)
  - **Dal:** `docs/bt7-health-connect-kapsam` · **Bağımlı:** — · **Süre:** 1,5 saat
  - **Neden:** Ders hocası, elle girilen dört değerin Health Connect'ten alınmasını istedi; "sağlık platformlarından otomatik veri alma" bu dört tür için kapsam dışından çıkar.
  - **Adımlar:** `docs/mvp-scope.md` (MVP satırı; adım/uyku kapsam dışı), `docs/adr/ADR-007-external-integrations.md` (Health Connect satırı, izinler, "Health Connect davranışı" eşleme tablosu, paket notu, "Sonuç"), `docs/open-questions.md` Q17, README "MVP özellikleri".
  - **Kabul ölçütleri:** [x] mvp-scope, ADR-007 ve Q17 aynı dört türü ve izinleri söylüyor · [x] kararın kaynağı "hoca isteği" olarak yazılı (mvp-scope, ADR-007, Q17) · [x] adım/uyku okumanın kapsam dışı kaldığı yazılı (mvp-scope "Kapsam dışı", ADR-007, Q17)

- [x] **BT7.H1 — Ölçümlerde kaynak ve tekrar kısıtı**
  - **Dal:** `feature/bt7-olcum-kaynagi` · **Bağımlı:** BT7.H0, #197 · **Süre:** 3 saat
  - **Adımlar:** Yeni migration `20261128120000_alter_health_measurements_source.sql` (uygulanmış migration değişmez): `source text not null default 'manual' check (source in ('manual','health_connect'))`, `external_id text check (char_length(external_id) between 1 and 200)`, `check ((source = 'manual') = (external_id is null))`, `unique (user_id, source, external_id)`. Kısıtlar ölçüm türünden bağımsız; tür-şekil kısıtı aynen geçerli. Yetki tablo düzeyinde, yeni RLS gerekmez. `MeasurementRepository.importFromHealthConnect` (eklendi → `true`, aynı kayıt → `false`) ve `docs/data-model.md` §5.3. pgTAP: kısıtlar, dört türde Health Connect kaydı ve tekrarı; A ile B aynı `external_id`'yi ayrı ayrı ekleyebilir.
  - **Kabul ölçütleri:** [x] `supabase db reset && supabase test db` yeşil (245/245) · [x] aynı Health Connect kaydı iki kez eklenemiyor, dört türde (`045-health-measurements-source.test.sql`) · [x] eski ölçümler `manual` (pgTAP; gerçek istekte seed'in 13 ölçümü) · [x] `/supabase-check` ve `/authz-test health_measurements` adımları elle: migration baştan kuruluyor, kolon adları migration ile aynı, gerçek istekte ilk aktarma `true` / ikinci `false`; politika ve yetki değişmedi, R1–R16 (`040`) ve kullanıcılar arası tekrar (`045`) geçti · [x] bulutta uygulandı (Büşra Tıraş, `supabase db push`, 2026-11-29; Büşra Tıraş bildirdi, H1–H3 #211)

- [x] **BT7.H2 — Rıza metni v2**
  - **Dal:** `feature/bt7-riza-v2` · **Bağımlı:** BT7.H0 · **Süre:** 1,5 saat
  - **Adımlar:** `lib/features/consent/domain/consent_texts.dart`: `currentConsentVersion = '2026-12-v2'`; metne Health Connect paragrafı: okunan dört tür (kilo, tansiyon, kan şekeri, nabız), yalnızca kullanıcı başlattığında ve seçtiği kayıtlar, izni geri alma yolu. Rıza sürümü değişince her hesap (bulut demo hesapları dahil) bir kez yeniden onaylar; `docs/demo-senaryosu.md`'ye bununla ilgili not (kullanıcı onayı, 2026-11-28).
  - **Kabul ölçütleri:** [x] eski sürümle giriş yapan kullanıcı rıza ekranını görüyor (`test/unit/consent/consent_v2_test.dart`: v1 → `missing`, v2 → `given`) · [x] metin dört türü, amacı ve geri alma yolunu söylüyor (aynı test) · [x] tıbbi yorum ve yasaklı ifade yok (aynı test) · [x] demo senaryosunda yeniden onay notu var (`docs/demo-senaryosu.md`, demo öncesi kontrol listesi)

- [x] **BT7.H3 — Health Connect gizlilik ekranı**
  - **Dal:** `feature/bt7-hc-gizlilik` · **Bağımlı:** BT7.H0 · **Süre:** 2,5 saat
  - **Adımlar:** Ekran `/gizlilik/health-connect` (oturumsuz da açılır; `redirect.dart` `_publicLocations`; view/screen ayrımı): ne okunur (kilo, tansiyon, kan şekeri, nabız; başka tür okunmaz), ne zaman (yalnızca düğmeyle), nereye yazılır, izin nasıl geri alınır (Telefon Ayarları → Health Connect). Android'in izin gerekçesi açılışlarında (`ACTION_SHOW_PERMISSIONS_RATIONALE`, `VIEW_PERMISSION_USAGE`) bu ekran açılır (`MainActivity.getInitialRoute`; uygulama açıksa `onNewIntent`).
  - **Kabul ölçütleri:** [x] ekran dört türü sayıyor (`test/widget/health_import/health_connect_privacy_test.dart`) · [ ] Health Connect'teki "gizlilik politikası" bağlantısı bu ekranı açıyor (telefonda; izinler BT7.H4'te gelince BT7.H5'te denenir) · [x] 360×640 ve 1.3 ölçekte taşma yok (aynı test)

- [x] **BT7.H4 — Health Connect'ten ölçüm aktarma (dört tür)** (#212)
  - **Dal:** `feature/bt7-health-connect` · **Bağımlı:** BT7.H1, BT7.H2, BT7.H3 · **Süre:** 7 saat
  - **Paket:** `health` **13.3.2** (`flutter pub add health:13.3.2`; `pubspec.lock` bu görevde bilerek commit'lenir). 14.0.0 `compileSdk 37` istiyor, Flutter 3.47.7'nin varsayılanı 36. **Paket kararı: Gamze, 2026-11-28 (WhatsApp).**
  - **Adımlar:** Prototip (`d59992c`) `git cherry-pick` ile taşınır ve dört türe genişletilir; `docs/prototip-health-connect.md` yeni karara göre yeniden yazılır. `minSdk 26`, `FlutterFragmentActivity`, yalnızca okuma izinleri (ADR-007). Eşleme (ADR-007 "Health Connect davranışı"): tansiyonda sistolik/diyastolik aynı kayıt kimliğiyle eşleşir, biri eksikse alınmaz; kan şekeri mg/dL, tam sayıya yuvarlanır, ölçüm bağlamını kullanıcı seçer; nabız: dinlenme nabzı + tek örnekli kayıtlar, seriler aktarılmaz, ekranda tek cümlelik not (Büşra Tıraş onayı, 2026-11-28). Elle girişin doğrulama aralıkları geçerli; aralık dışı kayıt seçilemez. Kayıtlar `importFromHealthConnect` ile `external_id = <tür>:<kayıt kimliği>`. Gerçek kaynak varsayılan; `HEALTH_SOURCE=fake` yalnızca emülatör ve demo için. ATDD + `/threat-model`.
  - **Not (2026-11-29):** Paket ve Android ayarları (`health` 13.3.2, `minSdk 26`, `FlutterFragmentActivity`) M7.11'de (#206) geldi; cherry-pick gerekmedi. Ekran doğrudan yeni tasarımla (YT12 "Aktarım (37)") kuruldu; rota `/takip/aktar`.
  - **Kabul ölçütleri:** [x] dört tür listeleniyor, kullanıcı seçmeden kayıt yok (`health_import_route_test.dart`, `health_import_controller_test.dart`) · [x] tansiyon çifti doğru eşleşiyor, eksik çift alınmıyor (`health_import_test.dart`) · [x] kan şekeri bağlam seçilmeden eklenemiyor (route + controller testi) · [x] nabızda çok örnekli seri listelenmiyor (domain + route testi) · [x] aralık dışı değer seçilemiyor (domain testi) · [x] izin reddinde ve Health Connect yoksa mesaj, çökme yok (route testi) · [x] ikinci aktarımda tekrar yok ("Zaten eklendi", sunucuda varsa atlanır; controller + route testi) · [x] yalnızca ADR-007'deki okuma izinleri isteniyor (`health_permissions_test.dart`) · [x] `flutter test` yeşil (916/916, `main` ile birleşik; debug APK derlendi)

- [x] **BT7.H5 — Gerçek telefonda Health Connect denemesi** (#212; kayıt H4'ün PR'ında)
  - **Dal:** `test/bt7-health-connect-cihaz` · **Bağımlı:** BT7.H4 · **Süre:** 2,5 saat
  - **Adımlar:** Samsung SM-A245F'te (Android 16) dört türün her biri için uydurma değerle deneme (veri Samsung Health ya da Health Connect'e yazabilen bir uygulama üzerinden); `FlutterFragmentActivity` değişikliği yüzünden bildirim, PDF paylaşımı ve 112 butonu yeniden denenir. Sonuç `docs/test-kayitlari/health-connect.md`.
  - **Kabul ölçütleri:** [x] kilo kaydı listeye geldi ve doğru değerle kaydedildi (67,3 kg, Samsung Health → Health Connect; `docs/test-kayitlari/health-connect.md`) · [-] tansiyon, kan şekeri ve nabız telefonda denenemedi: Samsung Health bu cihazda yalnızca kilo ve boy için elle girişe izin veriyor; bu üç tür otomatik testlerle doğrulandı · [x] izin geri alınınca uygulama doğru mesaj veriyor · [x] bildirim, PDF paylaşımı ve 112 butonu çalışıyor

- [ ] **BT7.HK — Health Connect kontrolü**
  - **Dal:** `chore/bt7hk-kontrol` · **Bağımlı:** BT7.H5 · **Süre:** 1 saat
  - **Adımlar:** `/verify`; `supabase migration list --linked` 17/17. Belge sahiplerine haber: kullanıcı rehberi (Büşra Yaşar), mimari (Gamze), güvenlik raporu (Meyrem). Yeni APK ve sürüm kararı Gamze'de (G7.3).
  - **Kabul ölçütleri:** [x] bulut ve yerel aynı (`supabase migration list --linked` 17/17, `20261128120000` yerelde ve bulutta; Büşra Tıraş, 2026-11-29) · [ ] ilgili belgeler güncel (bu görevin belgeleri güncel: ADR-007, Q17, mvp-scope, data-model, security-and-privacy §9.2, prototip-health-connect, demo-senaryosu, test kaydı; sahiplerine haber bekleyen: kullanıcı rehberi (Büşra Yaşar), mimari (Gamze), güvenlik raporu (Meyrem))
  - **`/verify` (`main` `c468fed`, 2026-11-29):** biçim 0 değişiklik, analiz temiz, `flutter test -j 12` 916/916, `supabase db reset` + `supabase test db` 245/245; gizli bilgi, log, kod kalıpları, tasarım ve tıbbi sınır taramaları temiz (gitleaks kurulu değil).

### Hafta raporu (bu hafta rapor sırası Büşra Tıraş'ta)

- [ ] **BT7.R — Hafta raporu için sunum belgelerini incele** (2026-11-29, Meyrem'in isteği)
  - **Dal:** `docs/bt7-hafta-raporu` · **Bağımlı:** — · **Süre:** 1 saat
  - **Amaç:** Bu haftanın raporu sende. 4.–7. haftayı baştan yazma; aşağıdaki hazır belgeleri incele, rapora gereken kısmı al, eksik/yanlış gördüğünü düzelt.
  - **Belgeler (hepsi `docs/sunum/final/` altında):** `Yanibasi-Sunum-Metni.txt` (slayt slayt anlatım, 8–9 dk) · `Yanibasi-Final-Sunumu.pptx` (düzenlenebilir sunum, konuşmacı notlu) · `Yanibasi-Final-Sunumu.pdf` · `Yanibasi-Final-Sunumu.html` (tarayıcıda: ok tuşları, `N` notlar) · kaynak: `kaynak/slides/*.html`. Kim ne yaptı: 2. slayt (Gamze 11, Büşra Tıraş 12, Büşra Yaşar 18, Meyrem 17, toplam 58; K işleri hariç). Rakamlar (200 birleşen PR, 818 test, 224 güvenlik testi): 3. slayt. Yeni özellikler: Araçlar (7–8. slayt), Health Connect kilo aktarma (9. slayt), renkli arayüz (10. slayt). Meyrem'in günlüğü: `docs/planlar/meyrem/gunluk.md` (2026-11-29 · M7.12).
  - **Not:** Health Connect slaydı yalnızca kilo aktarma ilk sürümünü anlatıyor; BT7.H1–H5 bitince rapora gerçek durumu sen yaz.
  - **Kabul ölçütleri:** [x] belgeler incelendi (metin, HTML, PPTX, PDF; 2026-11-29) · [ ] rapor bu belgelerle uyumlu (hafta raporu Büşra Tıraş'ta) · [ ] sunumda hata görürsen Meyrem'e bildirildi (düzeltmeler bu PR'da: slayt 2, 3, 9, 11, 13; Meyrem'e haber verilecek)
