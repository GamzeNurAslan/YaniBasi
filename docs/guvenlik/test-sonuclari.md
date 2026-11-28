# Güvenlik test sonuçları

## M1.4 — `profiles` iki hesapla çapraz test

- **Tarih:** 2026-10-26
- **Ortam:** yerel Supabase (`http://127.0.0.1:54321`), `main` @ e46d7cb, migration'lar `supabase db reset` sonrası uygulanmış.
- **Hesaplar:** `a.demo@example.com` (ad "Ayse Demo"), `b.demo@example.com` (ad "Berna Demo"); yalnızca sentetik veri.
- **Yöntem:** `curl` ile doğrudan PostgREST. Anahtar ve belirteçler yer tutucudur: `<publishable>` yerel publishable key, `<A-token>` / `<B-token>` ilgili hesabın erişim belirteci (`/auth/v1/token?grant_type=password`), `<A-id>` A'nın kullanıcı kimliği. Hiçbir anahtar veya belirteç bu dosyaya yazılmamıştır.

| # | Deneme | Komut (özet) | Beklenen | Gerçek | Sonuç |
|---|---|---|---|---|---|
| 1 | Anon, tüm profiller (R9) | `GET /rest/v1/profiles?select=*` `apikey: <publishable>` | yetki hatası | HTTP 401, `42501 permission denied for table profiles` | geçti |
| 2 | A kendi satırını okur (sahip var) | `GET …?select=display_name` `Bearer <A-token>` | 1 satır | HTTP 200, `[{"display_name":"Ayse Demo"}]` | geçti |
| 3 | B, A'nın satırını okur | `GET …?id=eq.<A-id>` `Bearer <B-token>` | `[]` | HTTP 200, `[]` | geçti |
| 4 | B tüm profilleri listeler | `GET …?select=display_name` `Bearer <B-token>` | yalnızca B | HTTP 200, `[{"display_name":"Berna Demo"}]`; A'nın adı yok | geçti |
| 5 | B, A'nın satırını günceller | `PATCH …?id=eq.<A-id>` `Prefer: return=representation` `Bearer <B-token>` | 0 satır | HTTP 200, `[]` | geçti |
| 6 | PATCH sonrası A'nın adı | `GET` `Bearer <A-token>` | değişmemiş | `Ayse Demo` | geçti |
| 7 | B, A'nın satırını siler | `DELETE …?id=eq.<A-id>` `Bearer <B-token>` | yetki hatası | HTTP 403, `42501` (DELETE yetkisi yok) | geçti |
| 8 | B, A'nın kimliğiyle satır ekler | `POST /rest/v1/profiles` `Bearer <B-token>` | yetki hatası | HTTP 403, `42501` (INSERT yetkisi yok) | geçti |
| 9 | Denemeler sonrası A'nın adı | `GET` `Bearer <A-token>` | değişmemiş | `Ayse Demo` | geçti |

Ek kanıt: `supabase test db` → 4 dosya, 24 test, `Result: PASS` (`020-profiles.test.sql` dahil).

### Yapılmayanlar
- Plandaki 2. adım (uygulama arayüzünde B'nin profil ekranında A'nın adının görünmemesi) emülatörde elle denenmedi; arayüz yalnızca `fetchMine` ile kendi `id`'sini ister ve satır düzeyi güvenlik 3–4. denemelerde doğrulandı.
- Sorgu `profiles` ile sınırlıdır; diğer tablolar kendi görevlerinde (M2.1, M3.1, M4.1) denenir.

## M3.1 — `health_measurements` iki hesapla çapraz test

- **Tarih:** 2026-11-01
- **Ortam:** yerel Supabase (`http://127.0.0.1:54321`), dal `feature/m3-olcum-rls`, migration'lar `supabase db reset` sonrası uygulanmış. Deneme hesapları sonda sonunda yine `supabase db reset` ile silindi.
- **Hesaplar:** `probe-a@test.com`, `probe-b@test.com`; yalnızca sentetik veri.
- **Yöntem:** doğrudan PostgREST, `Prefer: return=representation`. `<A-token>` / `<B-token>` hesapların erişim belirteci, `<olcum-id>` A'nın ölçümü, `<B-gebelik>` B'nin gebeliği. Hiçbir anahtar veya belirteç bu dosyaya yazılmamıştır.

| # | Deneme | Komut (özet) | Beklenen | Gerçek | Sonuç |
|---|---|---|---|---|---|
| 1 | A, repository kolonlarıyla ölçüm ekler | `POST /rest/v1/health_measurements?select=<kolonlar>` `Bearer <A-token>` | eklenir | HTTP 201 | geçti |
| 2 | A kendi ölçümünü okur (sahip var) | `GET …?id=eq.<olcum-id>` `Bearer <A-token>` | 1 satır | HTTP 200, `weight_kg` 70.00 | geçti |
| 3 | B, A'nın ölçümünü okur (R2) | `GET …?id=eq.<olcum-id>` `Bearer <B-token>` | `[]` | HTTP 200, `[]` | geçti |
| 4 | B, A'nın ölçümünü günceller (R3) | `PATCH …?id=eq.<olcum-id>` `Bearer <B-token>` | 0 satır | HTTP 200, `[]` | geçti |
| 5 | B, A'nın ölçümünü siler (R4) | `DELETE …?id=eq.<olcum-id>` `Bearer <B-token>` | 0 satır | HTTP 200, `[]` | geçti |
| 6 | A, B'nin gebeliğine ekler (R7) | `POST …` `pregnancy_id=<B-gebelik>` `Bearer <A-token>` | FK hatası | HTTP 409 | geçti |
| 7 | Anon okur (R9) | `GET …?select=id` `apikey: <publishable>` | yetki hatası | HTTP 401 | geçti |
| 8 | Denemeler sonrası A'nın ölçümü | `GET` `Bearer <A-token>` | değişmemiş | `weight_kg` 70.00 | geçti |

