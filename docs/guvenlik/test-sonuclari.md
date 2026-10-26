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
