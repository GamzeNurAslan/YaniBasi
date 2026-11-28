# Veri Modeli

- **Durum:** Accepted (2026-10-18; ekip ilk toplantıda itiraz ederse güncellenir). Mevcut şemayla karşılaştırma G0.4 görevinde yapılır; uymayan tablolar kaldırılır ([Q1](open-questions.md#q1--mevcut-supabase-şeması)).
- **Tarih:** 2026-10-17
- **İlgili:** [ADR-003](adr/ADR-003-data-access-and-data-models.md), [ADR-004](adr/ADR-004-security-and-rls.md), [security-and-privacy.md](security-and-privacy.md)

> **Karar (2026-10-18):** §3 ve sonrası kabul edilen modeldir. Tablolar Büşra Tıraş'ın `*_create_*` migration'larıyla, yetki ve politikalar Meyrem'in `*_rls_*` migration'larıyla oluşturulur. Mevcut bulut şeması G0.4'te dökümlenir; gerçek veri olmadığı için bu modele birebir uymayan tablolar ilk migration'da kaldırılır.

---

## 1. Mevcut Supabase şeması

### 1.1 Durum: incelenemedi

| Kontrol | Sonuç |
|---|---|
| Repoda `supabase/` klasörü, migration, `schema.sql`, seed | **Yok** |
| Supabase CLI (`supabase`), `psql` | Bu makinede kurulu değil |
| Proje URL'si / kimlik bilgisi / Dashboard erişimi | Bu çalışmada yok |
| Brifteki bilgi | *"Supabase projesi ve tablolar oluşturulmuş… bu brifi hazırlayan kişi mevcut şemayı… henüz incelemedi. Gamze bu alandaki mevcut çalışmanın sorumlusudur."* (`docs/arsiv/mimari-brif.md` §1.2) |
| README | *"Supabase bağlantısı ve temel profil altyapısı hazırlanmıştır."* Kodda profil işlevi yok; bu ifade veritabanını kastediyor olabilir. |

Bu nedenle tablo adları, alanlar, RLS durumu, trigger'lar ve migration geçmişi **bilinmiyor**. Aşağıdaki inceleme tablosu bu yüzden boş bırakılmıştır. Uydurulmuş bir içerik yoktur.

| Tablo | Mevcut amaç | Güçlü yönler | Eksikler | Güvenlik durumu | Önerilen işlem |
|---|---|---|---|---|---|
| *(bilinmiyor)* | — | — | — | — | **Ek bilgi gerekli**: §2'deki inceleme yapılmalı |

### 1.2 Zaman açısından kritik platform değişikliği

Supabase, `public` şemasında yeni oluşturulan tablolara `anon` ve `authenticated` rollerine verilen otomatik `SELECT/INSERT/UPDATE/DELETE` yetkilerini kaldırıyor. Takvim şöyle: yeni projelerde 30 Mayıs 2026'dan itibaren varsayılan, **mevcut projelerde 30 Ekim 2026'dan itibaren** geçerli. Mevcut tablolar etkilenmiyor. Bu tarihten sonra oluşturulan tablolar ise açık bir `GRANT` verilmeden Data API üzerinden görünmüyor. Sonuç olarak:

- Mevcut tablolar büyük olasılıkla `anon` rolü için de tam yetkiye sahip. RLS kapalı bir tablo varsa, publishable key'e sahip **herkes** o tabloyu okuyup yazabilir. İncelemede ilk bakılacak nokta budur.
- Yeni migration'lar her tablo için açık `grant ... to authenticated` içermelidir. `anon` rolüne yetki verilmemelidir ([security-and-privacy.md §4](security-and-privacy.md#4-yetkiler-grant-ve-rls)).

---

## 2. Erişim sağlandığında yapılacak inceleme

**Sorumlu:** Brife göre mevcut şemanın sahibi Gamze. Kontroller Meyrem (RLS) ve Büşra Tıraş (veri işlemleri) ile birlikte yapılmalı. Görev ataması değildir; görev dağılımındaki sorumluluklardan çıkarılmıştır.

### 2.1 Salt okunur anlık görüntü (önerilen ilk adım)

1. Dashboard'daki SQL Editor'ü kullanın (G0.4 için yeterli). CLI gerekiyorsa global olarak kurun: Windows `scoop install supabase`, macOS `brew install supabase/tap/supabase`. Kökte `package.json` oluşturulmaz.
2. (İsteğe bağlı) Şemayı **salt okunur** biçimde dışa aktarın: `supabase db dump --schema public -f supabase/schema_snapshot.sql` (ve gerekiyorsa `--schema storage`). `supabase db pull` komutu uzak migration geçmiş tablosuna yazmayı önerebilir, bu yüzden ilk adımda `dump` tercih edilmeli.
3. Sorgu sonuçlarını `docs/mevcut-sema/katalog.md` dosyasına yazın ve PR ile ekleyin (G0.4). Satır içeriği (kullanıcı verisi) kopyalanmaz; yalnızca şema bilgisi ve satır sayıları.

### 2.2 Salt okunur katalog sorguları (SQL Editor)

```sql
-- Tablolar ve RLS durumu
select c.relname, c.relrowsecurity as rls_enabled, c.relforcerowsecurity as rls_forced
from pg_class c join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public' and c.relkind = 'r' order by 1;

-- Kolonlar, türler, NULL ve varsayılanlar
select table_name, column_name, data_type, is_nullable, column_default
from information_schema.columns where table_schema = 'public'
order by table_name, ordinal_position;

-- PK, FK (silme davranışı dahil), UNIQUE, CHECK
select conrelid::regclass as tbl, conname, contype, pg_get_constraintdef(oid) as def
from pg_constraint where connamespace = 'public'::regnamespace order by 1, 3;

-- İndeksler
select tablename, indexname, indexdef from pg_indexes where schemaname = 'public' order by 1;

-- RLS politikaları (public + storage)
select schemaname, tablename, policyname, cmd, roles, qual, with_check
from pg_policies where schemaname in ('public', 'storage') order by 1, 2;

-- anon / authenticated tablo yetkileri
select table_name, grantee, string_agg(privilege_type, ', ') as privs
from information_schema.role_table_grants
where table_schema = 'public' and grantee in ('anon', 'authenticated')
group by 1, 2 order by 1, 2;

-- Trigger'lar (public ve auth.users)
select event_object_schema, event_object_table, trigger_name, action_timing, event_manipulation, action_statement
from information_schema.triggers where trigger_schema in ('public', 'auth');

-- Fonksiyonlar: SECURITY DEFINER ve search_path ayarı
select p.proname, p.prosecdef as security_definer, p.proconfig
from pg_proc p where p.pronamespace = 'public'::regnamespace;

-- Storage bucket'ları
select id, name, public from storage.buckets;

-- Migration geçmişi (varsa)
select * from supabase_migrations.schema_migrations order by version;
```

### 2.3 Her tablo için cevaplanacak sorular

1. Hangi özelliğe hizmet ediyor? Bu belgedeki önerilen tablolardan hangisine karşılık geliyor?
2. PK türü nedir (UUID mi, `bigint identity` mi)? `user_id` var mı ve `auth.users`/`profiles`'a FK ile bağlı mı?
3. FK silme davranışı nedir (`CASCADE`, `RESTRICT`, `SET NULL`, `NO ACTION`)?
4. RLS açık mı? Dört işlemin her biri için ayrı politika var mı? Politikalar `to authenticated` ile mi sınırlanmış?
5. `UPDATE` politikasında `with check` var mı? Yoksa kullanıcı satırın sahibini değiştirebilir.
6. `anon` rolünün yetkisi var mı?
7. Tarih alanları `date` mi, `timestamptz` mi, `timestamp` (saat dilimsiz) mi, yoksa `text` mi?
8. Hesaplanabilir değerler (gebelik haftası gibi) saklanıyor mu?
9. Tabloda gerçek kişisel veri var mı? Varsa test ve demo için temizlenmeli mi?

### 2.4 Mevcut ve önerilen şema arasındaki farklar

Bu bölüm inceleme sonrasında doldurulacaktır. Şablon:

| Önerilen tablo | Mevcut karşılığı | Fark | Önerilen işlem | Geçiş riski |
|---|---|---|---|---|
| `profiles` | `public.profiles` | PK ve auth FK uyumlu; ancak `full_name`, `email`, `pregnancy_week`, `due_date` mevcut. `display_name`, onay alanları, `updated_at`, CHECK kısıtları ve önerilen trigger eksik. RLS politikaları `authenticated` ile sınırlı değil; `anon` tablo yetkileri geniş. | İlk migration'da yeniden kurulmalı. E-posta `auth.users` içinde tutulmalı. | Veri yok (`0` kayıt); düşük |
| `pregnancies` | Yok | Önerilen tablo mevcut değil. | Oluşturulmalı. | Yok |
| `health_measurements` | Yok | Önerilen tablo mevcut değil. | Oluşturulmalı. | Yok |
| `appointments` | Yok | Önerilen tablo mevcut değil. | Oluşturulmalı. | Yok |
| `appointment_questions` | Yok | Önerilen tablo mevcut değil. | Oluşturulmalı. | Yok |
| `checklist_progress` | Yok | Önerilen tablo mevcut değil. | Oluşturulmalı. | Yok |

**Karar kuralı (Q1, 2026-10-18):** Gerçek veri olmadığı için, bu belgedeki modele **birebir** uyan (ad, kolonlar, türler, kısıtlar) tablo korunur; uymayan her tablo, eski trigger ve fonksiyonlarla birlikte ilk migration'da kaldırılır (BT1.2) ve şema migration'larla sıfırdan kurulur. Silme listesini Gamze onaylar.

---

## 3. Tasarım ilkeleri (önerilen şema)

1. **Sahiplik her satırda açık:** Kullanıcıya ait her tabloda `user_id uuid not null default auth.uid()` bulunur. RLS bu kolona göre çalışır.
2. **İlişki tutarlılığı veritabanında:** Alt kayıtlar üst kayda `(parent_id, user_id)` **bileşik FK** ile bağlanır. Böylece bir kullanıcı, kendi ölçümünü başka bir kullanıcının gebelik kaydına bağlayamaz. FK kontrolleri RLS'den bağımsız çalıştığı için bu kısıt gereklidir ([security-and-privacy.md §5](security-and-privacy.md#5-dolaylı-erişim-ve-bileşik-yabancı-anahtarlar)).
3. **Türetilen değerler saklanmaz:** Gebelik haftası, trimester ve kalan gün her seferinde tarihlerden hesaplanır (§4).
4. **Tarih türleri:** Takvim tarihleri (SAT, TDT) için `date`, olay anları (ölçüm, randevu) için `timestamptz`, kayıt meta verisi için `created_at`/`updated_at timestamptz default now()` kullanılır.
5. **Birim kolon adında:** `weight_kg`, `systolic_mmhg`, `glucose_mg_dl`. Ayrı bir birim kolonu ve birim dönüşümü yoktur. Sağlık Bakanlığı rehberi kan şekeri için mg/dl kullanıyor.
6. **Durumlar `text + CHECK`:** Postgres `enum` yerine kullanılır, çünkü migration ile değer eklemek daha kolaydır.
7. **Uzunluk sınırları:** Serbest metinlerde `char_length` kontrolü vardır. Sınırsız metin kabul edilmez.
8. **Silme:** Hesap silindiğinde kullanıcının bütün verisi `ON DELETE CASCADE` zinciriyle silinir. Gebelik kaydını silme MVP arayüzünde **sunulmaz**; yalnızca düzenleme ve sonlandırma vardır. Böylece cascade zinciri yanlışlıkla tetiklenmez.
9. **Ortak trigger:** `updated_at` alanı tek bir `set_updated_at()` trigger fonksiyonuyla güncellenir.
10. **Minimum veri:** Doğum tarihi, telefon, T.C. kimlik numarası, adres, kan grubu gibi alanlar MVP'de **toplanmaz**.

---

## 4. Gebelik tarihi hesaplama kuralları

Bu kurallar `features/pregnancy/domain/gestational_age.dart` içinde **saf fonksiyonlar** olarak uygulanmalı ve tamamı birim testleriyle doğrulanmalıdır. Arayüz kodu hesaplama yapmaz.

### 4.1 Girdiler ve öncelik

| Girdi | Anlamı | Kaynak |
|---|---|---|
| `lmpDate` (SAT) | Son adet tarihinin **ilk günü** | Kullanıcı |
| `doctorDueDate` | Doktorun belirlediği tahmini doğum tarihi (TDT), genellikle ultrason sonrası | Kullanıcı (doktordan aldığı bilgi) |
| `today` | Cihazın **yerel** takvim günü | Sistem |

**Kural:** `doctorDueDate` girilmişse esas alınır. Girilmemişse TDT, `lmpDate + 280 gün` olarak hesaplanır. ACOG Committee Opinion 700'e göre TDT geleneksel olarak SAT'tan 280 gün sonradır. Bu yöntem 28 günlük döngü ve 14. gün yumurtlama varsayar; yanlış hatırlanan SAT ve düzensiz döngüleri hesaba katmaz. İlk trimester ultrasonu en doğru yöntemdir. Doktor tarihinin öncelikli olması bu nedenledir.

### 4.2 Hesaplamalar

```text
edd          = doctorDueDate ?? lmpDate + 280 gün
eddSource    = doctorDueDate != null ? doctor : lmp
gaDays       = 280 − (edd − today)                 // gebelik yaşı (gün)
weeks, days  = gaDays ~/ 7, gaDays % 7             // "24 hafta 3 gün" (24+3)
trimester    = gaDays < 14·7 → 1 ; gaDays < 28·7 → 2 ; aksi hâlde 3
daysToEdd    = edd − today
```

- Trimester sınırları (1: 0+0–13+6, 2: 14+0–27+6, 3: 28+0 ve sonrası) bir **gösterim kabulüdür**. Bu sınırlar `content-strategy.md` kapsamında içerik sorumlusu tarafından kaynakla teyit edilmelidir ([open-questions.md](open-questions.md) Q15).
- `doctorDueDate` öncelikli olduğu için `lmpDate` yalnızca TDT yokken kullanılır. İkisi de girilmişse ve aradaki fark büyükse uygulama "doktorunuzun belirttiği tarih esas alınıyor" bilgisini gösterir, düzeltme önermez.

### 4.3 Tarih aritmetiği (saat dilimi güvenliği)

- Tarihler ay/yıl aritmetiğiyle (Naegele: +7 gün −3 ay +1 yıl) değil, **gün aritmetiğiyle** hesaplanır. Artık yıllar böylece otomatik doğru olur.
- İki takvim günü arasındaki fark yerel `DateTime` ile değil, şu biçimde hesaplanır: `DateTime.utc(a.year, a.month, a.day).difference(DateTime.utc(b.year, b.month, b.day)).inDays`. Böylece yaz saati geçişleri (23/25 saatlik günler) bir günlük kaymaya yol açmaz. Türkiye'de yaz saati uygulaması olmasa da cihazlar başka saat dilimlerinde olabilir.
- `date` kolonları Supabase'e `'YYYY-MM-DD'` metni olarak gönderilir ve aynı biçimde okunur. `DateTime.toIso8601String()` veya `toUtc()` **kullanılmaz**, çünkü yerel gece yarısını UTC'ye çevirmek tarihi bir gün geri kaydırabilir. Bu dönüşüm `core/dates/calendar_date.dart` içinde tek bir yerde yapılır.
- `timestamptz` alanları (ölçüm, randevu) UTC olarak saklanır ve gösterimde cihazın yerel saatine çevrilir.

### 4.4 Girdi doğrulama (uygulama tarafı)

| Kural | Davranış |
|---|---|
| `lmpDate` ve `doctorDueDate` ikisi de boş | Kaydetme engellenir (DB `CHECK` kuralı da engeller) |
| `lmpDate > today` | Geçersiz |
| `lmpDate < today − 300 gün` | Uyarı: "Bu tarih 42 haftadan eski. Lütfen kontrol edin." |
| `doctorDueDate < today − 28 gün` | Geçersiz: "Bu tarih çok eski, kontrol et." |
| `doctorDueDate > today + 280 gün` | Geçersiz: SAT gelecekte olurdu (gebelik yaşı negatif). İlk taslaktaki +300 gün sınırı bu nedenle 280'e çekildi (2026-10-18). |
| `gaDays > 42·7` | Ana sayfada "Tahmini doğum tarihi geçti, bilgilerini güncelle veya gebeliği sonlandır" durumu gösterilir. Hafta numarası 42'nin üstünde gösterilmez. |
| `daysToEdd < 0` | "Tahmini tarih N gün önceydi" gösterilir; negatif sayaç gösterilmez |

Bu kurallar giriş makullüğü içindir, klinik değerlendirme değildir. Ekranda **"Tahmini hesaplamadır, doktorunuzun değerlendirmesinin yerine geçmez."** notu gösterilir.

### 4.5 Zorunlu birim test örnekleri

| Senaryo | Girdi | Beklenen |
|---|---|---|
| Yalnızca SAT | SAT = 2026-01-01, bugün = 2026-01-01 | TDT 2026-10-08, 0+0, trimester 1 |
| Artık yıl | SAT = 2027-06-01 (TDT 2028-03-07, 2028 artık yıl) | TDT 2028-03-07 |
| Doktor TDT öncelikli | SAT ve TDT farklı | TDT = doktor tarihi, `eddSource = doctor` |
| Trimester sınırları | gaDays = 97 / 98 / 195 / 196 | 1 / 2 / 2 / 3 |
| TDT günü | bugün = TDT | 40+0, kalan 0 |
| TDT geçmiş | bugün = TDT + 3 | 40+3, "3 gün önceydi" |
| 42 hafta sınırı | gaDays = 295 | "tarih geçti" durumu |
| Yaz saati geçişi | `today` yerel 00:30, DST geçiş günü | Gün farkı tam sayı, kayma yok |
| Gelecek SAT | SAT = yarın | Doğrulama hatası |

---

## 5. Önerilen tablolar

Ortak alanlar (aşağıda tekrar edilmez): `id uuid primary key default gen_random_uuid()` (`profiles` hariç), `created_at timestamptz not null default now()`, `updated_at timestamptz not null default now()` (`set_updated_at` trigger'ı ile). RLS politikalarının tamamı [security-and-privacy.md §3](security-and-privacy.md#3-tablo-bazında-rls) içindedir.

### 5.1 `profiles`

**Amaç:** Auth kullanıcısına bağlı uygulama profili. E-posta `auth.users` tablosunda kalır ve burada **tekrar saklanmaz**.

| Alan | Tür | Zorunlu | Kısıt / Not |
|---|---|---|---|
| `id` | `uuid` | Evet | **PK**, `references auth.users(id) on delete cascade` |
| `display_name` | `text` | Hayır | `char_length(btrim(display_name)) between 1 and 50` |
| `health_data_consent_at` | `timestamptz` | Hayır | Sağlık verisi işleme açık rızasının verildiği an ([security-and-privacy.md §10](security-and-privacy.md#10-kvkk-ve-hukuki-değerlendirme-gerektiren-konular)); `null` = rıza yok |
| `consent_version` | `text` | Hayır | Onaylanan aydınlatma/rıza metni sürümü: `2026-12-v2` (BT7.H2, Health Connect paragrafı; önceki `2026-10-v1`, M1.3). `char_length <= 20`; `health_data_consent_at` ile birlikte dolu ya da birlikte boş |
| `created_at`, `updated_at` | `timestamptz` | Evet | |

- **Oluşturma:** `auth.users` üzerinde `after insert` trigger'ı (`handle_new_user`, `security definer`, `set search_path = ''`) bir profil satırı ekler. `display_name` değeri kullanıcı kontrolündeki `raw_user_meta_data`'dan gelir ve `left(btrim(...), 50)` ile kırpılır. Uzun değer trigger'ı düşürüp kaydı engellememelidir. Trigger fonksiyonu için `revoke execute ... from public, anon, authenticated` uygulanır. E-posta doğrulama açıkken kayıt anında istemcide oturum oluşmadığı için istemci tarafında profil eklemek güvenilir değildir; trigger bu yüzden seçildi.
- **Silme:** Yalnızca hesap silme sırasında cascade ile. İstemciye `DELETE` yetkisi verilmez.
- **İndeks:** PK yeterli.
- **Testler:** Kayıtta profil oluşur; A, B'nin profilini okuyamaz/güncelleyemez; A kendi `id` değerini değiştiremez; 51 karakterlik ad DB'de reddedilir; uzun metadata kaydı engellemez.

### 5.2 `pregnancies`

**Amaç:** Bir gebelik süreci. Bir kullanıcının geçmişte birden fazla kaydı olabilir, ancak aynı anda **en fazla bir aktif** kaydı olur.

| Alan | Tür | Zorunlu | Kısıt / Not |
|---|---|---|---|
| `user_id` | `uuid` | Evet | `default auth.uid()`, `references profiles(id) on delete cascade` |
| `lmp_date` | `date` | Hayır | SAT |
| `doctor_due_date` | `date` | Hayır | Doktorun belirlediği TDT |
| `status` | `text` | Evet | `default 'active'`, `check (status in ('active','completed','ended'))` |
| `ended_on` | `date` | Hayır | `check ((status = 'active') = (ended_on is null))` |

- **Tablo kısıtları:**
  - `check (lmp_date is not null or doctor_due_date is not null)`
  - `check (lmp_date is null or doctor_due_date is null or doctor_due_date > lmp_date)`
  - `unique (id, user_id)`: bileşik FK hedefi
- **Tek aktif gebelik:** `create unique index pregnancies_one_active_per_user on pregnancies (user_id) where status = 'active';`
- **İndeks:** Kısmi unique indeks aktif kaydı bulma sorgusunu karşılar. Geçmiş listesi için `(user_id, created_at desc)`.
- **Durum anlamı:** `completed` doğumla sonuçlanan gebeliktir. `ended`, ayrıntı istemeden diğer sonlanmaları kapsar. Gebelik kaybı gibi hassas bir konuda **neden kolonu tutulmaz**; arayüz metinleri buna göre özenle yazılmalıdır.
- **Saklanmayanlar:** hafta, trimester, hesaplanan TDT (§4).
- **Silme:** Arayüzde gebelik silme yok (§3.8). Hesap silindiğinde cascade ile silinir; alt kayıtlar da cascade olur.
- **Testler:** İkinci aktif gebelik eklenemez; tarihsiz kayıt reddedilir; `status = 'completed'` ve `ended_on` boşsa reddedilir; A, B'nin gebeliğini göremez/değiştiremez; A, `user_id` değerini B yapamaz.

### 5.3 `health_measurements` (tek tablo, türe özgü kolonlar)

**Amaç:** Kilo, tansiyon, nabız ve kan şekeri kayıtları.

**Karar:** Tek tablo kullanılır. Ölçüm türüne göre geçerli kolonlar `CHECK` ile zorunlu tutulur. Alternatifler [ADR-003](adr/ADR-003-data-access-and-data-models.md) içinde karşılaştırılmıştır.

| Alan | Tür | Zorunlu | Kısıt / Not |
|---|---|---|---|
| `user_id` | `uuid` | Evet | `default auth.uid()` |
| `pregnancy_id` | `uuid` | Evet | `foreign key (pregnancy_id, user_id) references pregnancies(id, user_id) on delete cascade` |
| `type` | `text` | Evet | `check (type in ('weight','blood_pressure','pulse','blood_glucose'))` |
| `measured_at` | `timestamptz` | Evet | Ölçümün yapıldığı an (kullanıcı seçer, varsayılan şimdi) |
| `weight_kg` | `numeric(5,2)` | Türe göre | `between 20 and 300` |
| `systolic_mmhg` | `smallint` | Türe göre | `between 50 and 260` |
| `diastolic_mmhg` | `smallint` | Türe göre | `between 30 and 160` |
| `pulse_bpm` | `smallint` | Türe göre | `between 30 and 220`; tansiyonla birlikte isteğe bağlı girilebilir |
| `glucose_mg_dl` | `smallint` | Türe göre | `between 20 and 600` |
| `glucose_context` | `text` | Türe göre | `check (glucose_context in ('fasting','after_meal','random'))` |
| `note` | `text` | Hayır | `char_length(note) <= 500` |
| `source` | `text` | Evet | `default 'manual'`, `check (source in ('manual','health_connect'))` (BT7.H1, 2026-11-28) |
| `external_id` | `text` | Kaynağa göre | Health Connect kaydının kimliği; `char_length between 1 and 200`; `check ((source = 'manual') = (external_id is null))` |

- **Kaynak ve tekrar (BT7.H1):** `unique (user_id, source, external_id)`. Aynı Health Connect kaydı aynı kullanıcıya ikinci kez eklenemez (`23505`; uygulama "zaten aktarılmış" sayar). Kısıt kullanıcı başınadır: başka kullanıcıda aynı kimliğin olması çakışma üretmez, varlığı sızmaz. Düzenleme `source`/`external_id` göndermez. Migration: `20261128120000_alter_health_measurements_source.sql`.
- **Tür-şekil kısıtı** (tek `CHECK`):
  - `weight`: `weight_kg` dolu, diğer değer kolonları boş
  - `blood_pressure`: `systolic_mmhg`, `diastolic_mmhg` dolu, `systolic_mmhg > diastolic_mmhg`; `pulse_bpm` isteğe bağlı; diğerleri boş
  - `pulse`: yalnızca `pulse_bpm`
  - `blood_glucose`: `glucose_mg_dl` ve `glucose_context` dolu, diğerleri boş
- **Aralıklar yalnızca giriş makullüğü içindir** (yazım hatası, birim karışıklığı). Tıbbi eşik değildir ve kullanıcıya "yüksek/düşük" yorumu yapılmaz ([content-strategy.md §5](content-strategy.md#5-tıbbi-sınırlar)). Aralıklar içerik sorumlusu tarafından gözden geçirilmelidir (Q15).
- **İndeksler:** `(user_id, type, measured_at desc)` liste ve grafik sorguları için; `(pregnancy_id, user_id)` bileşik FK için.
- **Geçmiş:** Düzenleme satırı yerinde günceller. MVP'de değişiklik geçmişi (audit) tutulmaz. Kullanıcı kendi kaydını düzeltir; bu bir klinik kayıt sistemi değildir.
- **Testler:** Her tür için geçerli ve geçersiz şekil; `systolic <= diastolic` reddedilir; aralık dışı değerler reddedilir; A, kendi ölçümünü B'nin `pregnancy_id` değerine bağlayamaz (bileşik FK); A, B'nin ölçümlerini listeleyemez.

### 5.4 `appointments`

| Alan | Tür | Zorunlu | Kısıt / Not |
|---|---|---|---|
| `user_id` | `uuid` | Evet | `default auth.uid()` |
| `pregnancy_id` | `uuid` | Evet | Bileşik FK → `pregnancies(id, user_id) on delete cascade` |
| `title` | `text` | Evet | `char_length(btrim(title)) between 1 and 120`, örn. "2. trimester kontrolü" |
| `scheduled_at` | `timestamptz` | Evet | Randevu anı |
| `doctor_name` | `text` | Hayır | `<= 120` |
| `location` | `text` | Hayır | `<= 200`; serbest metin, harita yok |
| `notes` | `text` | Hayır | `<= 2000`; randevu öncesi/sonrası genel not |
| `status` | `text` | Evet | `default 'planned'`, `check (status in ('planned','completed','cancelled'))` |
| `reminder_offset_minutes` | `smallint` | Hayır | `between 0 and 10080` (en fazla 7 gün önce); `null` = hatırlatma yok |

- `unique (id, user_id)`: soruların bileşik FK hedefi.
- **Hatırlatma:** Bildirim **cihazda** zamanlanır. DB yalnızca kullanıcının tercihini saklar; böylece yeniden giriş veya yeniden kurulumda bildirim tekrar zamanlanabilir. Bildirim kimliği DB'de tutulmaz ([ADR-007](adr/ADR-007-external-integrations.md)).
- **Geçmiş randevular:** silinmez, `status` ile işaretlenir. Kullanıcı isterse siler; sorular cascade ile silinir.
- **İndeks:** `(user_id, scheduled_at)`.
- **Testler:** A, B'nin randevularını ve notlarını okuyamaz; B'nin gebeliğine randevu eklenemez; geçersiz `status` reddedilir; saat dilimi: 14:00 yerel olarak kaydedilen randevu yeniden açıldığında 14:00 görünür.

### 5.5 `appointment_questions`

**Amaç:** Doktora sorulacak sorular ve görüşme sonrası not.

| Alan | Tür | Zorunlu | Kısıt / Not |
|---|---|---|---|
| `user_id` | `uuid` | Evet | `default auth.uid()` |
| `appointment_id` | `uuid` | Evet | `foreign key (appointment_id, user_id) references appointments(id, user_id) on delete cascade` |
| `question` | `text` | Evet | `char_length(btrim(question)) between 1 and 500` |
| `answer_note` | `text` | Hayır | `<= 2000`; doktorun cevabına dair kullanıcı notu |
| `is_asked` | `boolean` | Evet | `default false` |
| `position` | `smallint` | Evet | `default 0`; sıralama |

- **Neden ayrı tablo:** Soruların tek tek işaretlenmesi, sıralanması ve düzenlenmesi gerekiyor. `jsonb` dizisi, bu işlemler için tüm diziyi yeniden yazmayı ve doğrulamayı istemciye bırakmayı gerektirir. Ayrı tabloda RLS ve kısıtlar diğer tablolarla aynı kalıbı izler.
- **İndeks:** `(appointment_id, position)`.
- **Testler:** A, B'nin randevusuna soru ekleyemez (bileşik FK + RLS); randevu silinince sorular silinir; boş soru reddedilir.

### 5.6 `checklist_progress`

**Amaç:** Hastane çantası listesinde kullanıcının işaretlediği maddeler. **Şablon veritabanında değil**, `assets/checklists/hospital_bag_tr.json` dosyasındadır.

| Alan | Tür | Zorunlu | Kısıt / Not |
|---|---|---|---|
| `user_id` | `uuid` | Evet | `default auth.uid()` |
| `pregnancy_id` | `uuid` | Evet | Bileşik FK → `pregnancies(id, user_id) on delete cascade` |
| `list_key` | `text` | Evet | `check (list_key in ('hospital_bag'))` |
| `item_key` | `text` | Evet | `check (item_key ~ '^[a-z0-9_]{1,64}$')`; şablondaki madde kimliği |
| `completed_at` | `timestamptz` | Evet | `default now()` |

- `unique (pregnancy_id, list_key, item_key)`: aynı madde iki kez işaretlenemez.
- **Davranış:** İşaretlemek `insert`, işareti kaldırmak `delete` anlamına gelir. Satır varsa madde tamamlanmıştır. Şablon maddeleri her kullanıcı için kopyalanmaz.
- **Şablondan kaldırılan madde:** DB'deki satırı yok sayılır. Madde kimlikleri asla yeniden kullanılmaz.
- **Kullanıcının kendi maddesini eklemesi:** MVP'de yok. İleride `title` kolonu eklenerek genişletilebilir.
- **Testler:** A'nın işaretleri B'de görünmez; aynı madde iki kez eklenemez; geçersiz `item_key` reddedilir.

### 5.7 Haftalık içerik: veritabanında tablo yok

İçerik `assets/content/weekly_tr.json` dosyasında tutulur. Şema [content-strategy.md §3](content-strategy.md#3-saklama-biçimi) içindedir. Gerekçe [ADR-006](adr/ADR-006-content-strategy.md) içindedir.

### 5.8 `symptom_logs` (paket S)

**Amaç:** Belirti günlüğü (Q8). Ayrı tablo; `health_measurements`'ın tür-şekil kısıtına karışmaz. Her satır **tek belirti**; şiddet o belirtiye aittir.

| Alan | Tür | Zorunlu | Kısıt / Not |
|---|---|---|---|
| `user_id` | `uuid` | Evet | `default auth.uid()` |
| `pregnancy_id` | `uuid` | Evet | Bileşik FK → `pregnancies(id, user_id) on delete cascade` |
| `logged_at` | `timestamptz` | Evet | Belirtinin yaşandığı an |
| `symptom` | `text` | Evet | `check (symptom in ('nausea','vomiting','headache','back_pain','abdominal_pain','fatigue','swelling','heartburn','contractions','other'))`; BY3.2 `SymptomType` ile aynı |
| `severity` | `smallint` | Evet | `between 1 and 5` ("Çok hafif" … "Çok şiddetli"); tıbbi derece değildir |
| `note` | `text` | Hayır | `char_length(note) <= 500` |

- **İndeksler:** `(user_id, logged_at desc)` liste için; `(pregnancy_id, user_id)` bileşik FK ve cascade için.
- **Neden tek satır tek belirti:** filtre ve sayım basit, her belirtinin kendi şiddeti olur; dizi kolonu (`text[]`) `CHECK` ile doğrulanması ve RLS testi zor olduğu için seçilmedi.
- **Bilinçli olarak yok:** `other` için zorunlu not (form ve BY3.2 sözleşmesini değiştirir), gelecek tarih kısıtı (`health_measurements` ile aynı: saat farkı sorununa karşı arayüzde doğrulanır), tanı/uyarı alanı (content-strategy §5).
- **Testler (M3.3):** severity 0 ve 6 → `23514`; listede olmayan `symptom` → `23514`; başkasının gebeliğine bağlama → `23503`; A, B'nin kayıtlarını göremez.

---

## 6. İlişki şeması

```text
auth.users 1─1 profiles
profiles   1─N pregnancies            (en fazla 1 aktif)
pregnancies 1─N health_measurements   (bileşik FK: pregnancy_id + user_id)
pregnancies 1─N appointments          (bileşik FK)
appointments 1─N appointment_questions (bileşik FK)
pregnancies 1─N checklist_progress    (bileşik FK)
assets/content/weekly_tr.json         (kullanıcıya özel değil, DB dışında)
assets/checklists/hospital_bag_tr.json
```

Silme zinciri: `auth.users` silinir → `profiles` → `pregnancies` → (ölçümler, randevular → sorular, checklist). Zincirin tamamı `ON DELETE CASCADE`.

---

## 7. MVP dışı tablolar (ileride gerekirse)

| Özellik | Taslak yapı | Dikkat edilecekler |
|---|---|---|
| Su / uyku / adım | Tek `habit_logs(type, value, logged_on date)` | Sağlık platformu entegrasyonu ayrı karar |
| Acil durum kişileri | `emergency_contacts(user_id, name, phone)` | **Üçüncü kişilerin** kişisel verisi; aydınlatma gerekir |
| Partner paylaşımı | `pregnancy_members(pregnancy_id, member_user_id, role)` + bütün politikaların üyeliğe göre yeniden yazılması | RLS karmaşıklığı ve özyinelemeli politika riski; `security definer` yardımcı fonksiyon gerekir |
| Fotoğraf albümü | Özel Storage bucket, yol `{auth.uid()}/...` + `storage.objects` politikaları | Storage RLS ayrı tasarlanmalı ([security-and-privacy.md §7](security-and-privacy.md#7-storage-mvp-dışı)) |
| Bildirim tercihleri | `profiles` üzerine kolon | Ancak birden fazla bildirim türü olduğunda |
| PDF raporu | Tablo yok; cihazda üretilir | [ADR-007](adr/ADR-007-external-integrations.md) |

---

## 8. Kaynaklar

| Başlık | URL | Kontrol | Desteklediği karar | Sınırlama |
|---|---|---|---|---|
| Supabase: Row Level Security | https://supabase.com/docs/guides/database/postgres/row-level-security | 2026-10-17 | `user_id` indeksleri, `(select auth.uid())`, işlem başına politika | — |
| Supabase: Securing your API | https://supabase.com/docs/guides/api/securing-your-api | 2026-10-17 | Otomatik GRANT'lar, açık yetki önerisi | Tarihleri vermiyor |
| Supabase GitHub Discussion #45329 | https://github.com/orgs/supabase/discussions/45329 | 2026-10-17 | 30 Ekim 2026 GRANT değişikliği (§1.2) | Tartışma sayfası; resmî duyuru niteliğinde |
| Supabase: Local development | https://supabase.com/docs/guides/local-development | 2026-10-17 | CLI + Docker yerel ortam (§2.1) | `db dump`/`db pull` ayrıntıları bu sayfada yok; CLI yardımında doğrulanmalı |
| ACOG Committee Opinion 700 (Iowa Üniversitesi kopyası, arama özeti) | https://www.healthcare.uiowa.edu/familymedicine/fpinfo/OB/OB2017/ACOG%20redating%20gestational%20age.pdf | 2026-10-17 | 280 gün kuralı ve sınırlamaları, ultrason önceliği (§4.1) | Asıl ACOG sayfası (acog.org) **HTTP 402** döndürdü, açılamadı. Bilgi arama özeti üzerinden doğrulandı. |
| ACOG CO 700 özeti (SMFM) | https://publications.smfm.org/publications/239-acog-committee-opinion-700-methods-for-estimating-the/ | 2026-10-17 | 22+0'dan önce ultrasonla doğrulanmamış gebelik "suboptimal dated" | Arama özeti |
| T.C. Sağlık Bakanlığı, Doğum Öncesi Bakım Yönetim Rehberi (2018, Yayın No 925), WHO platformundaki kopya | https://platform.who.int/docs/default-source/mca-documents/policy-documents/guideline/TUR-MN-21-01-GUIDELINE-2018-tur-Antenatal-Care-Management-Guidelines.pdf | 2026-10-17 | Rehber SAT, TDT ve ultrason ile gebelik yaşı belirlemeyi listeliyor; kan şekeri birimi mg/dl | 2018 tarihli; güncel revizyon olup olmadığı hsgm.saglik.gov.tr'de doğrulanamadı |
