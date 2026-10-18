---
name: Flutter kuralları
paths:
  - "lib/**/*.dart"
---

# Flutter kodu

Ayrıntı: `docs/kod-kaliplari.md` (yeni dosya yazmadan önce oku).

## Kararlar (tartışma yok, uygula)

- Durum: **Riverpod 3, kod üretimi yok.** Navigasyon: **go_router**. Modeller elle yazılır; `freezed` / `json_serializable` / `build_runner` yok.
- `SupabaseClient` yalnızca `lib/features/*/data/` ve `lib/core/supabase/` altında. Ekran ve controller Supabase'i doğrudan çağırmaz.
- `*_view.dart` Riverpod/Supabase import etmez; veri ve callback'leri parametreyle alır. `*_screen.dart` bağlar.
- Bütün Supabase çağrıları `guardSupabase` içinde; kullanıcıya yalnızca `userMessageOf(error)`.
- "Bugün" ve "şimdi" yalnızca `clockProvider`'dan. `DateTime.now()` yalnızca `lib/core/time/clock.dart`.
- `date` kolonları `CalendarDate.parse/format`; `timestamptz` UTC yazılır (`toUtc().toIso8601String()`), yerel okunur (`toLocal()`).
- Kullanıcıya özel her sağlayıcı `ref.watch(currentUserIdProvider)` çağırır.
- `select('*')` yok; listeler `.order()` + `.limit()`.
- Paket yalnızca planda o paketi ekleyen görevde eklenir.

## Yasak

- `print`, `debugPrint`; `log()` ile ölçüm, not, soru, tarih, e-posta, token yazmak.
- Renk sabitini `lib/app/theme.dart` dışında yazmak (bkz. `.claude/rules/tasarim.md`).

## Doğrulama

`dart format lib test && flutter analyze && flutter test` ya da `/verify`.
