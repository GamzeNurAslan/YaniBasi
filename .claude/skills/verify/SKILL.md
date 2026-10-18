---
name: verify
description: Projenin gerçek kalite kapılarını (format, analyze, test, pgTAP, Supabase doğrulaması, gizli bilgi taraması, log kuralı, kod kalıpları, tasarım yasakları, atdd kapsamı) mevcut dal üzerinde çalıştırır ve her kapı için PASS/FAIL/N/A raporlar. /durum, /bitir ve K maddeleri push'tan önce bunu kullanır. Kod yazmaz veya düzeltmez.
argument-hint: "(boş = mevcut dal, origin/main'e göre)"
---

# /verify — yalnızca kalite kapıları

Argüman: `$ARGUMENTS`

## Kurallar

- Hiçbir kapı, gerçekten bir komut çalıştırılmadan PASS sayılmaz. Çalıştırılamayan kapı **INCONCLUSIVE** yazılır.
- Komutlar CI ile aynıdır: `.github/workflows/ci.yml` dosyasını oku ve oradaki komutları birebir kullan.
- Bu skill kod düzeltmez. Kırmızı kapı varsa raporlar; düzeltme `/durum` veya kullanıcının işidir.

## Kapsam

`git fetch origin` ve değişen dosyalar: `git diff --name-only origin/main...HEAD` + `git status --short`.

## Kapılar

| # | Kapı | Komut / yöntem | N/A ne zaman |
|---|---|---|---|
| 1 | Dosyalar yerinde | `git status --short`; atdd ve plandaki dosyalar diskte var mı | — |
| 2 | Bağımlılıklar | `flutter pub get` | — |
| 3 | Biçim | `dart format --output=none --set-exit-if-changed lib test` (+ `integration_test` varsa) | — |
| 4 | Statik analiz | `flutter analyze` → "No issues found!" | — |
| 5 | Birim + widget testleri | `flutter test` → hepsi geçti; sayıyı yaz | — |
| 6 | Supabase | `.claude/skills/supabase-check/SKILL.md` | Supabase'e dokunan değişiklik yoksa |
| 7 | Yetkilendirme matrisi | Yeni/değişen kullanıcı tablosu varsa `.claude/skills/authz-test/SKILL.md` adım 1–2 | Tablo değişmediyse |
| 8 | Gizli bilgi | `gitleaks detect --no-banner --redact --source .` (kuruluysa) **ve** her durumda: `git grep -nE "sb_secret_|service_role|eyJhbGciOi|SUPABASE_SERVICE" -- . ':!*.md'` ve `git ls-files | grep -E "\.env\.(local|demo)\.json$"` → boş olmalı | — |
| 9 | Log kuralı | `git grep -nE "\bprint\(|debugPrint\(" -- lib` → boş; `git grep -n "log(" -- lib` sonuçlarında ölçüm/not/e-posta/token değişkeni yok | `lib` değişmediyse |
| 10 | Kod kalıpları | `git grep -n "supabase_flutter" -- lib` → yalnızca `lib/features/*/data/`, `lib/core/supabase/`, `lib/app/bootstrap.dart`; `git grep -n "DateTime.now()" -- lib` → yalnızca `lib/core/time/clock.dart`; `git grep -n "select('\*')" -- lib` → boş; `git grep -nE "toIso8601String\(\)" -- lib` sonuçlarında `date` kolonu yok | `lib` değişmediyse |
| 11 | Tasarım yasakları | [docs/ui/tasarim-kurallari.md §6](../../../docs/ui/tasarim-kurallari.md#6-kontrol): `git grep -nE "Colors\.(purple|deepPurple|indigo|pink)|fromSeed|Gradient\(|BackdropFilter|ImageFilter\.blur|Icons\.(auto_awesome|smart_toy|psychology)" -- lib` → boş; `git grep -n "Color(0x" -- lib ':!lib/app/theme.dart'` → boş; arayüz metinlerinde "AI", "yapay zekâ", "akıllı öneri" yok | `lib` değişmediyse |
| 12 | Tıbbi sınır | Değişen arayüz metinlerinde "normal", "yüksek", "riskli", "tehlikeli değer" gibi yorum yok; sağlık değerleri renklendirilmemiş ([content-strategy §5](../../../docs/content-strategy.md#5-tıbbi-sınırlar)) | Arayüz metni değişmediyse |
| 13 | ATDD kapsamı | `docs/planlar/<kişi>/atdd/<ID>.md` varsa: her AC ve her sözleşme satırı için en az bir test var mı (test adıyla eşle) | atdd dosyası yoksa (gerekçesini yaz) |
| 14 | Plan ve günlük | Görev `[~]`, kabul ölçütleri işaretli, `gunluk.md` en üstte yeni girdi | K maddesi dışı belge görevlerinde de uygulanır |
| 15 | İnsan onayı | Her zaman **BEKLİYOR**: PR'daki gözden geçirici onaylar | — |

Makinede Flutter 3.47.7 yoksa 2–5. kapılar için `.claude/CLAUDE.md` "Ortam" bölümündeki kopya yöntemini kullan ve rapora yaz.

## Rapor

```markdown
## Doğrulama — <dal> (<tarih>)
| # | Kapı | Sonuç | Kanıt |
|---|---|---|---|
| 1 | Dosyalar | PASS | … |
…
| 15 | İnsan onayı | BEKLİYOR | Gözden geçirici: … |

AC → test eşlemesi: AC-1 → test/unit/... ✓ …
```

Raporu kullanıcıya göster; `/durum` veya `/bitir` içinden çağrıldıysa PR açıklamasının "Nasıl test edildi?" bölümüne özetini koy. Herhangi bir kapı FAIL ise push önerme.
