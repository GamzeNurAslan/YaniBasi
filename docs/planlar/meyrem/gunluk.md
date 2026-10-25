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

## 2026-10-25 · M1.3 (kısmi: adım 1–2) · feature/m1-riza
- **Yapılan:** `consent_texts.dart` (sürüm `2026-10-v1`, metin, onay kutusu etiketi) ve `ConsentView` (işaretsiz kutu, kutu işaretlenene kadar devre dışı "Onayla", "Çıkış yap", öğrenci projesi uyarısı, hata ve gönderiliyor durumları) + 7 widget testi. Bölge `docs/ortam.md`'den (Tokyo).
- **Testler:** `flutter test` → 65/65 geçti; `flutter analyze` → No issues found. Yerel Flutter 3.47.7.
- **Sorun / karar:** M1.3 `[ ]` kaldı: adım 3–5 (`consent_screen`, `redirect.dart`, ProfileView geri alma) BT1.5 ve G1.4'ü bekliyor. Karar notu: Commit başlığı bilerek `M1.3 (kısmi):`; `/durum` `M1.3:` aradığı için görevi bitmiş saymasın. Karar notu: Testlerde 360x640 ve 1.3 yazı ölçeğinde kutu ve düğme ekran dışına kaydığı için `ensureVisible` kullanıldı.
- **Sıradaki:** BT1.5 ve G1.4 birleşince M1.3 adım 3–5.

## 2026-10-25 · Plan dışı: `baslat.bat` · chore/baslat-bat
- **Yapılan:** Kökte tek tıkla başlatıcı `baslat.bat`: [1] geliştirme (yerel Supabase + `.env.local.json`, debug), [2] demo (bulut + `.env.demo.json`, `--release`), [3] görünüm galerisi (`lib/main_gorunumler.dart`, Supabase gerekmez). Flutter 3.47.7 değilse en başta durur; Docker, Supabase CLI, ortam dosyası, cihaz ve cihaz izni için ne yapılacağını yazan hata mesajları var. `.gitattributes`'a `*.bat text eol=crlf` eklendi.
- **Testler:** Gerçek Flutter 3.47.7 ile sürüm kontrolü ve galeri yolu cihaz adımına kadar çalıştı. Cihaz bulundu, `adb reverse`, Supabase başlat/başlamadı, demo dosyası yok/yerel adres ve cihaz izni verilmemiş dalları sahte `flutter`/`adb`/`docker`/`supabase` ile sınandı. Gerçek telefonda ve gerçek yerel Supabase'le henüz denenmedi.
- **Sorun / karar:** Karar notu: gerçek telefon + yerel Supabase'de `.env.local.json` `10.0.2.2` gösteriyorsa `adb reverse tcp:54321` kurulur ve adres `--dart-define=SUPABASE_URL=http://127.0.0.1:54321` ile ezilir (flutter_tools'ta `--dart-define`, dosyadaki aynı anahtardan önceliklidir); dosyada başka adres varsa dokunulmaz. Demo yolu yerel adresli `.env.demo.json`'ı reddeder (ANA-PLAN §9.1). Dış araçlar `call` ile çağrılır; npm'le kurulan `supabase.cmd` aksi halde betiği sessizce bitirir.
- **Sıradaki:** Planımdaki sıradaki iş (`/durum meyrem`)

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
