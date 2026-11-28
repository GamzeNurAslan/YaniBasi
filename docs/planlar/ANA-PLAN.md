# Yanıbaşı — Ana Plan

- **Son güncelleme:** 2026-11-01
- **Koordinatör:** Gamze Nur Aslan. Hafta kilometre taşlarını o işaretler.
- **Kişisel planlar:** [Gamze](gamze/plan.md) · [Büşra Tıraş](busra-tiras/plan.md) · [Büşra Yaşar](busra-yasar/plan.md) · [Meyrem](meyrem/plan.md) · [Gülbahar (görevleri devredildi)](gulbahar/plan.md)
- **Günlükler:** her kişinin klasöründeki `gunluk.md`
- **Kararlar:** [docs/adr/](../adr/) · **Kod kalıpları:** [docs/kod-kaliplari.md](../kod-kaliplari.md) · **Kapsam:** [docs/mvp-scope.md](../mvp-scope.md)

---

## 1. Bu planlar nasıl kullanılır?

1. Her kişi yalnızca **kendi** `plan.md` ve `gunluk.md` dosyasını düzenler. Böylece birleştirme çakışması olmaz.
2. Claude Code'da **`/durum <isim>`** yazın (örn. `/durum meyrem`, `/durum büşra t`). Komut şunları yapar:
   - O kişinin planında birleşmiş işleri `[x]` yapar.
   - Bağımlılıkları tamamlanmış ilk işi seçer, doğru dalı açar ve işi plandaki adımlara göre yapar.
   - Testleri çalıştırır, planı ve günlüğü günceller, commit'ler ve dalı push eder.
   - PR bağlantısını verir.
   - Ek açıklama gerekmez. Komut tanımı: [.claude/skills/durum/SKILL.md](../../.claude/skills/durum/SKILL.md).
