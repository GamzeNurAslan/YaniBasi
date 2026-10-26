# Veritabanı testleri (pgTAP)

Çalıştırma: `supabase db reset && supabase test db` (Docker ve yerel Supabase gerekir).

- Dosyalar sayı sırasıyla çalışır: `000` kurulum, `001` duman testi, `010` genel RLS denetimi, `020+` tablo başına yetki testleri.
- Her test dosyası `begin; select plan(N); … select * from finish(); rollback;` ile biter; veritabanında iz kalmaz.
- `000-setup-tests-hooks.sql` basejump `supabase_test_helpers` 0.0.6 sürümünü gömer (MIT; kaynak ve tarih dosyanın başında). dbdev kullanılmaz, çünkü her çalıştırmada ağ ister.
- Yardımcılar: `tests.create_supabase_user(kimlik, e-posta, telefon, metadata)`, `tests.get_supabase_uid(kimlik)`, `tests.authenticate_as(kimlik)`, `tests.clear_authentication()` (anon olur), `tests.rls_enabled('public')`.
- Yetki hataları: `42501`; kısıt `23514`; benzersizlik `23505`; yabancı anahtar `23503`.
- Veri yalnızca sentetiktir.
