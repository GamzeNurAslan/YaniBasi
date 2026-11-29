# Güvenlik ve Gizlilik

- **Durum:** Accepted (2026-10-18; ekip ilk toplantıda itiraz ederse güncellenir)
- **Tarih:** 2026-10-17
- **İlgili:** [ADR-004](adr/ADR-004-security-and-rls.md), [data-model.md](data-model.md), [testing-strategy.md](testing-strategy.md)

> Bu belge teknik bir değerlendirmedir, **hukuki görüş değildir**. "⚖️ Hukuk değerlendirmesi gerekli" ile işaretlenen konular yetkin bir kişi tarafından ayrıca incelenmelidir.

---

## 1. Kapsam ve tehdit modeli

Uygulama gebelik tarihleri, tansiyon/kilo/kan şekeri ölçümleri ve doktor randevusu notları gibi **sağlık verileri** işler. KVKK md. 6/1 sağlık verisini özel nitelikli kişisel veri sayar.

| Tehdit | Örnek | Ana savunma |
|---|---|---|
| Başka kullanıcının verisini okuma/değiştirme | B, A'nın ölçüm `id` değerini bilerek `select`/`update` gönderir | RLS (§3) |
| Sahipliği değiştirme | A, kendi kaydında `user_id = B` yapar | `UPDATE ... WITH CHECK` (§3) |
| Dolaylı ilişki | A, kendi ölçümünü B'nin `pregnancy_id` değerine bağlar | Bileşik FK (§5) |
| Oturumsuz erişim | Publishable key ile doğrudan REST çağrısı | `anon` rolüne GRANT yok + `to authenticated` politikaları (§4) |
| Ayrıcalıklı anahtar sızıntısı | `service_role`/secret key APK'ya gömülür | Anahtar asla istemcide bulunmaz (§2) |
| Önceki kullanıcının verisinin ekranda kalması | Çıkış sonrası ikinci kullanıcı önbellekteki veriyi görür | Oturuma bağlı state temizliği (§6.4) |
| Kilit ekranında hassas veri | Bildirim metninde doktor adı ve not | Bildirim metni nötr (§6.5) |
| Log ve hata mesajı sızıntısı | Ölçüm değeri veya token konsola yazılır | Log kuralları (§12) |

---

## 2. Anahtarlar ve istemci yapılandırması

| Anahtar | Nerede bulunabilir | Not |
|---|---|---|
| Publishable key (`sb_publishable_...`) | Mobil uygulama | Supabase belgelerine göre çevrimiçi ortamda açık olması güvenlidir. APK'dan çıkarılabileceği varsayılmalıdır. Koruma RLS'den gelir. |
| Legacy `anon` key | Kullanılmamalı | Supabase, `anon` ve `service_role` anahtarlarını **2026 sonuna kadar** kullanımdan kaldırıyor. Proje hâlâ legacy anahtar kullanıyorsa publishable key'e geçilmeli. Mevcut kod `publishableKey` parametresini kullanıyor, ama Dashboard'daki gerçek anahtar türü doğrulanmalı (Q2). |
| Secret key (`sb_secret_...`) / legacy `service_role` | **Yalnızca** sunucu ortamı (ileride Edge Function ortam değişkeni) | RLS'yi atlar. APK'ya, repoya, `.env.*.json` dosyalarına, CI loglarına konmaz. |

- `--dart-define` ile verilen değerler **gizli değildir**, derlenmiş uygulamada okunabilir. Bu mekanizma yalnızca değerleri kaynak koddan ayırmak için kullanılır.
- Sızıntı durumunda dosyayı silmek yetmez. Anahtar Dashboard'da **döndürülmeli** (rotate) ve git geçmişindeki sızıntı kayıt altına alınmalıdır.
- `.gitignore`, `.env`, `.env.*` ve `env.json` dosyalarını hariç tutar; yalnızca örnek dosya `.env.example.json` commit'lenir. Yerel değerler `.env.local.json`, bulut demo değerleri `.env.demo.json` dosyasındadır.

---

## 3. Tablo bazında RLS

