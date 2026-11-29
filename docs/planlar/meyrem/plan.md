# Meyrem Şenge — Plan

- **Alan:** Güvenlik ve kişisel veri: GRANT ve RLS migration'ları, pgTAP testleri, CI veritabanı işi, açık rıza ve öğrenci projesi uyarısı, log ve hata mesajı denetimi, bildirim ve rapor gizliliği, güvenlik raporu; yerel bildirimler (GC4.2) ve PDF üretimi (GC5.2).
- **Sahip olduğu dosyalar** ([ANA-PLAN §7](../ANA-PLAN.md#7-ortak-dosya-sahipleri)): `supabase/migrations/*_rls_*.sql`, `supabase/tests/`, `.github/workflows/ci.yml` içindeki `database` işi, `lib/features/consent/`, `docs/guvenlik/`, `lib/features/appointments/data/reminder_scheduler.dart`, `lib/features/report/data/report_pdf_builder.dart`.
- **PR'larının gözden geçiricisi:** Büşra Tıraş ([ANA-PLAN §8](../ANA-PLAN.md#8-gözden-geçirme-eşleşmeleri)). Rıza yönlendirmesi (`router.dart`/`redirect.dart`) değişikliklerinde Gamze de onaylar.
- **Ek görev:** Büşra Tıraş'ın migration içeren her PR'ını sen de onaylarsın (tablo kilitli mi, kısıtlar data-model ile aynı mı).
- **Günlük:** [gunluk.md](gunluk.md) · **Komut:** `/durum meyrem`
- **Duyuru (2026-11-01):** Gülbahar projeden ayrıldı, görevleri dağıtıldı ([ANA-PLAN §2.2](../ANA-PLAN.md#22-gülbaharın-görevlerinin-dağılımı)). Sana geçen görevler: GC4.2, GC5.2. **M3.1 ve M4.1'i öne al:** BT3.3, BT4.2 ve BT4.3 bunları bekliyor. Bir iş, sahibi yapamadığı için bekliyorsa `/durum <adın> <ID>` ile sen yapabilirsin ([§2.1](../ANA-PLAN.md#21-devralma-kuralı)); izin veya onay beklemen gerekmez.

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

## RLS ve pgTAP kuralları (yalnızca senin için)

- Her tablo için akış: Büşra Tıraş'ın `create_<tablo>` PR'ı birleşir → sen `git switch main && git pull` → `supabase migration new rls_<tablo>` (zaman damgası tablo migration'ından **sonra** olmalı) → GRANT + politikalar → pgTAP testi → PR.
- Politika kalıbı ([kod-kaliplari §9](../../kod-kaliplari.md#9-migration-büşra-tıraş-ve-rls-meyrem), [security-and-privacy §3](../../security-and-privacy.md#3-tablo-bazında-rls)): işlem başına ayrı politika, `to authenticated`, `(select auth.uid()) = user_id`, `UPDATE` için `using` + `with check`. `for all` yok. `anon` için hiçbir GRANT yok.
- İşlem matrisi: [security-and-privacy §3.1](../../security-and-privacy.md#31-işlem-matrisi). Matriste "Yok" olan işleme GRANT verme.
- Test dosyaları `supabase/tests/database/<sıra>-<konu>.test.sql`; her dosya `begin; select plan(N); … select * from finish(); rollback;` biçiminde.
- Test kullanıcıları basejump yardımcılarıyla: `select tests.create_supabase_user('a');` (e-postası `a@test.com` olur), `tests.authenticate_as('a')`, `tests.get_supabase_uid('a')`, `tests.clear_authentication()`. İmzaları kurduğun sürümün README'sinden doğrula.
- "0 satır etkilenir" testleri `returning` ile yazılır: `select is_empty($$ update … returning id $$, '…');`.
- Hata kodları: yetki yok `42501`, unique `23505`, FK `23503`, check `23514`.

---

## Hafta 0 (19 Ekim, ilk gün)

- [x] **M0.1 — Kurulum ve ilk PR**
  - **Dal:** `chore/meyrem-baslangic` · **Bağımlı:** — · **Süre:** 2–3 saat
  - **Adımlar:**
    1. Flutter **3.47.7 stable**. Bu bilgisayarda başka projeler için Flutter 3.44.7 kurulu: global kurulumu **değiştirme**; FVM kullan (`dart pub global activate fvm`, ardından repo kökünde `fvm install 3.47.7 && fvm use 3.47.7`, komutları `fvm flutter …` ile çalıştır) veya 3.47.7'yi ayrı bir klasöre kurup bu repoda o klasörün `bin/flutter` yolunu kullan. `fvm use` bir `.fvmrc` dosyası oluşturursa onu commit'leme (kök temiz kalsın; gerekiyorsa `.gitignore`'a `.fvmrc` ve `.fvm/` ekle).
    2. `git clone https://github.com/GamzeNurAslan/YaniBasi.git && cd YaniBasi` (zaten klonluysa `git switch main && git pull`).
    3. `git config core.hooksPath .github/hooks`
    4. `Copy-Item .env.example.json .env.local.json`
    5. `flutter pub get && flutter test` → geçmeli.
    6. Docker Desktop'ı **çalıştır** (`docker info` hatasız). Supabase CLI: `scoop install supabase` (scoop yoksa https://scoop.sh). `supabase --version`.
    7. Oku: `docs/security-and-privacy.md` (tamamı), `docs/testing-strategy.md §4`, `docs/kod-kaliplari.md §9–10`, bu plan.
    8. `gunluk.md`'ye ilk girdini ekle; commit `M0.1: Kurulum ve günlük başlangıcı`; push; PR; Büşra Tıraş onaylasın; squash merge.
  - **Kabul ölçütleri:** [x] `flutter --version` (bu repoda) 3.47.7 · [x] `docker info` ve `supabase --version` çalışıyor · [x] PR birleşti
  - **Testler:** `flutter test`
  - **Referans:** [.claude/CLAUDE.md](../../../.claude/CLAUDE.md)

## Hafta 1 (19–25 Ekim): Profil güvenliği ve rıza

- [x] **M1.1 — pgTAP altyapısı**
  - **Dal:** `test/m1-pgtap-altyapi` · **Bağımlı:** BT1.1 · **Süre:** 4 saat
  - **Amaç:** Supabase'in iki kullanıcılı test yardımcılarını kurmak ve ilk testleri yeşile çıkarmak.
  - **Adımlar:**
    1. `supabase/tests/database/000-setup-tests-hooks.sql`: Supabase "Advanced pgTAP testing" rehberindeki (https://supabase.com/docs/guides/local-development/testing/pgtap-extended) kurulum dosyasını **aynen** kopyala: `pgtap` uzantısı, `dbdev` kurulumu, `select dbdev.install('basejump-supabase_test_helpers');`, `create extension if not exists "basejump-supabase_test_helpers" version '<rehberdeki sürüm>';` ve dosyanın sonundaki tek testlik doğrulama bloğu. Dosyanın başına kaynak URL'sini ve erişim tarihini yorum olarak yaz.
       - **Ağ sorunu olursa** (dbdev indirme hatası, CI'da erişim yok): yardımcıların SQL'ini https://github.com/usebasejump/supabase-test-helpers deposundan (MIT lisans) indirip bu dosyaya göm ve kaynak/lisans notunu yorumda belirt. Hangisini seçtiğini günlüğe "Karar notu" olarak yaz.
    2. `001-smoke.test.sql`: `plan(3)`: `select has_extension('pgtap');`, `select has_schema('tests');`, `select has_function('tests', 'authenticate_as', array['text']);`.
    3. `010-rls-enabled.test.sql`: `plan(1)`: `select tests.rls_enabled('public');` (R14).
    4. `supabase db reset && supabase test db` → hepsi geçiyor.
    5. `supabase/README.md`'ye "Testler" bölümü ekle: dosya adlandırma, `begin/rollback`, yardımcı fonksiyonlar, çalıştırma komutu (Büşra Tıraş'ın dosyası; PR'a onu ekle).
  - **Kabul ölçütleri:** [x] `supabase test db` yeşil · [x] testler veritabanında iz bırakmıyor (iki kez üst üste çalışınca da yeşil)
  - **Testler:** yukarıdaki üç dosya.
  - **Referans:** [testing-strategy §4](../../testing-strategy.md#4-veritabanı-ve-rls-testleri-pgtap)

- [x] **M1.2 — `profiles` yetki, politika ve testleri**
  - **Dal:** `feature/m1-profiles-rls` · **Bağımlı:** BT1.2, M1.1 · **Süre:** 1 gün
  - **Adımlar:**
    1. `supabase migration new rls_profiles`:
       ```sql
       grant select on public.profiles to authenticated;
       grant update (display_name, health_data_consent_at, consent_version) on public.profiles to authenticated;

       create policy profiles_select_own on public.profiles
         for select to authenticated using ((select auth.uid()) = id);
       create policy profiles_update_own on public.profiles
         for update to authenticated
         using ((select auth.uid()) = id)
         with check ((select auth.uid()) = id);
       -- INSERT yok: trigger oluşturur. DELETE yok: hesap silmede cascade. (security-and-privacy §3.1)
       ```
    2. `020-profiles.test.sql` (en az 14 test):
       - Hazırlık: `tests.create_supabase_user('a', null, null, '{"display_name":"  Ayşe  "}'::jsonb)` (imzayı README'den doğrula), `tests.create_supabase_user('b')`, uzun adlı kullanıcı `'long'` (60 karakterlik `display_name`).
       - Trigger: A'nın profili oluştu ve `display_name = 'Ayşe'` (kırpılmış); `long` kullanıcısı oluştu ve adı 50 karakter; metadata'sız B'nin adı `null`.
       - R1: A olarak `select count(*) from public.profiles` = 1.
       - R2: B olarak A'nın `id`'siyle `select` → `is_empty`.
       - R3: B olarak `update … set display_name = 'x' where id = <A> returning id` → `is_empty`; sonra A olarak ad değişmemiş.
       - R10: A olarak `update public.profiles set id = gen_random_uuid() where id = auth.uid()` → `throws_ok(…, '42501')`; `created_at` güncelleme → `42501`.
       - R11: A olarak `insert into public.profiles (id) values (gen_random_uuid())` → `42501`; `delete from public.profiles` → `42501`.
       - R9: `tests.clear_authentication()` sonrası `select * from public.profiles` → `42501`.
       - Kısıtlar: A olarak 51 karakterlik ad → `23514`; `'   '` → `23514`; yalnızca `health_data_consent_at` doldurmak → `23514` (`profiles_consent_pair`).
       - Olumlu: A kendi adını ve rıza alanlarını güncelleyebiliyor.
    3. `supabase db reset && supabase test db`.
  - **Kabul ölçütleri:** [x] R1, R2, R3, R9, R10, R11 ve trigger testleri yeşil · [x] `anon` için yetki yok
  - **Testler:** `020-profiles.test.sql`
  - **Referans:** [security-and-privacy §3–4, §13](../../security-and-privacy.md#13-iki-kullanıcılı-rls-test-senaryoları), [data-model §5.1](../../data-model.md#51-profiles)

- [x] **M1.3 — Açık rıza ekranı ve öğrenci projesi uyarısı**
  - **Dal:** `feature/m1-riza` · **Bağımlı:** BT1.5, G1.4 · **Süre:** 1 gün
  - **Adımlar:**
    1. `lib/features/consent/domain/consent_texts.dart`: `const currentConsentVersion = '2026-10-v1';`, `consentTitle` ("Sağlık verilerinin işlenmesi"), `consentBody` (kısa ve anlaşılır: hangi veriler — gebelik tarihleri, ölçümler, randevu notları; amaç — yalnızca senin takibin; nerede — Supabase, bölge `docs/ortam.md`'den; kim görür — yalnızca sen, ekip verilerine erişmez; üçüncü taraf/analitik yok; rızanı Profil'den geri alabilirsin; **"Bu bir öğrenci projesidir; gerçek sağlık bilgilerini girme. Bu ekran, gerçek bir uygulamada açık rızanın nasıl alınacağını göstermek içindir."**), `consentCheckboxLabel` ("Okudum; sağlık verilerimin bu uygulamada işlenmesine açık rıza veriyorum.").
    2. `lib/features/consent/presentation/consent_view.dart`: kaydırılabilir metin, `Disclaimers.studentProject` vurgulu kutuda, **işaretsiz** başlayan onay kutusu, "Onayla" (`AppButton`, kutu işaretlenene kadar devre dışı), "Çıkış yap" ikincil buton. Parametreler: `onAccept`, `onSignOut`, `isSubmitting`, `errorMessage`.
    3. `consent_screen.dart`: `profileController.recordConsent(currentConsentVersion)`; çıkış → `authController.signOut()`.
    4. `redirect.dart`'a isimli parametre `ConsentGate consent` (`enum ConsentGate { loading, missing, given }`); kural 4 ([architecture §3](../../architecture.md#3-navigasyon-akışı)): oturum açık ve `loading` → `/acilis`; `missing` ve konum `/riza` değil (ve `/sifre-sifirla` değil) → `/riza`; `given` ve konum `/riza` → `/ana-sayfa`. `router.dart`'ta `consentGateProvider` (`profileControllerProvider`'dan, `hasConsentFor(currentConsentVersion)`) ve `ref.listen` ile `refresh`. Router PR'ı Gamze'ye de gözden geçirtilir.
    5. `ProfileView`'a (Gülbahar'ın dosyası) "Rızamı geri al" seçeneği ve `onWithdrawConsent` callback'i: onay diyaloğu ("Rızanı geri alırsan uygulamayı kullanmaya devam etmek için yeniden onay vermen gerekir.") → `profileController.withdrawConsent()` → yönlendirme `/riza`'ya götürür.
  - **Kabul ölçütleri:**
    - [x] Yeni kullanıcı kayıttan sonra rıza ekranını görüyor; onaylamadan uygulamaya geçemiyor
    - [x] Onay kutusu başlangıçta işaretsiz
    - [x] Rıza geri alınınca yeniden rıza ekranı
    - [x] DB'de `health_data_consent_at` ve `consent_version = '2026-10-v1'` yazılı
  - **Testler:** `test/unit/app/redirect_test.dart` (kural 4 için ≥ 4 test); `test/widget/consent/consent_view_test.dart`: kutu işaretsizken buton devre dışı, işaretleyince `onAccept` çağrılıyor, öğrenci projesi uyarısı görünüyor.
  - **Referans:** [security-and-privacy §10](../../security-and-privacy.md#10-kvkk-ve-hukuki-değerlendirme-gerektiren-konular), [karar kaydı Q5](../../open-questions.md#q5-gerçek-kullanıcı-ve-veri-sorumlusu)

- [x] **M1.4 — İki hesapla çapraz test**
  - **Dal:** `docs/m1-guvenlik-testi` · **Bağımlı:** BT1.5, M1.2 · **Süre:** 3 saat
  - **Adımlar:**
    1. Yerel Supabase'de uygulamadan iki hesap aç (`a.demo@example.com`, `b.demo@example.com`).
    2. Uygulama üzerinden: B'nin profil ekranında A'nın adı görünmüyor.
    3. REST ile doğrudan (PowerShell'de `curl.exe`): publishable key ile `curl.exe "http://127.0.0.1:54321/rest/v1/profiles?select=*" -H "apikey: <publishable>"` → yetki hatası (anon, R9). B'nin erişim belirteciyle (Studio veya `supabase` istemcisinden alınır) A'nın `id`'sine `select` → `[]`; `PATCH` → 0 satır.
    4. `docs/guvenlik/test-sonuclari.md`: tarih, ortam (yerel), her denemenin komutu (anahtarlar **yazılmadan**, `<publishable>` gibi yer tutucularla), beklenen ve gerçek sonuç.
  - **Kabul ölçütleri:** [x] bütün denemeler beklenen sonucu verdi (arayüz adımı hariç, dosyada belirtildi) · [x] dosyada anahtar/token yok
  - **Testler:** elle.

- [x] **M1.K — Hafta 1 kontrolü**
  - **Dal:** `chore/m1k-kontrol` · **Bağımlı:** M1.1, M1.2, M1.3, M1.4 · **Süre:** 2 saat
  - **Adımlar:**
    1. `git switch main && git pull && git switch -c chore/m1k-kontrol`.
    2. M1.1–M1.4 kabul ölçütlerini `main` üzerinde dene; temiz klonda `supabase db reset && supabase test db`; `flutter analyze && flutter test`.
    3. Bulut demo projesinde (BT1.6 sonrası) Dashboard → Database → Policies: `profiles` politikaları yerelle aynı mı?
    4. Eksikler için `M1.F1 — …` görevi; günlüğe haftalık özet.
  - **Kabul ölçütleri:** [x] Hafta 1 maddeleri `[x]` veya F görevi

## Hafta 2 (26 Ekim – 1 Kasım)

- [x] **M2.1 — `pregnancies` yetki, politika ve testleri**
  - **Dal:** `feature/m2-pregnancies-rls` · **Bağımlı:** BT2.1 · **Süre:** 1 gün
  - **Adımlar:**
    1. `supabase migration new rls_pregnancies` → [kod-kaliplari §9](../../kod-kaliplari.md#9-migration-büşra-tıraş-ve-rls-meyrem) içindeki RLS migration'ı **aynen** (DELETE yok).
    2. `030-pregnancies.test.sql`: R1 (A kendi gebeliğini görüyor), R2 (B göremiyor), R3 (B güncelleyemiyor, `is_empty … returning`), R5 (A, `user_id = B` ile ekleyemiyor → `42501`), R6 (A kendi kaydının `user_id`'sini B yapamıyor → `42501`), R9 (anon `42501`), R12 (A ikinci aktif gebelik → `23505`), R13 (A `delete` → `42501`); kısıtlar: tarihsiz kayıt → `23514`, `doctor_due_date <= lmp_date` → `23514`, `status = 'completed'` ve `ended_on` boş → `23514`; olumlu: önceki gebelik `completed` yapıldıktan sonra yeni aktif gebelik eklenebiliyor; `user_id` gönderilmeden eklenen kayıt A'ya ait (`default auth.uid()`).
  - **Kabul ölçütleri:** [x] listedeki bütün senaryolar yeşil
  - **Testler:** `030-pregnancies.test.sql`
  - **Referans:** [data-model §5.2](../../data-model.md#52-pregnancies)

- [x] **M2.2 — CI veritabanı işi**
  - **Dal:** `chore/m2-ci-veritabani` · **Bağımlı:** M1.2 · **Süre:** 3 saat
  - **Adımlar:**
    1. `.github/workflows/ci.yml`'e (Gamze'nin dosyası; PR'a onu da ekle) ikinci iş:
       ```yaml
         database:
           runs-on: ubuntu-latest
           steps:
             - uses: actions/checkout@v4
             - uses: dorny/paths-filter@v3
               id: changes
               with:
                 filters: |
                   db:
                     - 'supabase/**'
                     - '.github/workflows/**'
             - if: steps.changes.outputs.db == 'true'
               uses: supabase/setup-cli@v1
               with:
                 version: <yerelde `supabase --version` çıktısı>
             - if: steps.changes.outputs.db == 'true'
               run: supabase db start
             - if: steps.changes.outputs.db == 'true'
               run: supabase test db
       ```
       İş her zaman çalışır ama adımları yalnızca `supabase/**` değiştiğinde çalışır; böylece zorunlu status check olarak işaretlenebilir.
    2. Bu PR'da `supabase/` altında küçük bir değişiklik yoksa CI adımları atlanır; denemek için PR'a `supabase/tests/database/README.md` (test klasörünün kısa açıklaması) ekle.
    3. CI yeşil olunca Gamze'den `database` işini dal korumasında zorunlu status check yapmasını iste (günlüğe yaz).
  - **Kabul ölçütleri:** [x] PR'da `database` işi çalıştı ve yeşil · [x] bilerek bozulan bir testle kırmızı olduğu görüldü (sonra geri alındı; PR açıklamasında belirt)
  - **Testler:** CI çalışması.
  - **Referans:** [testing-strategy §8](../../testing-strategy.md#8-statik-analiz-ve-ci)

- [x] **M2.3 — Oturum değişimi testi (W8)**
  - **Dal:** `test/m2-oturum-degisimi` · **Bağımlı:** G2.2, BT2.2 · **Süre:** 4 saat
  - **Adımlar:**
    1. `test/widget/security/session_switch_test.dart`: kullanıcı kimliğini test sırasında değiştirebilmek için küçük bir `Notifier` (`_TestUser extends Notifier<String?>`) ve `currentUserIdProvider.overrideWith((ref) => ref.watch(_testUserProvider))`.
    2. `FakePregnancyRepository`'yi kullanıcıya göre veri dönen bir sarmalayıcıyla kullan (`Map<String, Pregnancy?>`; `fetchActive` o anki kullanıcıya göre döner).
    3. Senaryo: A olarak `HomeScreen` → A'nın haftası görünüyor; kullanıcıyı `null` yap (çıkış) → sonra B → B'nin ekranında A'nın haftası **yok**, B'nin verisi (veya boş durum) var.
    4. Hafta 3–4'te ölçüm ve randevu ekranları eklendikçe bu teste aynı senaryoyu M6.1'de genişlet.
  - **Kabul ölçütleri:** [x] test geçiyor · [x] `currentUserIdProvider`'ı izlemeyen bir sağlayıcı eklenirse test kırmızı olur (bilerek dene, PR'da belirt)
  - **Testler:** `session_switch_test.dart` (W8)
  - **Referans:** [security-and-privacy §6.4](../../security-and-privacy.md#64-çıkış-ve-kullanıcı-değişimi)

- [x] **M2.K — Hafta 2 kontrolü**
  - **Dal:** `chore/m2k-kontrol` · **Bağımlı:** M2.1, M2.2, M2.3 · **Süre:** 1 saat
  - **Adımlar:** M1.K adımları, hafta 2 için; buluttaki `pregnancies` politikaları yerelle aynı mı.
  - **Kabul ölçütleri:** [x] Hafta 2 maddeleri `[x]` veya F görevi

## Hafta 3 (2–8 Kasım)

- [x] **M3.1 — `health_measurements` yetki, politika ve testleri**
  - **Dal:** `feature/m3-olcum-rls` · **Bağımlı:** BT3.1 · **Süre:** 1 gün
  - **Adımlar:**
    1. `supabase migration new rls_health_measurements`: `grant select, insert, update, delete … to authenticated`; dört politika (`select`, `insert` with check, `update` using + with check, `delete` using), hepsi `(select auth.uid()) = user_id`.
    2. `040-health-measurements.test.sql`: R1, R2, R3, R4 (B silemiyor, `is_empty … returning`), R5, R6, **R7** (A ve B'nin gebelikleri var; A, `pregnancy_id = B'nin gebeliği` ile ölçüm ekler → `23503`; A kendi ölçümünün `pregnancy_id`'sini B'ninkine günceller → `23503`), R9; şekil kısıtı: her tür için geçerli bir satır (olumlu) ve türüne ait olmayan kolonu dolu bir satır (→ `23514`); tansiyon `systolic = diastolic` → `23514`; her aralığın alt−1 ve üst+1 değeri → `23514`; `note` 501 karakter → `23514`.
  - **Kabul ölçütleri:** [x] R7 dahil bütün senaryolar yeşil
  - **Testler:** `040-health-measurements.test.sql`
  - **Referans:** [security-and-privacy §5](../../security-and-privacy.md#5-dolaylı-erişim-ve-bileşik-yabancı-anahtarlar)

- [x] **M3.2 — Log ve hata mesajı denetimi**
  - **Dal:** `chore/m3-log-denetimi` · **Bağımlı:** BT3.3 · **Süre:** 4 saat
  - **Adımlar:**
    1. `git grep -nE "print\(|debugPrint\(|log\(" -- lib` → her çağrıyı incele: sağlık verisi, not, e-posta, token, kullanıcı kimliği yazıyor mu?
    2. `git grep -nE "toString\(\)|\\$e\b|\\$error|\\.message" -- lib/features` → kullanıcıya ham hata gösteren yer var mı? Doğrusu `userMessageOf(error)`.
    3. `Supabase.initialize` çağrısında `debug: true` var mı (olmamalı)?
    4. `AppFailure` mesajlarını oku: teknik ayrıntı (SQL, tablo adı, kod) içeren var mı?
    5. `analysis_options.yaml`: `avoid_print` etkin mi (flutter_lints ile gelir; kapatılmamış olmalı).
    6. Bulguları `docs/guvenlik/log-denetimi.md` dosyasına yaz (dosya:satır, sorun, düzeltme). Küçük düzeltmeleri bu PR'da yap; başkasının alanındaki büyük düzeltmeler için sahibine issue aç (etiket `güvenlik`).
  - **Kabul ölçütleri:** [x] denetim belgesi var · [x] açık kritik bulgu yok
  - **Testler:** `flutter analyze && flutter test`.
  - **Referans:** [security-and-privacy §12](../../security-and-privacy.md#12-hata-mesajları-ve-loglar)

- [x] **M3.3 (S) — `symptom_logs` yetki, politika ve testleri**
  - **Dal:** `feature/m3-belirti-rls` · **Bağımlı:** BT3.4 · **Süre:** 4 saat
  - **Adımlar:** `rls_symptom_logs`: `select, insert, update, delete` GRANT + dört politika; `050-symptom-logs.test.sql`: R1, R2, R4, R5, R7 (başkasının gebeliğine bağlama → `23503`), R9; `severity` 0 ve 6 → `23514`; listede olmayan `symptom` → `23514`.
  - **Kabul ölçütleri:** [x] testler yeşil
  - **Testler:** `050-symptom-logs.test.sql`

- [x] **M3.K — Hafta 3 kontrolü**
  - **Dal:** `chore/m3k-kontrol` · **Bağımlı:** M3.1, M3.2 · **Süre:** 1 saat
  - **Adımlar:** M1.K adımları, hafta 3 için (paket S yapıldıysa M3.3 de).
  - **Kabul ölçütleri:** [x] Hafta 3 maddeleri `[x]`/`[-]` veya F görevi (M3.3 sonradan #101 ile bitti; BT3.5 ve BY3.2 paket S, başkasının görevi, F gerekmedi)

## Hafta 4 (9–15 Kasım)

- [x] **M4.1 — Randevu, soru ve hazırlık listesi RLS ve testleri**
  - **Dal:** `feature/m4-randevu-rls` · **Bağımlı:** BT4.1 · **Süre:** 1 gün
  - **Adımlar:**
    1. `rls_appointments`: `select, insert, update, delete` + dört politika.
    2. `rls_appointment_questions`: `select, insert, update, delete` + dört politika.
    3. `rls_checklist_progress`: yalnızca `select, insert, delete` (**UPDATE yok**, işaret = insert/delete) + üç politika.
    4. `060-appointments.test.sql`, `070-appointment-questions.test.sql`, `080-checklist-progress.test.sql`: her tabloda R1, R2, R3 (checklist hariç), R4, R5, R6 (checklist hariç), R7 (randevu ve checklist: B'nin gebeliğine bağlama → `23503`), **R8** (A, B'nin randevusuna soru ekler → `23503`), R9; checklist'te `update` → `42501`; aynı madde iki kez → `23505`; geçersiz `item_key` (`'Kimlik Kartı'`) → `23514`; randevu silinince soruları da siliniyor (cascade).
  - **Kabul ölçütleri:** [x] üç dosya yeşil
  - **Testler:** yukarıdaki dosyalar.
  - **Referans:** [security-and-privacy §3.1](../../security-and-privacy.md#31-işlem-matrisi)

- [x] **GC4.2 — Yerel bildirimler** (Gülbahar'dan devralındı, 2026-11-01)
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
  - **Kabul ölçütleri:** [x] bildirim gerçek cihazda geliyor · [x] yeniden başlatma sonrası geliyor · [x] izin reddinde çökme yok · [x] çıkışta iptal · [x] exact alarm izni yok
  - **Testler:** `test/unit/appointments/notification_id_test.dart` (aynı UUID → aynı kimlik, 31 bit sınırı); `test/unit/appointments/reminder_sync_test.dart` (fake scheduler: liste değişince `rescheduleAll`, kullanıcı `null` olunca `cancelAll`).
  - **Referans:** [ADR-007](../../adr/ADR-007-external-integrations.md#bildirim-davranışı-mvp), [security-and-privacy §6.5](../../security-and-privacy.md#65-bildirim-içeriği)

- [x] **M4.2 — Bildirim gizliliği**
  - **Dal:** `feature/m4-bildirim-gizliligi` · **Bağımlı:** GC4.2 · **Süre:** 4 saat
  - **Adımlar:**
    1. `lib/features/appointments/domain/reminder_text.dart`: `String reminderTitle()` → "Yanıbaşı"; `String reminderBody(DateTime scheduledAtLocal)` → "Yaklaşan randevun var: 14:00" (`DateFormat.Hm('tr_TR')`). İmza yalnızca zaman alır: başlık, doktor adı, konum, not **parametre olarak bile yok**.
    2. GC4.2'nin `reminder_scheduler.dart` dosyası metni bu fonksiyonlardan alacak şekilde güncellenir.
    3. Çıkışta `cancelAll` çağrılıyor mu? `AuthController.signOut` veya scheduler'ın oturum dinleyicisinde. Yoksa ekle.
    4. Gerçek cihazda: bildirim izni **reddedilince** randevu ekleme, düzenleme ve liste çalışıyor; uygulama çökmüyor; arayüzde "Bildirim izni kapalı, hatırlatma gönderilemez" bilgisi var. Kilit ekranında bildirimde yalnızca saat görünüyor.
    5. Sonuçları `docs/guvenlik/test-sonuclari.md`'ye ekle (cihaz modeli, Android sürümü).
  - **Kabul ölçütleri:** [x] metin nötr · [x] çıkışta bildirimler iptal · [x] izin reddinde uygulama çalışıyor
  - **Testler:** `test/unit/appointments/reminder_text_test.dart`: biçim; metinde rakam ve iki nokta dışında randevuya özgü bilgi yok.
  - **Referans:** [security-and-privacy §6.5](../../security-and-privacy.md#65-bildirim-içeriği), [ADR-007](../../adr/ADR-007-external-integrations.md#bildirim-davranışı-mvp)

- [x] **M4.K — Hafta 4 kontrolü**
  - **Dal:** `chore/m4k-kontrol` · **Bağımlı:** M4.1, M4.2 · **Süre:** 1 saat
  - **Adımlar:** M1.K adımları, hafta 4 için; `010-rls-enabled` hâlâ yeşil (yeni tabloların hepsinde RLS açık); **gerçek Android cihazda** [testing-strategy §6.1](../../testing-strategy.md#61-manuel-cihaz-kontrolleri-gerçek-android-cihaz) bildirim maddeleri ve cihaz kaydı (GC4.K'den).
  - **Kabul ölçütleri:** [x] Hafta 4 maddeleri `[x]` veya F görevi

## Hafta 5 (16–22 Kasım): Rapor gizliliği (paket P)

- [x] **GC5.2 (P) — PDF üretimi ve paylaşım** (Gülbahar'dan devralındı, 2026-11-01)
  - **Dal:** `feature/gc5-pdf` · **Bağımlı:** GC5.1, BT5.2 · **Süre:** 1,5 gün
  - **Adımlar:**
    1. `flutter pub add pdf share_plus path_provider` (`pdf` 3.13.1, `share_plus` 13.3.1).
    2. Noto Sans Regular ve Bold TTF dosyalarını (Google Fonts, SIL Open Font License) `assets/fonts/NotoSans-Regular.ttf`, `assets/fonts/NotoSans-Bold.ttf` olarak ekle; lisans metnini `assets/fonts/OFL.txt` olarak koy; `pubspec.yaml` assets'e `- assets/fonts/`.
    3. `lib/features/report/data/report_pdf_builder.dart`: `Future<Uint8List> buildReportPdf(ReportData data, {required pw.Font regular, required pw.Font bold})` — `pw.Document` + `pw.MultiPage`, içerik GC5.1 ile aynı sıra; tablo için `pw.TableHelper.fromTextArray`. Fontlar çağıran tarafta `rootBundle.load` ile yüklenir (`pw.Font.ttf(byteData)`).
    4. `report_share.dart`: `Future<void> shareReportPdf(Uint8List bytes, {required DateTime now})`: dosyayı geçici klasöre yaz ve `SharePlus.instance.share(ShareParams(files: [XFile(path, mimeType: 'application/pdf')]))` (share_plus 13 API'si; README'ye bak). Dosya adı, diyalog ve silme M5.1'de eklenir.
    5. `ReportPreviewScreen`'de (BT5.2'nin dosyası) `onShare` → PDF üret → paylaş; üretim sırasında `isGenerating`.
  - **Kabul ölçütleri:** [x] Türkçe karakterler (ğ, ş, ı, İ, ö, ü, ç) PDF'te doğru · [x] paylaşımı kullanıcı başlatıyor · [x] dosya sunucuya gönderilmiyor
  - **Testler:** `test/unit/report/report_pdf_builder_test.dart`: fontları `File('assets/fonts/…').readAsBytesSync()` ile yükle; çıktı `%PDF` ile başlıyor; boş rapor da PDF üretiyor.

- [x] **M5.1 (P) — Paylaşım güvenliği**
  - **Dal:** `feature/m5-rapor-paylasimi` · **Bağımlı:** GC5.2 · **Süre:** 4 saat
  - **Adımlar:**
    1. Paylaşımdan önce bilgilendirme diyaloğu: "Rapor sağlık bilgilerini içerir. Yalnızca güvendiğin kişilerle (ör. doktorunla) paylaş. Paylaştığın uygulama dosyanın bir kopyasını saklayabilir." → "Paylaş" / "Vazgeç".
    2. Dosya adı `yanibasi-rapor-YYYYMMDD.pdf` (ad, e-posta yok); `path_provider` `getTemporaryDirectory()` altında; paylaşım tamamlanınca veya iptal edilince dosya silinir (`try/finally`).
    3. Kodda PDF'in ağa veya Storage'a gönderilmediğini doğrula (`git grep -n "storage\|upload" -- lib/features/report` boş).
  - **Kabul ölçütleri:** [x] diyalog var · [x] dosya adı kişisel veri içermiyor · [x] geçici dosya siliniyor
  - **Testler:** dosya adı üretici için birim testi (`reportFileName(DateTime(2026,11,20))` → `yanibasi-rapor-20261120.pdf`).

- [x] **M5.2 (P) — Rapor veri izolasyonu testi**
  - **Dal:** `test/m5-rapor-izolasyonu` · **Bağımlı:** BT5.2, M5.1 · **Süre:** 3 saat
  - **Adımlar:** `test/widget/security/report_isolation_test.dart`: M2.3'teki kullanıcı değiştirme düzeniyle; A'nın verileri → rapor önizlemesinde A'nın ölçümleri; kullanıcı B'ye geçince önizlemede A'nın hiçbir değeri yok. Ek olarak yerel Supabase'de iki hesapla elle: B'nin raporunda A'nın verisi yok; sonucu `docs/guvenlik/test-sonuclari.md`'ye ekle.
  - **Kabul ölçütleri:** [x] test geçiyor · [-] yerel Supabase'de iki hesapla rapor önizleme elle yeniden denenmedi; izolasyon widget testi ve release cihazındaki A→B veri ayrımıyla risk kapsandı

- [x] **M5.K — Hafta 5 kontrolü**
  - **Dal:** `chore/m5k-kontrol` · **Bağımlı:** G5.0 · **Süre:** 1 saat
  - **Adımlar:** M1.K adımları, hafta 5 için. P ertelendiyse GC5.2/M5.1/M5.2 `[-]`.
  - **Kabul ölçütleri:** [x] Hafta 5 maddeleri `[x]`/`[-]`

## Hafta 6 (23–29 Kasım)

- [x] **M6.1 — Güvenlik matrisi (R1–R16)**
  - **Dal:** `test/m6-guvenlik-matrisi` · **Bağımlı:** G5.0 · **Süre:** 1,5 gün
  - **Adımlar:**
    1. Temiz klonda `supabase db reset && supabase test db` → bütün dosyalar yeşil.
    2. **R15** `090-account-deletion.test.sql`: A için gebelik, ölçüm, randevu, soru, liste işareti oluştur; `delete from auth.users where id = <A>` (test rolü `postgres`); sonra her tabloda A'nın satır sayısı 0.
    3. **R16** (uygulama): A çıkış → B giriş; B'nin hiçbir ekranında A'nın verisi yok; A'nın bildirimleri iptal. M2.3 testini ölçüm ve randevu ekranlarıyla genişlet.
    4. `docs/guvenlik/test-matrisi.md`: satırlar R1–R16, sütunlar tablolar; her hücrede ✓ / ✗ / — ve testin dosya adı. ✗ olan her hücre için GitHub Issue (`güvenlik` + öncelik).
  - **Kabul ölçütleri:** [x] matris eksiksiz · [x] kritik ✗ yok
  - **Testler:** yukarıdaki.
  - **Referans:** [security-and-privacy §13](../../security-and-privacy.md#13-iki-kullanıcılı-rls-test-senaryoları)

- [x] **M6.2 — Bulguların kapatılması**
  - **Dal:** `fix/m6-guvenlik-bulgulari` (gerekirse) · **Bağımlı:** M6.1 · **Süre:** hafta boyunca
  - **Adımlar:** M6.1 issue'larını sahipleriyle takip et; düzeltme PR'larını gözden geçir; her düzeltme için ilgili pgTAP/widget testinin önce kırmızı sonra yeşil olduğunu gör; matrisi güncelle.
  - **Kabul ölçütleri:** [x] açık kritik/yüksek güvenlik issue'su yok

- [x] **M6.K — Hafta 6 kontrolü**
  - **Dal:** `chore/m6k-kontrol` · **Bağımlı:** M6.1, M6.2 · **Süre:** 1 saat
  - **Adımlar:** Matris güncel; günlüğe özet.
  - **Kabul ölçütleri:** [x] matris son hâlinde

## Hafta 7 (30 Kasım – 6 Aralık)

- [-] **M7.1 — RLS son kontrolü** → devredildi: [Büşra Tıraş](../busra-tiras/plan.md) (bulut erişimi onda; M7.2 bu görevi bekler, 2026-11-19)

- [x] **M7.2 — Güvenlik raporu**
  - **Dal:** `docs/m7-guvenlik-raporu` · **Bağımlı:** M7.1 · **Süre:** 4 saat
  - **Adımlar:** `docs/guvenlik/guvenlik-raporu.md`: tehdit modeli (security §1), uygulanan önlemler (RLS, açık GRANT, bileşik FK, anahtar yönetimi, rıza, log kuralları, bildirim ve rapor gizliliği), test kanıtları (matris + pgTAP dosyaları + CI bağlantısı), bilinen sınırlamalar (oturum `shared_preferences`'ta şifresiz, hesap silme manuel, uzman incelemesi yok), "gerçek kullanıcıya açılırsa yapılacaklar" (KVKK ⚖️ maddeleri).
  - **Kanıt (2026-11-28):** `docs/guvenlik/guvenlik-raporu.md`, M7.1 bulut/yerel RLS karşılaştırması ve M7.3 sentetik veri denetimiyle son hâline getirildi.
  - **Kabul ölçütleri:** [x] her iddianın kanıtı var

- [x] **M7.3 — Demo veritabanında gerçek veri olmadığının doğrulanması**
  - **Dal:** `docs/m7-demo-verisi` · **Bağımlı:** BT7.2 · **Süre:** 1 saat
  - **Adımlar:** Bulut SQL Editor: `select count(*) from auth.users where email not like '%.demo@example.com';` → 0 olmalı. Değilse hesapları ekiple kontrol et; demo dışı hesapları Dashboard'dan sil (cascade). Ölçüm notlarında, randevu notlarında ve sorularda gerçek kişi adı/telefon var mı göz at (`select note from public.health_measurements where note is not null limit 50;` — sonucu **dosyaya kopyalama**, yalnızca "temiz/temizlendi" yaz). Sonucu `docs/guvenlik/test-sonuclari.md`'ye ekle.
  - **Kanıt (2026-11-28):** Bulut SQL Editor sorgusunda demo dışı hesap sayısı 0 çıktı. Ölçüm/randevu notları ve sorular temiz bulundu; sonuç `docs/guvenlik/test-sonuclari.md`'ye kişisel veri kopyalanmadan kaydedildi.
  - **Kabul ölçütleri:** [x] demo dışı hesap 0 · [x] kayıt yazıldı

- [x] **M7.4 — Açık tema: beyaz zemin, bej kart** (2026-11-22, proje yöneticisi kararı)
  - **Dal:** `feature/m7-acik-tema` · **Bağımlı:** — · **Süre:** 1 saat
  - **Amaç:** Krem zemin uygulamayı karanlık gösteriyordu; sayfa zemini beyaz, kart ve alt gezinme görseldeki bej (`#EDE5DA`) olur.
  - **Adımlar:** `lib/app/theme.dart`: `cream` kaldırılır, `surface`/`scaffoldBackgroundColor` beyaz, `paper` `#EDE5DA`; `docs/ui/tasarim-kurallari.md` palet, kontrast ve `ColorScheme` tabloları; `docs/ui/ekran-akislari.md`, `.claude/rules/tasarim.md`, `docs/open-questions.md`.
  - **Kabul ölçütleri:** [x] `theme.dart` dışında renk sabiti yok · [x] kontrast tablosu yeni değerlerle · [x] `flutter test` geçiyor

- [x] **M7.5 — Acil arama (112) butonu** (2026-11-22, proje yöneticisi kararı)
  - **Dal:** `feature/m7-acil-arama` · **Bağımlı:** — · **Süre:** 2 saat
  - **Amaç:** Tehlike işaretleri ekranında ve ana sayfada "112'yi ara" butonu; telefonun arama ekranı numara yazılı açılır, aramayı kullanıcı başlatır. ATDD: [atdd/M7.5.md](atdd/M7.5.md)
  - **Adımlar:** `lib/features/content/domain/emergency.dart`, `lib/features/content/presentation/emergency_call_button.dart`; `DangerSignsScreen` 112 kutusu, `HomeView.emergencyAction`; ana sayfadaki yardım kartının tehlike işaretleri ekranına bağlanması; manifest `tel` sorgusu. Yeni paket yok.
  - **Kabul ölçütleri:** [x] buton iki ekranda · [x] `tel:112` açılır, `CALL_PHONE` yok · [x] açılamazsa mesaj · [x] yardım kartı tehlike ekranını açar

- [-] **M7.6 — Arayüz güzelleştirme (sayfa sayfa)** (2026-11-24, proje yöneticisi kararı)
  - **Dal:** `feature/m7-arayuz-<ekran-grubu>` (ilk: `feature/m7-arayuz-ana-sayfa`) · **Bağımlı:** — · **Süre:** ekran grubu başına 2–3 saat
  - **Amaç:** Ekranlar cansız ve tek tonlu görünüyordu. Her bölüme kendi pastel rengi, ikon rozeti, koyu başlık tonu ve daha çok boşluk verilir; davranış değişmez. Sıra: ana sayfa, haftalık içerik, gebelik bilgileri, randevular, rapor, takip, diğerleri. Devir notu: [devir-frontend.md](devir-frontend.md)
  - **Adımlar:** `lib/app/theme.dart` (`deep`, `butter`, açık `paper`), `lib/core/widgets/icon_badge.dart`, ekranlar; `docs/ui/tasarim-kurallari.md` palet tabloları.
  - **Karar (2026-11-28):** `v1.0.0` yayımlandıktan sonra sürüm kapsamı donduruldu. Davranışı değiştirmeyen kapsamlı görsel iyileştirme sonraki sürüme ertelendi; bu teslimin parçası değildir.
  - **Kabul ölçütleri:** [-] sonraki sürüme ertelendi (v1.0.0 kapsam dışı)

- [x] **M7.7 — CI'sız birleştirme kuralı** (2026-11-24, proje yöneticisi kararı)
  - **Dal:** `chore/m7-ci-odeme-kurali` · **Bağımlı:** — · **Süre:** 15 dk
  - **Amaç:** GitHub Actions ödeme sorunu yüzünden hiç başlamıyor; çakışmasız PR'lar yerel doğrulamayla birleşebilsin.
  - **Adımlar:** `.claude/CLAUDE.md` kural 1 ve Ortam bölümü.
  - **Kabul ölçütleri:** [x] kural yazıldı

- [x] **M7.8 — Arayüz güzelleştirme devamı** (2026-11-29, proje yöneticisi kararı)
  - **Dal:** `feature/m7-arayuz-<ekran-grubu>` · **Bağımlı:** — · **Süre:** ekran grubu başına 1–2 saat
  - **Amaç:** M7.6'nın kalan ekranları: rapor, takip, belirti, hastane çantası, tehlike işaretleri, takvim, profil, giriş/kayıt/rıza (hepsi bitti). Davranış ve metin değişmez.
  - **Kabul ölçütleri:** [x] rapor · [x] takip · [x] belirti · [x] çanta · [x] tehlike · [x] takvim · [x] profil · [x] giriş

- [x] **M7.9 — Araçlar: kasılma zamanlayıcı, tekme sayacı, nefes egzersizi** (2026-11-29, proje yöneticisi kararı)
  - **Dal:** `feature/m7-yeni-ozellikler` · **Bağımlı:** — · **Süre:** 3 saat
  - **Amaç:** Uygulamayı zenginleştiren üç yerel araç; veri kaydedilmez, yorumlanmaz. ATDD: [atdd/M7.9.md](atdd/M7.9.md)
  - **Adımlar:** `lib/features/tools/` (domain, view, screen), rotalar `/ana-sayfa/araclar[/kasilma|tekme|nefes]`, ana sayfada "Araçlar" kartı. Yeni paket, tablo ve migration yok.
  - **Kabul ölçütleri:** [x] araçlar listesi · [x] kasılma · [x] tekme · [x] nefes · [x] uyarı notları · [x] 1.3 ölçekte taşma yok

- [x] **M7.10 — Yerel araçlar: yakınımı ara, doğum planı, su, rutin, bebek isimleri** (2026-11-29, proje yöneticisi kararı)
  - **Dal:** `feature/m7-yerel-ozellikler` · **Bağımlı:** M7.9 · **Süre:** 4 saat
  - **Amaç:** Supabase'e dokunmadan, cihazda tutulan beş araç. ATDD: [atdd/M7.10.md](atdd/M7.10.md)
  - **Adımlar:** `lib/core/storage/local_store.dart` (dosya deposu, `path_provider` ile; **yeni paket yok**), `lib/features/tools/` altında modeller, sağlayıcılar, beş ekran; ana sayfada yakın kişiyi arama butonu; `docs/security-and-privacy.md §9.1`.
  - **Kabul ölçütleri:** [x] yakın kişi kaydı ve arama · [x] doğum planı · [x] su · [x] rutin · [x] isimler · [x] kullanıcıya özel anahtar · [x] depo yazılamazsa çökmez

- [x] **M7.11 — Kasılma ve tekme geçmişi saklama; Health Connect prototipinin alınması** (2026-11-29, proje yöneticisi kararı)
  - **Dal:** `feature/m7-health-connect` · **Bağımlı:** M7.10 · **Süre:** 2 saat
  - **Amaç:** Kasılma geçmişi ve bugünkü tekme sayısı cihazda saklanır. Büşra Tıraş'ın `feat/health-connect-prototype` dalı (kilo okuma, varsayılan sahte kaynak) birleştirme için alınır; **BT7.H1–H5 hâlâ Büşra Tıraş'ın**, gerçek telefonda deneme yapılmadı.
  - **Adımlar:** `contraction_timer.dart` ve `kick_counter.dart` JSON, `tools_providers.dart`, ekranlar; prototip dalı merge edildi (`health` 13.3.2 paketi, Android izin ve `minSdk` 26).
  - **Kabul ölçütleri:** [x] kasılma geçmişi kalır · [x] tekme sayısı ertesi gün sıfırlanır · [x] prototip derleniyor ve testleri geçiyor · [ ] gerçek telefonda Health Connect (BT7.H5)


- [x] **M7.12 — Sunum dosyaları ve devir notlarının kaydı** (2026-11-29, proje yöneticisi kararı)
  - **Dal:** `docs/m7-sunum-devir` · **Bağımlı:** — · **Süre:** 15 dk
  - **Amaç:** Takipsiz kalan final sunumu (kaynak, HTML, okuma metni), eski sunum PDF'leri ve devir notları depoya alınır. `.vscode/` alınmaz.
  - **Kabul ölçütleri:** [x] `docs/sunum/final` ve `arsiv` · [x] devir notları · [x] şifre/anahtar yok
- [x] **M7.K — Final kontrolü**
  - **Dal:** `chore/m7k-kontrol` · **Bağımlı:** M7.1, M7.2, M7.3 · **Süre:** 1 saat
  - **Adımlar:** Planında açık görev başlığı kalmadı; günlüğe proje özeti.
  - **Kanıt (2026-11-28):** M7.2 ve M7.3 tamamlandı; M7.6 v1.0.0 kapsamı dışına ertelendi.
  - **Kabul ölçütleri:** [x] plan kapandı
