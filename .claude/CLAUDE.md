# Yanıbaşı — Proje kuralları (Claude Code ve ekip için)

Yanıbaşı, Flutter + Supabase ile yazılan bir gebelik takip uygulamasıdır. 4 kişilik öğrenci ekibi, 7 hafta. **Okul projesidir, gerçek kullanıcıya açılmaz, yalnızca sentetik (uydurma) veri kullanılır.** Hedef platform Android.

## Belge haritası

| Ne arıyorsun? | Nereye bak |
|---|---|
| Kimin hangi işi yaptığı, sıradaki iş | `docs/planlar/<kisi>/plan.md` (gamze, busra-tiras, busra-yasar, meyrem; gulbahar'ın görevleri devredildi) |
| Ekip takvimi, kilometre taşları, ortak dosya sahipleri | `docs/planlar/ANA-PLAN.md` |
| Kod nasıl yazılır (model, repository, controller, test, migration) | `docs/kod-kaliplari.md` — **yeni dosya yazmadan önce oku** |
| Mimari, dizin ağacı, rotalar | `docs/architecture.md` |
| Tablolar, tarih/gebelik hesabı | `docs/data-model.md` |
| RLS, anahtarlar, rıza, log kuralları | `docs/security-and-privacy.md` |
| Test kimlikleri (U/W/R/E) | `docs/testing-strategy.md`, `docs/security-and-privacy.md §13` |
| Kararlar | `docs/adr/`, `docs/open-questions.md` (karar kaydı) |
| Renkler, biçim, tasarım yasakları | `docs/ui/tasarim-kurallari.md` |

## Kurallar (pazarlıksız)

1. **`main` dalına doğrudan push YOK**, merge YOK, force push YOK. Her iş planda yazan dalda yapılır ve PR ile birleşir. Kendi dalında yalnızca `git push --force-with-lease` kullanılabilir.
   - **PR'ı sahibi birleştirir, kimse kimseyi beklemez.** Push'tan hemen sonra PR açılır ve CI yeşil olunca PR sahibi kendisi squash ile birleştirir (`gh pr merge --squash --delete-branch`). Gözden geçirici onayı beklenmez.
   - **Çakışma varsa birleştirme:** önce `git fetch && git merge origin/main`, çakışmayı çöz, `/verify` çalıştır, push et. Çakışma yoksa doğrudan birleştir. CI kırmızıysa düzelt, birleştirme.
   - **İstisna — CI çalışmıyorsa (GitHub faturalandırma/ödeme sorunu, 2026-11-24, karar: Meyrem):** `gh pr checks` çıktısında işler 2-3 saniyede kırmızıdır ve ek açıklama "The job was not started because recent account payments have failed or your spending limit needs to be increased" der. Bu, kodun hatası değildir; CI beklenmez. Çakışma yoksa (`gh pr view <no> --json mergeable` → `MERGEABLE`) PR sahibi **CI'sız** squash ile birleştirir. Şartlar: push'tan önce yerelde `dart format lib test`, `flutter analyze` ve `flutter test -j 12` (≈1,5 dk; `-j 12` olmadan ≈7 dk) yeşil olmalı, `supabase/` değiştiyse `supabase db reset && supabase test db` de; sonuç PR açıklamasına ve günlüğe yazılır. İşler gerçekten çalışıp **testten kırmızı** dönüyorsa bu istisna geçerli değildir, düzelt. Çakışma varsa yukarıdaki kural aynen sürer.
   - Birleştirmeden sonra: `git switch main && git pull`; planda görevi `[x]` yap (sonraki küçük PR'da).
   - `/red-team` isteğe bağlıdır; riskli işlerde (RLS, auth, sağlık verisi) birleştirmeden önce kendin çalıştır. Gözden geçirici sonradan bulgu açarsa düzeltmesi yeni PR ile yapılır.
2. Her görevden önce: `git switch main && git pull && git switch -c <plandaki dal>`.
3. Push'tan önce: `dart format lib test`, `flutter analyze`, `flutter test`. `supabase/` değiştiyse ek olarak `supabase db reset && supabase test db`.
4. Commit ve PR başlığı `<ID>: <özet>` biçimindedir (örn. `BT1.3: Auth repository ve controller`). Birleştirme squash ile yapılır; `/durum` biten işi bu başlıktan anlar.
5. Repoya secret, şifre, `service_role`/secret key, `.env.*.json` dosyası, gerçek kişisel veya sağlık verisi girmez.
6. **Sağlık verisi loglanmaz:** ölçüm değeri, not, soru, tarih, e-posta, token `print`/`debugPrint`/`log` ile yazılmaz. Kullanıcıya `e.toString()` gösterilmez; `userMessageOf(error)` kullanılır.
7. `docs/kod-kaliplari.md` içindeki kalıplara uyulur: view/screen ayrımı, elle yazılmış modeller, `guardSupabase`, `clockProvider` (doğrudan `DateTime.now()` yok), `CalendarDate` (date kolonlarında `toIso8601String()` yok).
8. `SupabaseClient` **yalnızca** `lib/features/*/data/` altında kullanılır. Ekranlar ve controller'lar Supabase'i doğrudan çağırmaz.
9. Uygulanmış (main'e birleşmiş) migration dosyası değiştirilmez; düzeltme yeni migration ile yapılır. Tablo migration'ı (`*_create_*`) Büşra Tıraş'ın, RLS migration'ı (`*_rls_*`) Meyrem'indir; sahibi yapamıyorsa başkası devralabilir (`docs/planlar/ANA-PLAN.md §2.1`).
10. Paket yalnızca planda o paketi ekleyen görevde eklenir (`flutter pub add …`).
11. Yalnızca kendi `plan.md` ve `gunluk.md` dosyanı düzenle. `ANA-PLAN.md` kilometre taşlarını yalnızca Gamze işaretler.
    - **Devralma:** bir iş, sahibi yapamadığı için bekliyorsa herkes `/durum <isim> <ID>` ile devralabilir; o görevin satırı sahibinin planında da işaretlenir (`docs/planlar/ANA-PLAN.md §2.1`).
    - **İstisna — Meyrem (proje yöneticisi):** Meyrem'in bütün dosyalara, planlara, günlüklere ve `ANA-PLAN.md` kilometre taşlarına erişimi ve düzenleme yetkisi vardır; onun adına çalışan Claude Code da bu dosyaları düzenleyebilir. Bu, kural 1 (main'e doğrudan push yok, PR ile birleşir) ve kural 5'i (secret yok) kaldırmaz.
12. **Tasarım:** renkler yalnızca `AppColors` / `colorScheme` rollerinden ([docs/ui/tasarim-kurallari.md](../docs/ui/tasarim-kurallari.md)). Mor/eflatun/lavanta/indigo tonlar (`AppColors.rose` dışında), `ColorScheme.fromSeed`, degrade, cam/bulanıklık/parlama efekti, yapay zekâ çağrıştıran ikonlar (`Icons.auto_awesome`, `smart_toy`, `psychology`) ve "AI / yapay zekâ / akıllı öneri" ifadeleri **yasak**. Sağlık değerleri renklendirilmez.
13. Belgede olmayan bir karar gerekiyorsa ADR'lerle tutarlı seçeneği seç ve günlüğe "Karar notu" olarak yaz. Kararı sessizce değiştirme.

## Komutlar

| Komut | Ne yapar |
|---|---|
| `/durum <isim>` | Kişinin sıradaki uygun işini baştan sona yapar (ATDD → test → kod → doğrulama → öz-inceleme → plan/günlük → push → PR bağlantısı) |
| `/durum <isim> <ID>` | O görevi, kimin planında olursa olsun devralıp aynı akışla yapar |
| `/durum` | Ekibin ilerleme özeti; hiçbir şeyi değiştirmez |
| `/atdd <ID>` | Görevi koda başlamadan kabul ölçütlerine ve "hangi durumda ne döner" sözleşmesine çevirir → `docs/planlar/<kişi>/atdd/<ID>.md` |
| `/threat-model <ID>` | Kötüye kullanım senaryolarını test edilebilir güvenlik kabul ölçütlerine (AC-S) çevirir |
| `/authz-test <tablo>` | İki kullanıcılı yetkilendirme matrisini (R1–R16) pgTAP'ta denetler, yerel Supabase'de gerçek istekle sınar |
| `/supabase-check` | Migration yerelde kuruluyor mu, kolon adları eşleşiyor mu, gerçek istek çalışıyor mu, bulutta uygulanmış mı |
| `/verify` | Bütün kalite kapıları: format, analyze, test, pgTAP, gizli bilgi, log, kod kalıpları, tasarım yasakları, ATDD kapsamı |
| `/red-team <dal veya PR no>` | Birleştirmeden önce bağımsız inceleme; gözden geçiricinin GitHub'a yapıştıracağı bulgu listesi ve karar |
| `/bitir` | `/durum` dışında yapılan işi kapatır: doğrular, planı ve günlüğü günceller, kendi dalına push eder |
| `/handoff` | Yarım işi devretmek için `docs/planlar/<kişi>/devir.md` yazar |

Tanımlar `.claude/skills/<komut>/SKILL.md` içinde. Dosya türüne göre otomatik yüklenen kurallar `.claude/rules/` altında (flutter, tasarım, veritabanı, güvenlik, test).

## Ortam

- Herkes **Flutter 3.47.7 stable** kullanır (Dart 3.13). Proje boyunca sürüm yükseltilmez; 3.50'ye geçilmez.
- Başka projeler için farklı Flutter sürümü gerekiyorsa FVM veya ayrı bir Flutter klasörü kullanılır. Global Flutter'ı başka bir projenin isteğiyle değiştirme.
- Yapılandırma: kökte `.env.example.json` (commit'lenir) → `.env.local.json` olarak kopyalanır (commit'lenmez). Çalıştırma: `flutter run --dart-define-from-file=.env.local.json`. Emülatör + yerel Supabase için URL `http://10.0.2.2:54321`.
- Git kancası: `git config core.hooksPath .github/hooks` (bir kez).
- **Makinede Flutter 3.47.7 yoksa** (örn. eski sürüm kuruluysa) doğrulama şöyle yapılır: repoyu geçici bir klasöre kopyala, **yalnızca kopyada** `pubspec.yaml` içindeki SDK kısıtını `^3.12.0` yap, `flutter pub get && dart format --output=none --set-exit-if-changed lib test && flutter analyze && flutter test` çalıştır. Asıl repodaki `pubspec.*` dosyalarına dokunma. Sonucu günlüğe "yerel sürüm farkı nedeniyle kopyada doğrulandı" diye yaz; asıl kanıt CI'dır (CI çalışmıyorsa 1. kuraldaki istisna: yerel doğrulama).