**Ortak kalıp** (bütün kullanıcı tabloları için): RLS açık, her işlem için **ayrı** politika, `to authenticated`, `(select auth.uid())` kullanımı. Supabase belgelerine göre bu kullanım sonucu ifade başına önbelleğe alır.

```sql
-- Örnek: pregnancies (açıklama amaçlıdır, henüz uygulanmadı)
alter table public.pregnancies enable row level security;

create policy pregnancies_select_own on public.pregnancies
  for select to authenticated using ((select auth.uid()) = user_id);

create policy pregnancies_insert_own on public.pregnancies
  for insert to authenticated with check ((select auth.uid()) = user_id);

create policy pregnancies_update_own on public.pregnancies
  for update to authenticated
  using ((select auth.uid()) = user_id)          -- hangi satırlar güncellenebilir
  with check ((select auth.uid()) = user_id);    -- güncellenmiş satır hâlâ bana mı ait
```

`UPDATE` politikasındaki `with check` ifadesi, kullanıcının `user_id` alanını başka birine aktarmasını engeller. `for all` kullanılmaz.

### 3.1 İşlem matrisi

| Tablo | SELECT | INSERT | UPDATE | DELETE | Not |
|---|---|---|---|---|---|
| `profiles` | Kendi (`id = uid`) | **Yok**: trigger oluşturur | Kendi; yalnızca `display_name`, `health_data_consent_at`, `consent_version` kolonları (kolon düzeyinde GRANT) | **Yok**: hesap silmede cascade | `id` ve `created_at` istemciden değiştirilemez |
| `pregnancies` | Kendi | Kendi | Kendi | **Yok (MVP)** | Gebelik silme arayüzde yok; yanlışlıkla cascade önlenir |
| `health_measurements` | Kendi | Kendi + bileşik FK | Kendi + bileşik FK | Kendi | |
| `appointments` | Kendi | Kendi + bileşik FK | Kendi | Kendi | Sorular cascade ile silinir |
| `appointment_questions` | Kendi | Kendi + bileşik FK | Kendi | Kendi | |
| `checklist_progress` | Kendi | Kendi + bileşik FK | **Yok** (işaret = insert/delete) | Kendi | |
| İçerik | — | — | — | — | DB'de değil, uygulama varlığı |

`anon` rolü hiçbir tabloda yetkiye sahip değildir.

### 3.2 Her tablo için cevaplar (brif §18.2)

| Soru | Cevap (bütün kullanıcı tabloları) |
|---|---|
| Verinin sahibi kim? | `user_id` (veya `profiles.id`) = `auth.users.id` |
| Hangi kayıtları okuyabilir? | Yalnızca `user_id = auth.uid()` olanları |
| Ekleyebilir? | `user_id` kendisi olmak ve üst kayıt kendisine ait olmak koşuluyla |
| Güncelleyebilir? | Kendi satırını; sonuç satır da kendisine ait olmalı |
| Silebilir? | Matristeki tablolarda kendi satırını |
| İlişkili tablolarda yetkisiz erişim? | Bileşik FK + her alt tabloda kendi `user_id` politikası (§5) |
| Anonim istek? | GRANT yok ve politika `to authenticated` olduğu için ilgili tablolar `anon` için yetki hatası verir |

### 3.3 Fonksiyonlar ve görünümler