3. **`/durum`** (isimsiz) yazılırsa herkesin ilerleme özeti gösterilir.
   Diğer komutlar:

   | Komut | Ne yapar |
   |---|---|
   | `/durum <isim>` | Kişinin sıradaki uygun işini baştan sona yapar (ATDD → test → kod → doğrulama → öz-inceleme → plan/günlük → push → PR bağlantısı) |
   | `/durum <isim> <ID>` | O görevi, kimin planında olursa olsun devralıp yapar ([§2.1](#21-devralma-kuralı)) |
   | `/durum` | Ekibin ilerleme özeti; hiçbir şeyi değiştirmez |
   | `/atdd <ID>` | Görevi koda başlamadan kabul ölçütlerine ve "hangi durumda ne döner" sözleşmesine çevirir → `docs/planlar/<kişi>/atdd/<ID>.md` |
   | `/threat-model <ID>` | Kötüye kullanım senaryolarını test edilebilir güvenlik kabul ölçütlerine (AC-S) çevirir |
   | `/authz-test <tablo>` | İki kullanıcılı yetkilendirme matrisini (R1–R16) pgTAP'ta denetler, yerel Supabase'de gerçek istekle sınar |
   | `/supabase-check` | Migration yerelde kuruluyor mu, kolon adları eşleşiyor mu, gerçek istek çalışıyor mu, bulutta uygulanmış mı |
   | `/verify` | Bütün kalite kapıları: format, analyze, test, pgTAP, gizli bilgi, log, kod kalıpları, tasarım yasakları, ATDD kapsamı |
   | `/red-team <dal veya PR no>` | Birleştirmeden önce bağımsız inceleme; gözden geçiricinin GitHub'a yapıştıracağı bulgu listesi ve karar |
   | `/bitir` | `/durum` dışında yapılan işi kapatır: doğrular, planı ve günlüğü günceller, kendi dalına push eder |
   | `/handoff` | Yarım işi devretmek için `docs/planlar/<kişi>/devir.md` yazar |

4. İş işaretleri:
   - `[ ]` yapılacak
   - `[~]` artık yazılmaz; açık PR `gh pr list` ile görülür
   - `[x]` `main` dalına birleşti
   - `[-]` iptal edildi (nedeni günlükte yazar) veya başka plana devredildi (satırda yazar)
5. Her **"K"** maddesi bir kontrol maddesidir. Birkaç iş bittikten sonra, yapılanların gerçekten çalıştığı `main` üzerinde doğrulanır.

## 2. Herkes için zorunlu kurallar

- **`main` dalına doğrudan push YOK.** Her görev planda yazan dalda yapılır ve PR ile birleştirilir.
- **CI yeşil olunca PR'ı sahibi squash ile birleştirir, onay beklenmez** ([.claude/CLAUDE.md](../../.claude/CLAUDE.md) kural 1). Gözden geçirici sonradan bulgu açarsa düzeltme yeni PR ile yapılır.
- PR başlığı görev kimliğiyle başlar: `BT1.3: Giriş ve kayıt controller'ları`.
- Push'tan önce: `dart format lib test`, `flutter analyze`, `flutter test`. Migration değiştiyse `supabase db reset && supabase test db`.
- Repoya **gerçek kişisel veya sağlık verisi, şifre, secret/service_role anahtarı girmez.** `.env.*.json` dosyaları commit'lenmez.
- Uygulanmış migration dosyası değiştirilmez; düzeltme yeni migration ile yapılır.
- Takıldığında günlüğüne yaz ve ekip kanalına sor. Kararı sessizce değiştirme; değişiklik gerekiyorsa ilgili ADR'yi güncelleyen bir PR aç.

### 2.1 Devralma kuralı

Bir iş, sahibi şu an yapamadığı için bekliyorsa **sormadan ve onay beklemeden** başkası yapabilir. Amaç: kimsenin boş yere beklememesi.

1. `/durum <adın> <ID>` çalıştır; komut görevin başlanmış olup olmadığına (açık PR, uzak dal) bakar ve dalı hemen push eder, böylece aynı işi ikinci kişi almaz. Kimseye haber vermek gerekmez.
2. Kimlik, dal adı ve adımlar **değişmez**; başkalarının bağımlılık satırları böylece çalışmaya devam eder. Uzak dalda yarım iş varsa üstüne devam edilir, silinmez.
3. Görevin satırına sahibinin planında `(devralındı → <ad>, <tarih>)` yazılır ve işaret orada güncellenir. ATDD dosyası görevin planının klasöründe kalır, günlük girdisi işi yapanın günlüğüne yazılır.
4. Migration ve RLS görevleri de devralınabilir. Tablo veya RLS görevinde `/supabase-check` ve `/authz-test` zorunludur.
5. Devredilemeyenler:
   - Buluta `supabase db push` yalnızca Büşra Tıraş veya Gamze'dedir.
   - İçerik incelemesini metnin yazarı yapamaz.
   - Paket kararlarını ve kilometre taşlarını Gamze verir; Gamze yoksa Meyrem verir.
6. İşi yarım bırakan `/handoff` ile devir notu yazar.

Ekibi ilgilendiren haberler planların başındaki `**Duyuru**` satırına yazılır; `/durum <isim>` bunları gösterir.

### 2.2 Gülbahar'ın görevlerinin dağılımı

2026-11-01 tarihinde Gülbahar'ın açık görevleri aşağıdaki gibi dağıtıldı. **Kimlikler değişmedi**, görevler yeni sahibin planındadır. Dağılımda iki ilke izlendi: ardışık işler tek kişide toplanır, kalan yük dengelenir. Bunun için BT4.3 de Büşra Tıraş'tan Büşra Yaşar'a geçti; randevu modelleri ayrı PR oldu (BT4.M; ölçüm modeli BT3.2 ile birleşti); içerik incelemesi G3.R olarak açıldı.

| Yeni sahip | Görevler | Neden |
|---|---|---|
| Gamze | GC3.1, GC3.2, GC5.1, GC7.2, G3.R | Seriler (G3.2) → liste → grafik; rapor verisi (G5.1) → önizleme; APK → Release (G7.3) |
| Büşra Tıraş | GC6.1, GC7.1 | Bütün ekranları bağlayan kişi; cila → son düzenlemeler |
| Büşra Yaşar | BT4.M, GC4.1, GC4.3, BT4.3, GC6.2, GC7.3 | Modeller → sorular görünümü → randevu görünümleri; hazırlık listesi şablondan ekrana; fonksiyonel test → cihaz testi; görseller → kullanıcı rehberi |
| Meyrem | GC4.2, GC5.2 | Aynı dosyalara dokunan M4.2 ve M5.1 ile devirsiz |

Kalan yük yaklaşık olarak (S ve P dahil; süresi "hafta boyunca" olan G6.2 ve M6.2 hariç): Gamze 75, Büşra Tıraş 79, Büşra Yaşar 81, Meyrem 79 saat. GC K maddelerinin denetimleri yeni sahiplerin K maddelerine katıldı.

## 3. Takvim (öneri — Gamze ilk gün teyit eder)

| Hafta | Tarih | Hedef |
|---|---|---|
| 0 | 19 Ekim (ilk gün) | Kurulum, ilk PR, GitHub ve Supabase ayarları |
| 1 | 19–25 Ekim | Çalışan temel uygulama: auth, profil, rıza, profil RLS |
| 2 | 26 Ekim – 1 Kasım | Gebelik takibi ve haftalık içerik |
| 3 | 2–8 Kasım | Sağlık günlüğü ve kilo grafiği |
| 4 | 9–15 Kasım | Randevular, hatırlatma, hazırlık listesi |
| 5 | 16–22 Kasım | Kapı kontrolü, randevuya hazırlık ve PDF rapor |
| 6 | 23–29 Kasım | Entegrasyon, test, hata düzeltme |
| 7 | 30 Kasım – 6 Aralık | Final, APK, sunum |

Flutter 3.50 Kasım 2026'da çıkacak. Proje boyunca **Flutter 3.47.7**'de kalınır ve sürüm yükseltilmez.

## 4. Hafta kilometre taşları (Gamze, haftalık demo sonunda işaretler)

### Hafta 0
- [x] Herkes Flutter 3.47.7 kurdu, `flutter test` yerelde geçiyor
- [x] Herkesin ilk PR'ı (günlük başlangıcı) birleşti
- [-] GitHub: `main` dal koruması açık (PR zorunlu, 1 onay, CI `flutter` işi zorunlu) (Grup kararıyla etkinleştirilmedi; PR’lar bireysel kontrol edilerek birleştirildi. GitHub Actions kotası bittiği için yerel doğrulama ve inceleme kuralı uygulandı.)
- [x] Mevcut Supabase şeması dökümlendi, temizlik kararı verildi (G0.4)

### Hafta 1: Çalışan temel uygulama
- [x] Demo: kayıt → giriş → açık rıza → profil → ana sayfa
- [x] Demo: şifre sıfırlama kodla çalışıyor (yerelde)
- [x] Kanıt: `profiles` pgTAP testleri yeşil; B, A'nın profilini okuyamıyor ve değiştiremiyor
- [x] Release APK, Supabase'e bağlanabiliyor

### Hafta 2: Gebelik takibi
- [x] Demo: gebelik bilgisi girilir; hafta+gün, trimester, kalan gün, TDT görünür
- [x] Demo: haftalık içerik ve takvim, aynı hesaplamayla tutarlı
- [x] Kanıt: `gestational_age` birim testleri ve `pregnancies` pgTAP testleri yeşil; CI veritabanı işi çalışıyor

### Hafta 3: Sağlık günlüğü
- [x] Demo: dört ölçüm türü eklenir, düzenlenir, silinir
- [x] Demo: geçmiş listesi ile kilo grafiği aynı veriyi gösteriyor
- [x] Kanıt: `health_measurements` pgTAP (bileşik FK dahil) yeşil
- [x] Paket S (belirti günlüğü): yapıldı / yapılmadı (karar günlükte)
  - **Karar (2026-11-01, Meyrem):** **yapılacak.** Koşul sağlandı (BY3.1, BT3.2, M3.1 birleşti); 4 Kasım beklenmedi. Görevler: BT3.4 → M3.3 → BT3.5 ← BY3.2. Kutu, özellik `main`'de çalışınca `[x]` olur.

### Hafta 4: Randevular
- [x] Demo: randevu + sorular + not; hatırlatma gerçek Android cihazda geliyor; izin reddinde uygulama çalışıyor
- [x] Demo: hastane çantası listesi işaretleniyor; uygulama yeniden açılınca veriler yerinde
- [x] Kanıt: `appointments`, `appointment_questions`, `checklist_progress` pgTAP yeşil

### Hafta 5: Hazırlık ve rapor
- [x] **Kapı kontrolü yapıldı (G5.0):** PDF ☒ yapılacak ☐ ertelendi (2026-11-05, kanıt: E1–E8 geçti, `supabase test db` 208/208, CI yeşil)
- [x] Demo: soru ve not hazırlanır; (kapı geçildiyse) kayıt seçilir, PDF oluşturulur, paylaşımı kullanıcı başlatır (G5.K: rapor oluşturma ve kullanıcı onaylı paylaşım testlerle doğrulandı)
- [x] Kanıt: rapor yalnızca oturumdaki kullanıcının verisini içeriyor (M5.2; A→B rapor izolasyonu testi geçti)

### Hafta 6: Entegrasyon
- [x] Uçtan uca test E1–E8 geçiyor (G6.1, yerel Supabase + emülatör)
- [x] Güvenlik matrisi R1–R16 çalıştırıldı, kritik bulgu yok (M6.1; 11 dosya, 224 pgTAP testi geçti)
- [x] Bilinen kritik/yüksek hata yok (GitHub Issues; G6.2 triyajı)

### Hafta 7: Final
- [x] Kurulum rehberi, kullanıcı rehberi, güvenlik raporu, mimari belgesi güncel
- [x] Demo veritabanında yalnızca sentetik veri var
- [x] Release APK gerçek cihazda kuruldu ve E1–E8 elle denendi
- [x] `v1.0.0` etiketi ve GitHub Release

## 5. Haftalık iş sırası ve bağımlılıklar

Oklar "önce bu birleşmeli" anlamına gelir. `/durum` komutu bağımlılığı birleşmemiş işi atlar ve bir sonrakini seçer.

**Hafta 0–1**

```text
X0.1 (herkes: kurulum + ilk PR)
G0.2 GitHub ayarları   G0.3 Supabase erişimi → G0.4 şema dökümü
G1.1 iskelet ──┬→ G1.2 uygulama kimliği
               ├→ G1.3 test yardımcıları
               ├→ GC1.1 bileşenler → GC1.2 görünümler ─┐
               ├→ BT1.3 auth repository ──────────────┼→ BT1.4 auth ekranları → G1.4 yönlendirme
               └→ BY1.2 içerik şeması                  │
GC1.2 → BY1.1 başlangıç formu (görünüm)               │
BT1.1 yerel Supabase → M1.1 pgTAP altyapısı            │
G0.4 + BT1.1 → BT1.2 profiles tablosu → M1.2 profiles RLS → BT1.5 profil verisi (+ GC1.2) → M1.3 rıza ekranı (+ G1.4)
BT1.2 → BT1.6 buluta ilk uygulama        BT1.5 → M1.4 iki hesapla çapraz test
GC1.0 ekran akışları (bağımsız, ilk gün)
```

**Hafta 2:** `G2.1 hesap` ‖ `BT2.1 tablo → M2.1 RLS → BT2.2 veri → G2.2 özet + yönlendirme → GC2.1 kart` · `BY1.1 + G2.2 → BT2.3 form bağlama` · `BY1.2 → BY2.1 demo haftaları` · `BY1.2 → BY2.2 hafta detay → GC2.3 ana sayfa kartı` · `G2.2 + BY2.2 → GC2.2 takvim` · `BY2.3 eşik teyidi` · `M2.2 CI veritabanı işi` · `M2.3 oturum değişimi testi` (G2.2 sonrası)

**Hafta 3:** `G3.1 sınırlar → BY3.1 formlar` ‖ `BT3.2 model ve veri → G3.2 seriler → GC3.1 liste` ‖ `BT3.1 → M3.1 RLS` · `M3.1 + BT3.2 + GC3.1 + G3.2 → BT3.3 bağlama → GC3.2 grafik` · `BY2.F1 + BY4.2 → G3.R içerik incelemesi → BY2.F2` · (S) `BT3.1 → BT3.4 tablo → M3.3 RLS → BT3.5 veri + bağlama ← BY3.2 görünüm`

**Hafta 4:** `BT4.1 tablolar → BT4.M modeller → BY4.1 sorular görünümü, GC4.1 randevu görünümleri (+ G4.1)` ‖ `BT4.1 → M4.1 RLS → BT4.2 veri` · `M4.1 + BY4.2 şablon → BT4.3 veri → GC4.3 liste görünümü ve ekranı` · `BT4.2 + BY4.1 + GC4.1 → BT4.4 bağlama` · `G4.1 + BT4.2 → GC4.2 bildirimler → M4.2 gizlilik` · `BT4.2 + BT4.3 → G4.2 ana sayfa özeti`

**Hafta 5:** `BY5.1 cevap notu` (her durumda) · `G5.0 kapı` → (geçerse) `G5.1 rapor verisi → BT5.1 sağlayıcı` · `G5.1 → BY5.3 seçim görünümü, GC5.1 önizleme` · `BT5.1 + BY5.3 + GC5.1 → BT5.2 bağlama → GC5.2 PDF → M5.1 paylaşım güvenliği → M5.2 test` · `GC5.2 → BY5.2 metin incelemesi`

**Hafta 6–7:** Plan dosyalarındaki sıra.

## 6. Koşullu paketler

| Paket | İçerik | Koşul | Kararı veren |
|---|---|---|---|
| **P: PDF rapor** | G5.1, BT5.1, BT5.2, BY5.2, BY5.3, GC5.1, GC5.2, M5.1, M5.2 | G5.0: E1–E8 `main` dalında çalışıyor, bütün pgTAP testleri yeşil, CI yeşil | Gamze, hafta 5 ilk gün |
| **S: Belirti günlüğü** | BY3.2, BT3.4, BT3.5, M3.3 | Hafta 3'ün çekirdek işleri (BY3.1, BT3.2, M3.1) çarşamba sonuna kadar birleşti | Gamze, hafta 3 çarşamba |

Paket iptal edilirse ilgili maddeler `[-]` yapılır ve nedeni günlüğe yazılır.

## 7. Ortak dosya sahipleri

| Dosya / klasör | Sahip | Kural |
|---|---|---|
| `lib/main.dart`, `lib/app/bootstrap.dart`, `lib/app/router.dart` | Gamze | Başkaları rota ekleyebilir; Gamze gözden geçirir. Küçük PR, birleştirmeden önce rebase. |
| `lib/app/theme.dart`, `lib/core/widgets/`, `docs/ui/`, `docs/sunum/` | Büşra Yaşar | |
| `reminder_scheduler.dart`, `report_pdf_builder.dart` | Meyrem | |
| `lib/core/errors`, `lib/core/dates`, `lib/core/time`, `lib/core/config` | Gamze | |
| `lib/core/supabase/` | Büşra Tıraş (iskeleti Gamze kurar) | |
| `supabase/config.toml`, `supabase/migrations/*_create_*` | Büşra Tıraş | |
| `supabase/migrations/*_rls_*`, `supabase/tests/` | Meyrem | |
| `assets/content/`, `assets/checklists/` | Büşra Yaşar | İçerik gözden geçirici: Gamze |
| `pubspec.yaml` | Paketi ekleyen görev | Paket eklemek yalnızca planda yazan görevde yapılır |
| `.github/` | Gamze (CI veritabanı işi: Meyrem) | |

## 8. Gözden geçirme eşleşmeleri

| PR sahibi | Birincil gözden geçirici | Ek kural |
|---|---|---|
| Gamze | Büşra Tıraş | |
| Büşra Tıraş | Gamze | Migration varsa Meyrem de onaylar |
| Büşra Yaşar | Gamze | İçerik PR'ında Gamze kaynakla karşılaştırır |
| Meyrem | Büşra Tıraş | |

Gözden geçirme birleştirmeyi bekletmez; bulgu sonradan yeni PR ile düzeltilir. Tek istisna içeriktir: yazandan farklı biri incelemeden `published` yapılmaz.

## 9. Uygulama nasıl çalıştırılır ve gösterilir?

Uygulama Flutter ile Android için derlenir. Geliştirme sırasında emülatörde veya USB'ye bağlı telefonda çalıştırılır; haftalık demolarda ve hocaya gösterimde telefona doğrudan kurulur; final tesliminde kurulabilir bir APK dosyası verilir. Hepsinde aynı kaynak kod ve aynı komutlar kullanılır.

### 9.1 Hangi durumda hangi yöntem?

| Durum | Yöntem | Bağlanılan veritabanı | Ortam dosyası |
|---|---|---|---|
| Günlük geliştirme | Android emülatörü veya USB'li telefon, `flutter run` (debug, sıcak yeniden yükleme) | Yerel Supabase (Docker) | `.env.local.json` |
| Haftalık demo, hocaya gösterim | Telefonda `flutter run --release` (USB veya kablosuz) | Bulut demo projesi | `.env.demo.json` |
| Sınıfta projeksiyonla gösterim | Telefon ekranını bilgisayara yansıtma (`scrcpy`) veya emülatör | Bulut demo projesi | `.env.demo.json` |
| Final teslimi (hafta 7) | Release APK, GitHub Release'e eklenir | Bulut demo projesi | `.env.demo.json` |

Demolar her zaman **bulut demo projesine** ve yalnızca **sentetik demo hesaplarına** (`<ad>.demo@example.com`) bağlanır. Yerel Supabase yalnızca geliştirme ve test içindir.

### 9.2 Bir kez yapılacak hazırlık (gösterimi yapacak kişinin bilgisayarında)

1. Flutter 3.47.7 ve Android Studio kurulu olmalı; `flutter doctor` çıktısında Android toolchain ✓ görünmeli.
2. Gamze'nin özel kanaldan paylaştığı bulut URL'si ve publishable key ile kökte `.env.demo.json` oluştur (biçim `.env.example.json` ile aynı). Bu dosya commit'lenmez.
3. Telefonda geliştirici seçeneklerini aç: **Ayarlar → Telefon hakkında → Yapı numarası**'na 7 kez dokun. Ardından **Ayarlar → Sistem → Geliştirici seçenekleri → USB hata ayıklama**'yı aç.
4. (İsteğe bağlı, projeksiyon için) `scrcpy` kur: Windows'ta `scoop install scrcpy` veya `winget install Genymobile.scrcpy`, macOS'ta `brew install scrcpy`.

### 9.3 Telefonda çalıştırma: USB ile (önerilen)

1. Telefonu USB kabloyla bağla, telefonda çıkan "USB hata ayıklamaya izin verilsin mi?" sorusunu onayla.
2. `flutter devices` → telefonun listede göründüğünü kontrol et.
3. Kökte: `flutter run --release --dart-define-from-file=.env.demo.json`
4. İlk derleme birkaç dakika sürer. Uygulama telefona kurulur ve açılır. Sonraki çalıştırmalar daha hızlıdır.
5. Uygulama telefonda **kurulu kalır**; kabloyu çıkarabilirsin. Gösterimde telefonu bilgisayardan bağımsız kullanabilirsin.

### 9.4 Telefonda çalıştırma: kablosuz (Android 11 ve üzeri)

1. Telefon ve bilgisayar **aynı Wi-Fi ağında** olmalı.
2. Telefonda **Geliştirici seçenekleri → Kablosuz hata ayıklama**'yı aç → **Eşleme koduyla cihaz eşle**. Ekranda bir IP:port ve 6 haneli kod görünür.
3. Bilgisayarda: `adb pair <IP>:<eşleme portu>` → kodu gir.
4. Ardından kablosuz hata ayıklama ekranındaki (eşleme portundan farklı) adresle: `adb connect <IP>:<port>`.
5. `flutter devices` → cihaz görünür. §9.3'teki 3. adımdaki komutu çalıştır.

### 9.5 Projeksiyonla gösterim

- **Telefon ekranını yansıtma:** telefon USB ile bağlıyken (veya §9.4'teki kablosuz bağlantıyla) `scrcpy` komutunu çalıştır. Telefon ekranı bilgisayarda bir pencerede açılır, fareyle de kullanılabilir. Projeksiyona bu pencere verilir.
- **Emülatör:** Android Studio → Device Manager'dan bir emülatör başlat, ardından `flutter run --release --dart-define-from-file=.env.demo.json`. Emülatör penceresi doğrudan projeksiyona verilir. Bildirim gibi cihaza özgü özellikler emülatörde de çalışır, ama gerçek cihaz testi ayrıca yapılır (GC4.2, GC6.2).

### 9.6 Release APK (final teslimi ve hocanın kendi telefonu)

1. `flutter build apk --release --dart-define-from-file=.env.demo.json`
2. Dosya: `build/app/outputs/flutter-apk/app-release.apk`.
3. Kurulum seçenekleri:
   - Bağlı telefona: `flutter install --release` veya `adb install -r build/app/outputs/flutter-apk/app-release.apk`.
   - Başka bir telefona: APK dosyasını telefona gönder (GitHub Release bağlantısı, Drive vb.), dosyaya dokun, "Bilinmeyen kaynaklardan yüklemeye izin ver" uyarısını onayla.
4. Final sürümde APK, `v1.0.0` GitHub Release'ine eklenir (GC7.2, G7.3). APK'nın içinde yalnızca publishable key bulunur; bu anahtar gizli değildir, koruma RLS'dedir.

### 9.7 Demo öncesi kontrol listesi (her haftalık demodan önceki gün)

- [ ] Bulut demo projesi **aktif** (ücretsiz plan bir hafta hareketsizlikte duraklatır; Dashboard'da "Paused" görünüyorsa "Restore" de, açılması birkaç dakika sürebilir).
- [ ] O haftanın migration'ları buluta uygulandı (Büşra Tıraş, `supabase db push`, BT K maddeleri).
- [ ] Demo hesapları ve sentetik veriler hazır (BT7.2 prosedürü; erken haftalarda demo sırasında kayıt olunur).
- [ ] `main` dalından güncel kodla `flutter run --release` denendi, o haftanın demo akışı ([§4](#4-hafta-kilometre-taşları-gamze-haftalık-demo-sonunda-işaretler)) baştan sona çalışıyor.
- [ ] Telefon şarjlı, ekran kilidi kapalı veya basit, bildirim izni o haftanın senaryosuna uygun.
- [ ] İnternet bağlantısı var (okulda Wi-Fi yoksa telefonun mobil verisi).
- [ ] Yedek plan: aynı sürümün APK'sı başka bir telefonda kurulu ve giriş yapılmış.
