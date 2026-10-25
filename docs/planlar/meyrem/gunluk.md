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

## 2026-10-25 · Birleştirme (G1.2, GC0.1, BY2.3, GC1.2) · chore/birlestirme-g1-gc-by2
- **Yapılan:** PR'ı açılmamış dört dal (`chore/g1-uygulama-kimligi`, `chore/gulbahar-baslangic`, `docs/by2-esik-teyidi`, `feature/gc1-gorunumler`) tek dalda merge commit'leriyle birleştirildi; her görevin `<ID>:` commit'i squash mesajında kalır. Ayrıca #8 (`feature/bt1-auth`) dalından commit'lenmiş `supabase/.temp/` (yerel `start-secrets/.../docker.env` dahil) ve `supabase/.branches/` çıkarıldı, `supabase/.gitignore` eklendi (#7 ile aynı içerik).
- **Testler:** Yerel sürüm farkı nedeniyle kopyada doğrulandı (Flutter 3.44.7; yalnızca kopyada SDK `^3.12.0`, `intl` `^0.20.2`): `dart format` → değişiklik yok; `flutter analyze` → No issues found; `flutter test` → 58/58 geçti. Kesin kanıt CI'dır.
- **Sorun / karar:** Karar notu: GC1.2 ile G1.1 çakışmasında `lib/app/theme.dart` ve `lib/core/widgets/app_card.dart` için GC1.2 sürümü alındı — ANA-PLAN'a göre dosya sahibi Gülbahar, renk rolleri `tasarim-kurallari.md` ile birebir (main'deki sürümde `primaryContainer`/`surfaceContainerHighest` kurala aykırıydı), `AppColors`/`buildAppTheme()` adları korundu; main'deki ikonlu `AppCard` hiçbir yerde kullanılmıyordu. Geçici `lib/core/constants/disclaimers.dart` silindi, görünümler G1.1'in `lib/features/content/domain/disclaimers.dart` dosyasını kullanıyor (profildeki genel uyarı metni G1.1 sürümüne döndü). Karar notu: #8'deki `docker.env` içindeki JWT secret Supabase CLI'nın herkesçe bilinen varsayılan değeri, URL Docker iç adresi; gerçek anahtar sızmadı, anahtar yenilemeye gerek yok.
- **Sıradaki:** Planımdaki sıradaki iş (`/durum meyrem`)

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
