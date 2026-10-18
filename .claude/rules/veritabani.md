---
name: Veritabanı kuralları
paths:
  - "supabase/**"
  - "lib/features/*/data/**"
---

# Supabase ve şema

Ayrıntı: `docs/data-model.md`, `docs/security-and-privacy.md §3–5`, `docs/kod-kaliplari.md §9–10`.

## Değişmezler

- Kolon adları, türleri ve kısıtlar `docs/data-model.md §5` ile **birebir** aynı. Farklılaşma gerekiyorsa önce belgeyi güncelleyen PR.
- Kısıt veritabanında: `NOT NULL`, `CHECK`, FK, kısmi `UNIQUE`. Uygulama doğrulaması yalnızca kullanıcı deneyimi içindir.
- Her kullanıcı tablosunda `user_id uuid not null default auth.uid()`; alt kayıtlar **bileşik FK** ile bağlanır: `(parent_id, user_id) → parent(id, user_id)`.
- Takvim günü `date`, an `timestamptz`. Türetilen değer (hafta, trimester) saklanmaz.
- Serbest metinlerde `char_length` sınırı.

## Migration

- `*_create_<tablo>.sql` → **Büşra Tıraş**: tablo RLS açık ve **kilitli** (`revoke all … from anon, authenticated`), politika yok.
- `*_rls_<tablo>.sql` + `supabase/tests/database/` → **Meyrem**: GRANT (yalnızca işlem matrisindekiler, `anon`'a hiçbir şey), işlem başına politika, `to authenticated`, `(select auth.uid())`, `UPDATE` için `using` + `with check`. `for all` yok.
- `main`'e birleşmiş migration **değiştirilmez**; düzeltme yeni migration ile.
- `security definer` fonksiyon: `set search_path = ''`, şema adıyla tablo, `revoke execute … from public, anon, authenticated`.
- Buluta `supabase db push` yalnızca Büşra Tıraş (yedek Gamze), yalnızca `main`'den, önce `--dry-run`.

## Doğrulama

`supabase db reset && supabase test db` ya da `/supabase-check`. Yeni veya değişen tablo → `/authz-test`.