Ek kanıt: `supabase test db` → 6 dosya, 97 test, `Result: PASS` (`040-health-measurements.test.sql` 55 test).

### Testin yakalama gücü
- INSERT politikası `with check (true)` yapılınca R5'in iki testi kırmızı oldu (geri alındı).
- UPDATE politikası `with check (true)` yapılınca R6 yine `42501` aldı: `where` içeren güncellemede yeni satırı SELECT politikası da denetliyor. R6 iki katmanla korunuyor, bu tek bozmayla kırmızıya dönmez.

## M5.2 — Rapor veri izolasyonu (widget testi)

- **Tarih:** 2026-11-18
- **Test:** `test/widget/security/report_isolation_test.dart` (3 test). Oturumdaki kullanıcıya göre yalnızca onun satırlarını dönen sahte depolarla (RLS'in istemci tarafı taklidi): A'nın önizlemesinde A'nın ölçümü, randevusu, sorusu ve adı var; B'ye (ve araya giren oturumsuzluğa) geçince önizlemede A'nın hiçbir değeri yok, B'nin verisi var.
- **Sonuç:** `flutter test` → 712/712 geçti.

### Yapılmayanlar
- Plandaki yerel Supabase'de iki hesapla elle deneme yapılmadı (okul projesi; Docker kapalıydı). Satır düzeyi güvenlik pgTAP'ta (`040`, `060`, `070`) sınanıyor; bu test yalnızca arayüzün kullanıcı değişince eski veriyi tutmadığını gösterir.
- Depolar kullanıcıya göre sahte; testin kendisi RLS'i kanıtlamaz.

## M7.1 — RLS son kontrolü: bulut ve yerel

- **Tarih:** 2026-11-25
- **Yapan:** Büşra Tıraş (Claude Code ile)
- **Kod:** `main` @ `14d5a9e`, 16 migration
- **Ortam:** yerel Supabase (`supabase db reset` sonrası) ve bulut projesi; ikisi de PostgreSQL 17.11. Buluta yalnızca okuma yapıldı.

| Kontrol | Komut / yöntem | Sonuç |
|---|---|---|
| Şema farkı | `supabase db diff --linked --schema public` | "No schema changes found" |
| Migration listesi | `supabase migration list --linked` | 16/16 aynı |
| Katalog | Aynı sorgu `supabase db query --local` ve `--linked` ile; satırlar karşılaştırıldı | 102/102 aynı, fark 0 |
| RLS | `pg_class.relrowsecurity` | 7/7 tabloda açık |
| Politikalar | `pg_policies` (ad, işlem, rol, `qual`, `with_check`) | 24 politika, hepsi `authenticated`; yerelle aynı |
| `anon` tablo yetkisi | `has_table_privilege('anon', …)`: 7 tablo × 7 yetki | 49/49 `false` |
| `anon` / `PUBLIC` kolon yetkisi | `information_schema.column_privileges` | 0 satır |
| Fonksiyonlar | `handle_new_user`, `set_updated_at` | `search_path` boş; `anon` ve `authenticated` çalıştıramıyor |

`authenticated` tablo yetkileri (bulut = yerel):

| Tablo | Yetki |
|---|---|
| `profiles` | SELECT (UPDATE kolon düzeyinde; kolon yetkileri yerelle aynı) |
| `pregnancies` | SELECT, INSERT, UPDATE |
| `health_measurements`, `symptom_logs`, `appointments`, `appointment_questions` | SELECT, INSERT, UPDATE, DELETE |
| `checklist_progress` | SELECT, INSERT, DELETE |

Sorgunun gerçekten buluta gittiği, iki veritabanının `pg_control_system()` kimlikleri farklı çıkarak doğrulandı.

### Gözlem

`public` şemasının varsayılan yetkileri (`pg_default_acl`) yeni tabloda `anon` ve `authenticated`'a yetki veriyor. Bu Supabase varsayılanıdır, yerelde de aynıdır ve mevcut 7 tabloyu etkilemiyor, çünkü migration'lar `revoke all … from anon, authenticated` ile başlıyor. İleride eklenecek her tabloda bu satır zorunludur.

### Yapılmayanlar

- M7.3 (bulutta demo dışı hesap olmadığı) bu görevin kapsamında değil, denenmedi.
- Bulutta iki hesapla gerçek istek denemesi yapılmadı; kanıt katalog eşitliği ve yerel pgTAP'tır (224/224).

## M7.3 — Demo veritabanında gerçek veri olmadığının doğrulanması

- **Tarih:** 2026-11-28
- **Ortam:** Bulut demo projesi, Supabase SQL Editor.
- **Hesaplar:** Yalnızca `%.demo@example.com` adres kalıbı kabul edildi; kullanıcı e-posta adresleri bu belgeye yazılmadı.
- **Kontrol:** `select count(*) as non_demo_users from auth.users where coalesce(email, '') not like '%.demo@example.com';` sorgusu çalıştırıldı.
- **Sonuç:** `non_demo_users = 0`.
- **İçerik denetimi:** Ölçüm notları, randevu notları ve sorular elle gözden geçirildi; gerçek kişi adı, telefon veya başka kişisel veri görülmedi (**temiz**). İçerik ve sorgu satırları bu belgeye kopyalanmadı.
