# Mevcut Supabase Şema Kataloğu

## Özet

- İnceleme tarihi: 2026-10-21
- Public tablolar: `profiles`
- RLS: `profiles` üzerinde açık, zorunlu değil
- Storage bucket: yok
- Public fonksiyon: yok
- Trigger: yok
- Migration geçmişi: `supabase_migrations.schema_migrations` tablosu yok

## Tablolar

### `public.profiles`

| Kolon | Tür | Null olabilir | Varsayılan |
|---|---|---:|---|
| `id` | uuid | Hayır | — |
| `full_name` | text | Evet | — |
| `email` | text | Evet | — |
| `pregnancy_week` | integer | Evet | — |
| `due_date` | date | Evet | — |
| `created_at` | timestamp with time zone | Evet | `now()` |

## Kısıtlar

- Primary key: `profiles_pkey` → `id`
- Foreign key: `profiles.id` → `auth.users.id`
- Silme davranışı: `ON DELETE CASCADE`
- Ekstra UNIQUE veya CHECK kısıtı yok.

## İndeksler

- `profiles_pkey`: `id` üzerinde benzersiz B-tree indeks.

## RLS politikaları

- `Users can view own profile` — SELECT — `auth.uid() = id`
- `Users can insert own profile` — INSERT — `auth.uid() = id`
- `Users can update own profile` — UPDATE — `auth.uid() = id`

## Tablo yetkileri

`anon` ve `authenticated` rolleri `profiles` üzerinde geniş tablo yetkilerine sahip. Erişim RLS politikalarıyla sınırlandırılıyor. Bu yetkiler ilk migration sırasında yeniden değerlendirilecek.

## Trigger ve fonksiyonlar

- `public` ve `auth` şemalarında trigger yok.
- `public` şemasında fonksiyon yok.

## Storage

- Bucket yok.

## Satır sayıları

| Tablo | Kayıt sayısı |
|---|---:|
| `public.profiles` | 0 |
| `auth.users` | 1 |

## Migration geçmişi

`supabase_migrations.schema_migrations` tablosu bulunamadı.

## Silme / yeniden kurma listesi

- `profiles`: Önerilen şemayla birebir eşleşmediği için ilk migration'da yeniden kurulmalı. Mevcut kayıt sayısı 0 olduğu için veri taşıma riski düşük.
- Eski `auth.users` trigger'ı: yok.
- Eski `public` fonksiyonları: yok.
- Storage bucket: yok.

Onay: Gamze Nur Aslan, 2026-10-21