- `handle_new_user` ve `set_updated_at` trigger fonksiyonları `security definer` olacaksa `set search_path = ''` kullanmalı, tablo adlarını şema ile birlikte yazmalı (`public.profiles`) ve `revoke execute ... from public, anon, authenticated` uygulamalıdır. Supabase belgeleri, `security definer` fonksiyonların açık şemada oluşturulmasına karşı uyarıyor. Mümkünse ayrı bir `private` şema kullanılmalıdır.
- MVP'de görünüm (view) planlanmıyor. Görünüm eklenirse `with (security_invoker = true)` zorunludur, aksi hâlde görünüm RLS'yi atlar.
- RLS politikalarında yardımcı fonksiyon veya özyinelemeli politika yoktur. Partner paylaşımı eklenirse bu durum değişir ([data-model.md §7](data-model.md#7-mvp-dışı-tablolar-ileride-gerekirse)).

---

## 4. Yetkiler (GRANT) ve RLS

Supabase, mevcut projelerde **30 Ekim 2026**'dan itibaren yeni tablolara `anon`/`authenticated` için otomatik yetki vermeyi bırakıyor (bkz. [data-model.md §1.2](data-model.md#12-zaman-açısından-kritik-platform-değişikliği)). Bu yüzden her migration şunları içermelidir:

```sql
revoke all on public.health_measurements from anon;
grant select, insert, update, delete on public.health_measurements to authenticated;
-- profiles için kolon düzeyinde:
grant select on public.profiles to authenticated;
grant update (display_name, health_data_consent_at, consent_version) on public.profiles to authenticated;
```

GRANT, rolün tabloya erişip erişemeyeceğini belirler. RLS ise hangi satırlara erişebileceğini belirler. İkisi birlikte gereklidir. Mevcut tablolarda `anon` rolünün yetkisi olup olmadığı incelemede ilk kontrol edilecek konudur ([data-model.md §2.2](data-model.md#22-salt-okunur-katalog-sorguları-sql-editor)).

---

## 5. Dolaylı erişim ve bileşik yabancı anahtarlar

**Sorun:** PostgreSQL, FK kontrollerini RLS'den bağımsız yapar. Yalnızca `pregnancy_id references pregnancies(id)` tanımlanırsa ve A, B'nin gebelik `id` değerini öğrenirse, A kendi `user_id` değeriyle B'nin gebeliğine bağlı bir ölçüm ekleyebilir. A bu kaydı ekleyebilir, ama B'nin verisini okuyamaz. Veri bütünlüğü bozulur ve B'nin ekranında yabancı kayıt görünebilir.

**Çözüm:** Üst tabloda `unique (id, user_id)`, alt tabloda `foreign key (pregnancy_id, user_id) references pregnancies(id, user_id)` tanımlanır. Bu durumda alt kaydın sahibi üst kaydın sahibiyle aynı olmak zorundadır. Bu kural, `insert` politikasında `exists (select 1 from pregnancies ...)` alt sorgusu yazmaktan daha basit ve daha hızlıdır. UUID tahmin edilemez olsa da güvenlik buna dayandırılmaz.

---

## 6. Auth ve oturum

### 6.1 Yöntem

E-posta + şifre (Supabase Auth). Sosyal giriş, telefon/SMS ve sihirli bağlantı MVP dışındadır.

### 6.2 E-posta doğrulama ve şifre sıfırlama: önemli kısıt

Supabase'in **varsayılan SMTP servisi yalnızca proje ekibine (organizasyon üyelerine) kayıtlı adreslere** e-posta gönderir ve **saatte 2 e-posta** ile sınırlıdır. Supabase bu servisi üretim için önermez. Görev dağılımı 1. haftada e-posta doğrulama ve şifre sıfırlamayı planlıyor; bu kısıtla geliştirme ve demo sırasında test kullanıcılarına e-posta gitmeyecektir.

Seçenekler ([open-questions.md](open-questions.md) Q4):

| Seçenek | Artı | Eksi |
|---|---|---|
| A. Yerel ve dev ortamda "Confirm email" kapalı, demo projesinde açık + özel SMTP | Geliştirme hızlı | Özel SMTP sağlayıcısı kurulumu ve hesabı gerekir; e-posta adresleri üçüncü tarafa gider |
| B. Her ortamda doğrulama kapalı, şifre sıfırlama MVP dışı | En basit | Gerçek kullanıcıya açılacak bir sürüm için yetersiz |
| C. Yerel Supabase'in e-posta yakalayıcısı ile test (CLI yerel yığını gelen e-postaları web arayüzünde gösterir) | E-posta akışı yerelde uçtan uca test edilebilir | Bulut demosunda yine SMTP sorunu var |

**Karar (Q4, 2026-10-18): B'nin değiştirilmiş hâli + C.** Her ortamda e-posta doğrulaması kapalı; şifre sıfırlama MVP'de, **kodla**; yerelde e-posta yakalayıcıyla test; bulutta ekip üyeleri Supabase organizasyonuna eklenir (varsayılan SMTP yalnızca onlara gönderir). Özel SMTP yok. Aşağıdaki not ilk öneridir ve kod yöntemi seçilmiştir: Şifre sıfırlamada derin bağlantı yerine e-postayla gelen kod ile `verifyOTP(type: OtpType.recovery)` kullanılabilir; Dart referansı `recovery` türünü destekliyor. Bu yöntem Android `intent-filter` ve iOS URL şeması kurulumunu gereksiz kılar. Kodun e-posta şablonunda nasıl gösterileceği ve uzunluğu Supabase Auth şablon belgelerinden **doğrulanmalı**; bu çalışmada doğrulanmadı. Derin bağlantı seçilirse benzersiz bir şema gerekir ve `com.example` kimliği değiştirilmelidir ([architecture.md](architecture.md) B7).

### 6.3 Oturum saklama

`supabase_flutter` oturumu varsayılan olarak cihazda kalıcı tutar; PKCE doğrulayıcısı varsayılan olarak `shared_preferences` içinde saklanır. Android'de bu depolama uygulamaya özeldir ama şifrelenmiş değildir. MVP için kabul edilebilir bir risk olarak kaydedildi; root'lu cihaz tehdidi kapsam dışıdır.

### 6.4 Çıkış ve kullanıcı değişimi

1. Kullanıcıya özel bütün Riverpod sağlayıcıları `currentUserIdProvider` değerini izler. Kullanıcı değiştiğinde otomatik olarak yeniden oluşturulur ve önbellekteki önceki veri atılır.
2. `signOut` sonrası router `redirect` ile `/giris` sayfasına geçilir ve gezinme yığını temizlenir.
3. Cihazda zamanlanmış **bütün randevu bildirimleri iptal edilir**, çünkü önceki kullanıcıya aittirler.
4. Test: A çıkış yapar, B giriş yapar; B hiçbir ekranda A'nın verisini görmemelidir. Bu test hem widget testi hem uçtan uca test olarak yazılır ([testing-strategy.md](testing-strategy.md) E8).

### 6.5 Bildirim içeriği

Bildirim metni yalnızca **"Yaklaşan randevunuz var: 14:00"** gibi nötr bilgi içerir. Doktor adı, not ve soru metni kilit ekranında gösterilmez.

**Günlük hatırlatma metinleri (YT10):** başlık `Yanıbaşı`; gövde su için "Su içme hatırlatman", vitamin için "Günlük hatırlatman var". "Vitamin", "gebelik", ilaç adı ya da miktar kilit ekranında görünmez. Ayarlar (saatler, sessiz saatler) ve "Bugün aldım" kaydı yalnızca telefonda, kullanıcıya özel anahtarla tutulur; sunucuya gitmez. Çıkışta bütün bildirimler iptal edilir; günlük hatırlatma kimlikleri ayrılmış aralıktadır (900000–900099) ve randevu hatırlatmalarını silmez.

---

## 7. Storage (MVP dışı)

MVP'de dosya yükleme yok, bu yüzden bucket da oluşturulmaz. İleride fotoğraf veya belge eklenirse:

- Bucket **özel** olur. Herkese açık bucket'taki dosyalar URL'yi bilen herkese açıktır.
- Dosya yolu `{auth.uid()}/{uuid}.jpg` biçiminde olur. `storage.objects` politikaları ilk klasör adını JWT `sub` değeriyle karşılaştırır: `(storage.foldername(name))[1] = (select auth.jwt()->>'sub')`.
- Yükleme için `INSERT`, üzerine yazma için ayrıca `SELECT` ve `UPDATE` politikası gerekir.
- Erişim imzalı URL ile, kısa süreli olarak verilir.
- Dosya adında kişisel bilgi bulunmaz.
- Hesap silindiğinde dosyalar cascade ile **silinmez**. Silme akışı dosyaları ayrıca temizlemelidir.

---

## 8. Hesap silme ve veri saklama

| Konu | Öneri | Sınıf |
|---|---|---|
| Kayıtları tek tek düzeltme/silme (ölçüm, randevu, soru, checklist) | Arayüzde var | MVP |
| Gebelik kaydını sonlandırma | `status = completed/ended` | MVP |
| Hesabın tamamını silme | Edge Function `delete-account`: çağıranın JWT'sini doğrular, secret key ile `auth.admin.deleteUser(uid)` çağırır, veritabanında cascade çalışır. Secret key yalnızca fonksiyonun ortam değişkenindedir. | **Sonraki sürüm** (Q6) |
| MVP'de silme talebi | Talep geldiğinde Dashboard üzerinden kullanıcı silinir; cascade bütün veriyi temizler. Süreç README'de yazılı olur. | MVP (manuel süreç) |
| Yedekler | Ücretsiz planda otomatik yedek **yok**. Silinen veri geri gelmez. Demo verisi `seed.sql` ile yeniden üretilebilir olmalıdır. | Bilgi |
| Saklama süresi | ⚖️ Gerçek kullanıcıya açılırsa belirlenmeli | Open |
| Veri dışa aktarma (PDF) | Cihazda üretilir, sunucuya yüklenmez; paylaşım kullanıcı tarafından başlatılır | Q7 |
| Google Play hesap silme politikası | Play'de yayınlanan ve hesap oluşturmaya izin veren uygulamalar uygulama içi **ve** web üzerinden silme yolu sunmak zorunda | Yalnızca Play yayını olursa geçerli |

---

## 9. Üçüncü taraf servisler

| Servis | Gördüğü veri | MVP |
|---|---|---|
| Supabase (barındırma) | Bütün uygulama verisi, e-posta | Evet. ⚖️ Sunucu bölgesi yurt dışındaysa KVKK md. 9 kapsamında değerlendirilmeli (§10). |
| Özel SMTP sağlayıcısı | E-posta adresleri | Seçenek A seçilirse |
| Firebase (FCM), Google Maps | Cihaz token'ı, konum | Hayır ([ADR-007](adr/ADR-007-external-integrations.md)) |
| Analitik, hata izleme (Crashlytics, Sentry vb.) | Cihaz bilgisi, olası hata içeriği | **Hayır**. Sağlık verisinin sızma riski ve ek aydınlatma yükü getirir. |
| AI servisleri | — | Hayır |

---

## 9.1 Cihazda tutulan araç verileri (M7.9, M7.10, M7.11)

Araçlar bölümündeki veriler (yakın kişi adı ve telefonu, doğum planı, su sayacı, günlük rutin maddeleri, bebek isimleri) **Supabase'e gitmez**; uygulama belgeleri klasöründeki `yanibasi_local.json` dosyasında, anahtarı `<kullanıcı kimliği>/<ad>` olan kayıtlar olarak tutulur (`lib/core/storage/local_store.dart`).

- Başka bir hesapla girişte başka anahtar okunur; ama çıkış yapmak dosyayı **silmez**. Paylaşılan cihaz için sonraki iş: çıkışta ve rıza geri alınınca bu kayıtları silmek.
- Dosya şifrelenmez; Android'in uygulama özel klasöründedir, uygulama verisini silince kaybolur.
- Değerler loglanmaz; yakın kişinin telefonu yalnızca `tel:` bağlantısıyla arama ekranına gider.
- Kasılma geçmişi (başlangıç ve süre) ve bugünkü tekme sayısı da aynı dosyada tutulur (M7.11); "Sıfırla" siler, tekme sayısı ertesi gün geçersizdir.

## 9.2 Health Connect (BT7.H1–H4, Q17)

- **Yalnızca okuma**, beş izin: `READ_WEIGHT`, `READ_BLOOD_PRESSURE`, `READ_BLOOD_GLUCOSE`, `READ_HEART_RATE`, `READ_RESTING_HEART_RATE`. Yazma, geçmiş ve arka plan izni istenmez (`health_permissions_test.dart`).
- Okuma yalnızca kullanıcı "Kayıtları oku"ya basınca; kaydedilenler yalnızca seçtikleri. Okunan değerler bellekte durur, cihaza yazılmaz ve loglanmaz.
- Seçilenler mevcut RLS'li `health_measurements` tablosuna `source = 'health_connect'` ve kayıt kimliğiyle yazılır. Tekrar kısıtı kullanıcı başınadır; başka kullanıcının aynı kimlikli kaydı çakışma üretmez, varlığı sızmaz (`045-health-measurements-source.test.sql`).
- Rıza metni v2 (`2026-12-v2`) Health Connect'i, okunan dört türü ve iznin geri alınma yolunu söyler. Gizlilik ekranı `/gizlilik/health-connect` oturumsuz açılır, kişisel veri göstermez.

## 10. KVKK ve hukuki değerlendirme gerektiren konular

Aşağıdaki maddeler 6698 sayılı Kanun'un 7499 sayılı Kanunla değiştirilmiş güncel metnine dayanır. Metin mevzuat.gov.tr'den indirildi; 7499 sayılı Kanun'un KVKK değişiklikleri 01.06.2024'te yürürlüğe girdi.

| Konu | Mevzuat bulgusu | Teknik öneri | Hukuk |
|---|---|---|---|
| Sağlık verisinin niteliği | md. 6/1: sağlık verisi özel niteliklidir | Veri minimizasyonu ([data-model.md §3](data-model.md#3-tasarım-ilkeleri-önerilen-şema)) | — |
| İşleme şartı | md. 6/3: işlenmesi yasaktır, ancak (a) açık rıza, (b) kanunlarda açıkça öngörülme, (e) sır saklama yükümlülüğü altındaki kişiler veya yetkili kurumlarca tedavi/bakım gibi hallerde işlenebilir | Bir öğrenci uygulamasında (e) bendi büyük olasılıkla uygulanmaz, bu yüzden **açık rıza** esas alınmalı. Sağlık verisi girilmeden önce ayrı bir rıza ekranı gösterilir; rıza anı ve metin sürümü `profiles` tablosuna kaydedilir. Rıza yoksa ölçüm ve randevu özellikleri kapalı kalır. | ⚖️ Hukuki dayanağın doğruluğu |
| Açık rızanın niteliği | md. 3/1-a: *"Belirli bir konuya ilişkin, bilgilendirilmeye dayanan ve özgür iradeyle açıklanan rıza"* | Rıza kullanım koşullarıyla birleştirilmez, önceden işaretli kutu kullanılmaz, rıza geri alınabilir | ⚖️ Metin |
| Yeterli önlemler | md. 6/4: Kurul'un belirlediği yeterli önlemler şarttır | Bu çalışmada Kurul kararı **incelenmedi** | ⚖️ |
| Aydınlatma | md. 10: veri sorumlusunun kimliği, amaç, aktarılan kişiler, toplama yöntemi ve hukuki sebep, haklar | Kayıt ekranından erişilebilen bir aydınlatma metni | ⚖️ Veri sorumlusu kim: ekip mi, üniversite mi? (Q5) |
| İlgili kişi hakları | md. 11: bilgi talep, düzeltme, silme… | Düzeltme ve silme arayüzde var; hesap silme manuel (§8) | ⚖️ Başvuru usulü |
| Yurt dışına aktarım | md. 9: yeterlilik kararı veya uygun güvenceler (standart sözleşme vb.) | Supabase proje bölgesi belgelenmeli | ⚖️ Gerekli güvence türü |
| Veri güvenliği | md. 12: hukuka aykırı işleme ve erişimi önlemek için teknik ve idari tedbirler | RLS, minimum veri, log kuralları, anahtar yönetimi | — |
| VERBİS kaydı | Bu çalışmada araştırılmadı | — | ⚖️ |

**Pratik öneri:** Ders kapsamındaki geliştirme ve demo yalnızca **sentetik verilerle** yapılmalı. Uygulama, yukarıdaki ⚖️ konular değerlendirilmeden gerçek gebelere dağıtılmamalı. Uygulama içinde "Bu bir öğrenci projesidir, gerçek sağlık verinizi girmeyin" uyarısının gösterilmesi değerlendirilebilir (Q5).

**Karar notu (Q5, 2026-10-18):** Uygulama gerçek kullanıcılara açılmayacak; geliştirme, test ve demo yalnızca sentetik verilerle yapılır. Kayıt ve rıza ekranlarında *"Bu bir öğrenci projesidir. Gerçek sağlık bilgilerini girme."* uyarısı gösterilir. Açık rıza ekranı (`consent_version = '2026-10-v1'`) mimarinin nasıl çalışacağını göstermek için **demo amaçlı** kalır. Gerçek kişisel veri işlenmediği için yukarıdaki ⚖️ maddeler bu proje kapsamında hukuk değerlendirmesi gerektirmez; uygulama gerçek kullanıcıya açılmak istenirse bu maddelerin tamamı yeniden ele alınmalıdır. Demo veritabanında gerçek veri bulunmadığı M7.3 görevinde doğrulanır.

---

## 11. Geliştirme, test ve demo verisinin ayrılması

- RLS ve entegrasyon testleri **yerel Supabase**'e (Docker) karşı çalışır. Bulut projesine test verisi yazılmaz.
- Testler bulut URL'si ile başlatılırsa çalışmayı reddeder: test yardımcı kodu `SUPABASE_URL` değerinin `127.0.0.1`, `localhost` veya `10.0.2.2` (emülatör) olduğunu doğrular ([testing-strategy.md §7](testing-strategy.md#7-test-verisi-ve-ortam-ayrımı)).
- `supabase/seed.sql` yalnızca sentetik kullanıcı ve kayıt içerir (örn. `ayse.demo@example.com`). Gerçek kişi adı veya sağlık verisi kullanılmaz.
- Bulut demo projesindeki bütün hesaplar ekip tarafından oluşturulmuş demo hesaplarıdır.

---

## 12. Hata mesajları ve loglar

- Kullanıcıya gösterilen hatalar teknik ayrıntı içermez ([architecture.md §2.4](architecture.md#24-hata-yönetimi)).
- `print`/`debugPrint`/`log` ile ölçüm değeri, not, soru metni, tarih, e-posta, JWT veya oturum nesnesi yazılmaz. Kod incelemesinde kontrol edilir; Meyrem'in hafta 3 görevinde de yer alıyor.
- `Supabase.initialize(debug: …)` varsayılan olarak yalnızca debug modda log yazar. Release derlemede açılmaz.

---

## 13. İki kullanıcılı RLS test senaryoları

Kullanıcılar: **A** (`a@test.local`), **B** (`b@test.local`), **anon** (oturumsuz). Her senaryo pgTAP ile veritabanında **ve** seçilenler Dart entegrasyon testinde çalıştırılır ([testing-strategy.md §4](testing-strategy.md#4-veritabanı-ve-rls-testleri-pgtap)).

| ID | Senaryo | Tablolar | Beklenen |
|---|---|---|---|
| R1 | A kendi kayıtlarını listeler | Tümü | Yalnızca A'nın satırları döner |
| R2 | B, A'nın kaydını `id` ile okur | Tümü | 0 satır |
| R3 | B, A'nın kaydını günceller | `profiles`, `pregnancies`, `health_measurements`, `appointments`, `appointment_questions` | 0 satır etkilenir, A'nın verisi değişmez |
| R4 | B, A'nın kaydını siler | `health_measurements`, `appointments`, `appointment_questions`, `checklist_progress` | 0 satır etkilenir |
| R5 | A, `user_id = B` ile kayıt ekler | Tüm `user_id` tabloları | RLS ihlali hatası |
| R6 | A, kendi kaydının `user_id` değerini B yapar | Tüm `user_id` tabloları | RLS ihlali (`with check`) |
| R7 | A, kendi ölçümünü B'nin `pregnancy_id` değerine bağlar | `health_measurements`, `appointments`, `checklist_progress` | FK ihlali |
| R8 | A, B'nin randevusuna soru ekler | `appointment_questions` | FK ihlali |
| R9 | anon herhangi bir tabloyu okur/yazar | Tümü | Yetki hatası (GRANT yok) |
| R10 | A, profil `id` değerini değiştirir | `profiles` | Yetki hatası (kolon GRANT'ı yok) |
| R11 | A, profil ekler veya siler | `profiles` | Yetki hatası |
| R12 | A, ikinci aktif gebelik ekler | `pregnancies` | Unique ihlali |
| R13 | A, gebelik siler | `pregnancies` | Yetki hatası (MVP) |
| R14 | Bütün public tablolarda RLS açık | Tümü | `tests.rls_enabled('public')` geçer |
| R15 | Hesap silinince bütün alt kayıtlar silinir | Tümü | Kalan satır 0 |
| R16 | A çıkış yapar, B giriş yapar (uygulama) | — | B ekranlarında A'nın verisi yok, A'nın bildirimleri iptal edilmiş |

---

## 14. Kaynaklar

| Başlık | URL | Kontrol | Desteklediği karar | Sınırlama |
|---|---|---|---|---|
| Supabase: Understanding API keys | https://supabase.com/docs/guides/api/api-keys | 2026-10-17 | §2: publishable key açık olabilir, secret key asla; legacy anahtarlar 2026 sonunda kaldırılıyor | — |
| Supabase: Row Level Security | https://supabase.com/docs/guides/database/postgres/row-level-security | 2026-10-17 | §3 politika kalıpları, `with check`, `security definer` ve `search_path`, görünümler ve `security_invoker` | Sayfa, Dashboard'da RLS'nin varsayılan açık olduğunu **söylemiyor** |
| Supabase: Securing your API | https://supabase.com/docs/guides/api/securing-your-api | 2026-10-17 | §4 GRANT'ların açıkça verilmesi | — |
| Supabase Discussion #45329 | https://github.com/orgs/supabase/discussions/45329 | 2026-10-17 | §4: 30 Ekim 2026 tarihi | — |
| Supabase: Storage access control | https://supabase.com/docs/guides/storage/security/access-control | 2026-10-17 | §7 | İmzalı URL ayrıntısı bu sayfada yok |
| Supabase: Custom SMTP | https://supabase.com/docs/guides/auth/auth-smtp | 2026-10-17 | §6.2: yalnızca ekip adreslerine, saatte 2 e-posta | Limit haber verilmeden değişebilir |
| Supabase Dart: verifyOTP | https://supabase.com/docs/reference/dart/auth-verifyotp | 2026-10-17 | §6.2: `recovery` türü | Kod uzunluğu ve şablon ayrıntısı bu sayfada yok |
| Supabase: Native mobile deep linking (Flutter) | https://supabase.com/docs/guides/auth/native-mobile-deep-linking?platform=flutter | 2026-10-17 | §6.2 derin bağlantı maliyeti | — |
| `Supabase.initialize` API | https://pub.dev/documentation/supabase_flutter/latest/supabase_flutter/Supabase/initialize.html | 2026-10-17 | §6.3 PKCE/`shared_preferences`, §12 `debug` | — |
| Supabase Dart: auth.admin.deleteUser | https://supabase.com/docs/reference/dart/auth-admin-deleteuser | 2026-10-17 | §8: secret/service role gerektirir, yalnızca sunucuda | Sayfa doğrudan açılmadı, arama özetiyle doğrulandı |
| 6698 sayılı KVKK (güncel metin) | https://www.mevzuat.gov.tr/mevzuatmetin/1.5.6698.pdf | 2026-10-17 | §10: md. 3, 6, 9, 10, 11, 12 | PDF yerelde metne çevrilerek okundu; Kurul kararları incelenmedi |
| 7499 sayılı Kanun değişiklikleri özeti (ikincil) | https://cottgroup.com/tr/blog/kvkk-gdpr/item/8-yargi-paketi-kapsaminda-6698-sayili-kisisel-verilerin-korunmasi-kanununda-yapilan-degisiklikler-ve-yansimalari | 2026-10-17 | Yürürlük tarihi 01.06.2024 | İkincil kaynak |
| Google Play: account deletion requirements | https://support.google.com/googleplay/android-developer/answer/13327111 | 2026-10-17 | §8 | Sayfa doğrudan açılmadı, arama özetiyle doğrulandı |
