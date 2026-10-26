# Meyrem Şenge — Günlük

En yeni girdi en üstte. Biçim:

```markdown
## YYYY-AA-GG · <ID> · <dal>
- **Yapılan:** …
- **Testler:** `flutter test` → N/N geçti; `supabase test db` → …
- **Sorun / karar:** … (yoksa "Yok")
- **Sıradaki:** <ID>
```

---

## 2026-10-26 · M2.2 · chore/m2-ci-veritabani
- **Yapılan:** `ci.yml`'e `database` işi (CLI 2.122.0, `dorny/paths-filter`; `supabase db start` + `supabase test db`) eklendi; dal M1 dalının üstüne alınıp push edildi.
- **Testler:** CI `database` işi yeşil (24/24). Bilerek `020-profiles` içindeki bir beklenen değer bozuldu → `database` işi kırmızı ("Failed 1/19 subtests", run 40301007205); geri alındı → yeşil (run 40301405275). `flutter` işi bu dalda kırmızı: `lib/main.dart` içindeki `ColorScheme.fromSeed` tasarım yasağı adımına takılıyor; bu #7 tabanında G1.1 temasının olmamasından, M1/M2 değişikliğiyle ilgisi yok, main'e rebase sonrası kaybolması beklenir.
- **Sorun / karar:** `supabase db start` bu CLI sürümünde migration'ları uyguladı (devir notundaki çekince gerekmedi). Gamze'den `database` işini zorunlu status check yapması istenecek (dal koruması onun).
- **Sıradaki:** #7 birleşince M1 ve M2 dallarını `rebase --onto origin/main`; PR'lar; M1.3.

## 2026-10-25 · M1.1, M1.2 · feature/m1-profiles-rls
- **Yapılan:** BT1.2 dalının (`feature/bt1-profiles-tablosu`, PR #7) üstüne yazıldı: `supabase/tests/database/` altında `000-setup-tests-hooks.sql` (basejump yardımcıları 0.0.6 gömülü), `001-smoke`, `010-rls-enabled`, `020-profiles` (19 test), test klasörü README'si; `20261025120000_rls_profiles.sql` (grant + `profiles_select_own`, `profiles_update_own`).
- **Testler:** 2026-10-26, Wi-Fi'de `supabase db reset && supabase test db` → 4 dosya, 24/24 geçti (000: 1, 001: 3, 010: 1, 020: 19); ikinci üst üste çalıştırma da 24/24 (iz bırakmıyor). `supabase start` ilk kez ~4,9 dk sürdü. İlk çalıştırmada iki hata çıktı, ikisi de düzeltildi: (1) `000-setup-tests-hooks.sql` TAP planı üretmediği için pg_prove "No plan found" verdi → dosyanın sonuna `plan(1)` + `has_function('tests','create_supabase_user',…)` bloğu eklendi (plan M1.1 adım 1'deki "tek testlik doğrulama bloğu" da buydu); (2) `020-profiles` `plan(20)` diyordu ama dosyada 19 doğrulama var → plan 19 yapıldı; hiçbir doğrulama silinmedi/zayıflatılmadı, sayım hatası idi.
- **Sorun / karar:** Karar notu: dbdev yerine yardımcı SQL'i (basejump 0.0.6, MIT) gömdüm; dbdev her çalıştırmada ağ ister. Karar notu: Test klasörü açıklaması `supabase/tests/database/README.md`'de (`supabase/README.md` BT1.1'in dosyası, henüz yok); BT1.1 bitince oraya bağlantı eklenir. Dal PR #7'nin üstünde; #7 birleşince `git rebase --onto origin/main <eski-bt-ucu>` ile main'e taşınacak.
- **Sıradaki:** PR (#7 birleşmediği için `feature/bt1-profiles-tablosu` tabanına), ardından M2.2.

## 2026-10-18 · Proje temeli kuruldu · main (ekip kuralı öncesi, izinli doğrudan push)
- **Yapılan:**
  - Açık sorular Q1–Q16 karara bağlandı → `docs/open-questions.md` artık karar kaydı; ADR'ler ve konu belgeleri `Accepted`.
  - 5 kişisel plan (140 görev, haftalık K maddeleri, P/S koşullu paketler) ve 5 günlük; bağımlılıklar betikle denetlendi (eksik bağımlılık yok, döngü yok).
  - `.claude/`: `CLAUDE.md`, `/durum` ve yetkin360'tan uyarlanan `/atdd`, `/threat-model`, `/authz-test`, `/supabase-check`, `/verify`, `/red-team`, `/bitir`, `/handoff`; `rules/` altında flutter, tasarım, veritabanı, güvenlik, test kuralları.
  - `.github/`: CI (format, analyze, test), PR şablonu, `pre-push` kancası; `.gitattributes` (kanca LF kalsın).
  - Tasarım kuralları ve yumuşak palet: `docs/ui/tasarim-kurallari.md` (mor tonlar, degrade, yapay zekâ çağrıştıran tasarım yasak).
  - ANA-PLAN §9: Expo açıklaması kaldırıldı, telefonda çalıştırma/gösterim/APK rehberi yazıldı. README baştan yazıldı.
  - Düzeltmeler: release manifestine INTERNET izni, uygulama etiketi "Yanıbaşı", bozuk widget testi, `.env.example.json`, `.gitignore`; `linux/`, `macos/`, `windows/`, `web/` silindi; `lib/main.dart` yalnızca biçimlendirildi (CI format kontrolü için).
- **Testler:** Bu makinede Flutter 3.44.7 olduğu için repo kopyasında (SDK kısıtı yalnızca kopyada `^3.12.0`): `dart format` temiz, `flutter analyze` → No issues found, `flutter test` → 1/1 geçti. Kesin kanıt CI'dır (Flutter 3.47.7).
- **Sorun / karar:** Karar notu: hata rengi paletinde yoktu → `#9C4A3F` (yumuşak kiremit) eklendi; `#407C87` küçük metinde kontrastı sınırda olduğu için yalnızca büyük/kalın metin ve ikonda.
- **Sıradaki:** M0.1

## 2026-10-18 · — · —
- **Yapılan:** Plan oluşturuldu (2026-10-18): [plan.md](plan.md).
- **Testler:** —
- **Sorun / karar:** Yok
- **Sıradaki:** M0.1
