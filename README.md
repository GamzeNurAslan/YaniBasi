# Yanıbaşı

[![CI](https://github.com/GamzeNurAslan/YaniBasi/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/GamzeNurAslan/YaniBasi/actions/workflows/ci.yml)

Yanıbaşı, anne adaylarının gebelik sürecini takip edebildiği, kişisel sağlık kayıtlarını tutabildiği, doktor randevularına hazırlanabildiği ve kaynaklı bilgilere ulaşabildiği bir **Android** uygulamasıdır. Flutter ve Supabase ile geliştirilmektedir.

> **Okul projesi.** Yanıbaşı 5 kişilik bir öğrenci ekibinin 7 haftalık ders projesidir. Uygulama gerçek kullanıcılara açılmayacaktır. Geliştirme, test ve demolarda **yalnızca sentetik (uydurma) veriler** kullanılır; uygulamaya gerçek sağlık bilgisi girilmemelidir.

> **Tıbbi uyarı.** Uygulamadaki sağlık verileri takip ve bilgilendirme amacı taşır; doktor muayenesinin veya tıbbi önerinin yerine geçmez. Uygulama teşhis koymaz, tedavi önermez, ölçüm değerlerini yorumlamaz ve acil yardım sağlamaz.

---

## İçindekiler

1. [Proje durumu](#proje-durumu)
2. [MVP özellikleri](#mvp-özellikleri)
3. [Teknolojiler](#teknolojiler)
4. [Mimari](#mimari)
5. [Klasör yapısı](#klasör-yapısı)
6. [Kurulum](#kurulum)
7. [Uygulamayı çalıştırma ve gösterme](#uygulamayı-çalıştırma-ve-gösterme)
8. [Testler ve CI](#testler-ve-ci)
9. [Ekip çalışma düzeni](#ekip-çalışma-düzeni)
10. [Belgeler](#belgeler)
11. [Ekip](#ekip)
12. [Tasarım](#tasarım)
13. [Güvenlik ve gizlilik](#güvenlik-ve-gizlilik)
14. [Ürün vizyonu (MVP sonrası)](#ürün-vizyonu-mvp-sonrası)

---

## Proje durumu

**Son güncelleme: 18 Ekim 2026 — temel kurulum tamamlandı, özellik geliştirme 19 Ekim'de başlıyor.**

| Alan | Durum |
|---|---|
| Mimari kararlar | ✅ 7 ADR, karar kaydı (Q1–Q16), kod kalıpları belgesi |
| Ekip planları | ✅ Ana plan, 5 kişisel plan (140 görev), haftalık kontrol maddeleri, kişisel günlükler |
| Claude Code | ✅ Proje kuralları, `/durum`, `/atdd`, `/verify`, `/red-team` ve 5 yardımcı komut, dosya türüne göre kurallar |
| Tasarım | ✅ Yumuşak renk paleti ve tasarım yasakları (`docs/ui/tasarim-kurallari.md`) |
| Depo kuralları | ✅ CI (format, analyze, test), PR şablonu, `main`'e doğrudan push'u engelleyen git kancası |
| Uygulama kodu | ⏳ Başlangıç iskeleti: tek ekranlı tanıtım arayüzü (`lib/main.dart`). Gerçek iskelet, yönlendirme ve ekranlar hafta 1'de (G1.1) |
| Veritabanı | ⏳ Supabase bulut projesi var; şema, migration'lar ve RLS politikaları hafta 1'den itibaren repoya ekleniyor |
| Release APK | ⏳ Hafta 7 |

### 7 haftalık takvim

| Hafta | Tarih | Hedef | Hafta sonu demosu |
|---|---|---|---|
| 0 | 19 Ekim | Kurulum, GitHub ve Supabase ayarları | Herkesin ilk PR'ı birleşti |
| 1 | 19–25 Ekim | Temel uygulama: giriş/kayıt, şifre sıfırlama, profil, açık rıza | Kayıt → giriş → rıza → profil; ikinci kullanıcı ilkinin profilini göremez |
| 2 | 26 Ekim – 1 Kasım | Gebelik takibi ve haftalık içerik | Gebelik bilgisi girilir; hafta, trimester, kalan gün, içerik görünür |
| 3 | 2–8 Kasım | Sağlık günlüğü ve kilo grafiği | Ölçüm eklenir, düzenlenir; liste ve grafik aynı veriyi gösterir |
| 4 | 9–15 Kasım | Randevular, sorular, hatırlatma, hastane çantası | Hatırlatma gerçek telefonda gelir; veriler yeniden açılışta yerinde |
| 5 | 16–22 Kasım | Kapı kontrolü, doktora hazırlık, PDF rapor | Kullanıcı rapor oluşturur ve paylaşımı kendisi başlatır |
| 6 | 23–29 Kasım | Entegrasyon, uçtan uca test, güvenlik matrisi | Kayıttan rapora kesintisiz senaryo |
| 7 | 30 Kasım – 6 Aralık | Final: belgeler, demo verisi, APK, sunum | Kurulabilir APK, `v1.0.0` sürümü |

Ayrıntılı kilometre taşları ve iş sırası: [docs/planlar/ANA-PLAN.md](docs/planlar/ANA-PLAN.md).

## MVP özellikleri

| Özellik | Hafta | Not |
|---|---|---|
| E-posta ve şifreyle kayıt, giriş, çıkış | 1 | E-posta doğrulaması kapalı (okul projesi) |
| Şifre sıfırlama | 1 | E-postayla gelen 6 haneli kodla |
| Profil ve açık rıza ekranı | 1 | Rıza ekranı demo amaçlı; "öğrenci projesi" uyarısı |
| Gebelik bilgisi: son adet tarihi veya doktorun verdiği tahmini doğum tarihi | 2 | Hafta + gün, trimester, kalan gün, tahmini doğum tarihi hesaplanır |
| Gebelik takvimi ve kaynaklı haftalık içerik | 2 | Sağlık Bakanlığı ve WHO kaynaklarından özgün özetler |
| Kilo, tansiyon, nabız ve kan şekeri kayıtları | 3 | Ekle, listele, düzenle, sil; tarih aralığı filtresi |
| Kilo grafiği | 3 | Liste ile aynı veri ve aralık |
| Belirti/ağrı günlüğü | 3 | Koşullu (paket S) |
| Doktor randevuları, randevu soruları ve notları | 4 | Sorular sıralanır ve "soruldu" olarak işaretlenir |
| Randevu için yerel hatırlatma | 4 | Bildirim metni nötr ("Yaklaşan randevun var: 14:00") |
| Hastane çantası hazırlık listesi | 4 | Sabit şablon + kullanıcının işaretleri |
| Tehlike işaretleri ve 112 yönlendirmesi | 4 | Kaynaklı bilgi metni; uygulama acil yardım sağlamaz |
| Doktor için PDF rapor | 5 | Kapı koşullu (paket P); cihazda üretilir, sunucuya yüklenmez |
| Health Connect'ten ölçüm aktarma | 7 | Ders hocası isteği (2026-11-28); kilo, tansiyon, kan şekeri, nabız; yalnızca kullanıcı başlatınca ve seçtiği kayıtlar |

Kapsamın tamamı (sonraki sürüm ve kapsam dışı özellikler dahil): [docs/mvp-scope.md](docs/mvp-scope.md).

## Teknolojiler

| Katman | Teknoloji | Sürüm |
|---|---|---|
| Mobil uygulama | Flutter (Dart), hedef platform Android | **Flutter 3.47.7 stable** (Dart 3.13); proje boyunca sabit |
| Kimlik doğrulama | Supabase Auth (e-posta + şifre) | `supabase_flutter` 2.18.x |
| Veritabanı | Supabase PostgreSQL + Row Level Security (RLS) | — |
| Durum yönetimi | Riverpod 3 (kod üretimi yok) | `flutter_riverpod` 3.4.x |
| Navigasyon | go_router (`StatefulShellRoute` ile alt sekmeler) | `go_router` 18.x |
| Yerel bildirim | flutter_local_notifications | 22.3.x (hafta 4) |
| Grafik | fl_chart | 1.2.x (hafta 3) |
| PDF | pdf + share_plus | 3.13.1 / 13.3.1 (hafta 5, koşullu) |
| Veritabanı testleri | Supabase CLI + Docker + pgTAP | — |
| CI | GitHub Actions | `.github/workflows/ci.yml` |

Ayrı bir backend sunucusu (Node.js/REST API) yoktur; uygulama Supabase'e doğrudan bağlanır ve veri güvenliği veritabanındaki RLS politikalarıyla sağlanır. Firebase Cloud Messaging ve Google Maps MVP'de kullanılmaz; hatırlatmalar cihazda yerel bildirimle yapılır. Kararların gerekçeleri: [docs/adr/](docs/adr/).

## Mimari

```text
┌─────────────────────────── Flutter (Android) ───────────────────────────┐
│  Görünümler (*_view.dart)  ←  Ekranlar (*_screen.dart)                   │
│                                   │                                      │
│                    Controller'lar (Riverpod AsyncNotifier)               │
│                                   │                                      │
│        Repository'ler (features/*/data)   ← saf iş kuralları (domain):   │
│                                   │          gebelik hesabı, doğrulama   │
└───────────────────────────────────┼──────────────────────────────────────┘
                                    │ publishable key + kullanıcı oturumu
                                    ▼
┌──────────────────────────────── Supabase ───────────────────────────────┐
│  Auth (e-posta/şifre)      PostgreSQL + RLS + açık GRANT'lar             │
└──────────────────────────────────────────────────────────────────────────┘
Uygulamayla gelen dosyalar: assets/content/weekly_tr.json (haftalık içerik),
                            assets/checklists/hospital_bag_tr.json (hazırlık listesi)
```

- Supabase istemcisi yalnızca `lib/features/*/data/` altındaki repository'lerde kullanılır.
- Gebelik haftası, trimester ve kalan gün **veritabanında saklanmaz**; her seferinde tarihlerden hesaplanır.
- Her kullanıcı tablosunda RLS açıktır; kullanıcı yalnızca kendi satırlarını görebilir. Alt kayıtlar bileşik yabancı anahtarla üst kayda bağlanır, böylece başka kullanıcının kaydına bağlanamaz.

Ayrıntı: [docs/architecture.md](docs/architecture.md), [docs/data-model.md](docs/data-model.md).

## Klasör yapısı

```text
.claude/          Claude Code proje kuralları (CLAUDE.md) ve /durum komutu
.github/          CI iş akışı, PR şablonu, git kancaları (hooks/pre-push)
android/ ios/     Platform projeleri (hedef Android; masaüstü ve web klasörleri kaldırıldı)
docs/             Mimari, kararlar, kurallar, ekip planları (docs/README.md)
lib/              Uygulama kodu
test/             Birim ve widget testleri
.env.example.json Yapılandırma örneği (kopyalanıp .env.local.json yapılır)
```

Hafta 1'den itibaren eklenecekler: `lib/app/`, `lib/core/`, `lib/features/<özellik>/{data,domain,presentation}/`, `assets/`, `supabase/` (config, migration'lar, pgTAP testleri), `integration_test/`. Hedef dizin ağacı: [docs/architecture.md §2.2](docs/architecture.md#22-dizin-ağacı-mvp-özelliklerine-göre).

## Kurulum

### Gereksinimler

| Araç | Kim için | Not |
|---|---|---|
| Git | Herkes | |
| **Flutter 3.47.7 stable** | Herkes | Başka projelerin için farklı sürüm gerekiyorsa [FVM](https://fvm.app) kullan veya Flutter'ı ayrı bir klasöre kur |
| Android Studio + Android SDK | Herkes | Emülatör ve APK derlemesi için |
| Docker Desktop | Veritabanıyla çalışanlar (Büşra Tıraş, Meyrem, Gamze) | Yerel Supabase için |
| Supabase CLI | Veritabanıyla çalışanlar | Windows: `scoop install supabase` · macOS: `brew install supabase/tap/supabase` |

### Adımlar

```bash
# 1. Repoyu klonla
git clone https://github.com/GamzeNurAslan/YaniBasi.git
cd YaniBasi

# 2. main'e doğrudan push'u engelleyen kancayı aç (bir kez)
git config core.hooksPath .github/hooks

# 3. Yapılandırma dosyasını oluştur (commit'lenmez)
cp .env.example.json .env.local.json        # PowerShell: Copy-Item .env.example.json .env.local.json

# 4. Bağımlılıkları kur ve testleri çalıştır
flutter --version                           # 3.47.7 olmalı
flutter pub get
flutter test
```

`.env.local.json` içinde iki değer vardır:

```json
{
  "SUPABASE_URL": "http://10.0.2.2:54321",
  "SUPABASE_PUBLISHABLE_KEY": "supabase-start-ciktisindaki-publishable-key"
}
```

| Hangi veritabanı? | `SUPABASE_URL` | Anahtar |
|---|---|---|
| Yerel Supabase + Android emülatörü | `http://10.0.2.2:54321` | `supabase status` çıktısındaki publishable key |
| Yerel Supabase + gerçek telefon | `http://<bilgisayarın yerel IP'si>:54321` (aynı Wi-Fi) | aynı |
| Bulut demo projesi | Ekibin özel kanalında paylaşılan URL (`.env.demo.json` dosyasına) | Ekibin özel kanalında paylaşılan publishable key |

Gerçek URL ve anahtarlar repoya, README'ye veya issue'lara yazılmaz. **Secret / `service_role` anahtarı hiçbir koşulda uygulamaya veya repoya konmaz.**

### Yerel Supabase

Hafta 1'de (BT1.1) `supabase/` klasörü eklendikten sonra:

```bash
supabase start          # Docker'da yerel Supabase'i başlatır; URL ve anahtarları yazar
supabase db reset       # bütün migration'ları baştan uygular
supabase test db        # pgTAP güvenlik testlerini çalıştırır
supabase stop
```

Yerel yönetim paneli (Studio) `http://127.0.0.1:54323`, şifre sıfırlama e-postalarının düştüğü yerel e-posta kutusu `http://127.0.0.1:54324` adresindedir. Ayrıntı: `supabase/README.md`.

## Uygulamayı çalıştırma ve gösterme

```bash
# Geliştirme (emülatör veya USB'li telefon, sıcak yeniden yükleme)
flutter run --dart-define-from-file=.env.local.json

# Demo ve sunum: telefonda release modunda, bulut demo projesine bağlı
flutter run --release --dart-define-from-file=.env.demo.json

# Final teslimi: kurulabilir APK
flutter build apk --release --dart-define-from-file=.env.demo.json
# çıktı: build/app/outputs/flutter-apk/app-release.apk
```

- **Telefonda çalıştırma:** Telefonda Geliştirici seçeneklerini aç (Ayarlar → Telefon hakkında → Yapı numarasına 7 kez dokun), **USB hata ayıklama**'yı etkinleştir, telefonu bağla ve `flutter devices` ile göründüğünü kontrol et. Android 11 ve üzerinde **kablosuz hata ayıklama** da kullanılabilir (`adb pair` + `adb connect`). Uygulama telefona kurulur ve kablo çıkarıldıktan sonra da açık kalır.
- **Projeksiyonla gösterim:** Telefon ekranı `scrcpy` ile bilgisayara yansıtılır ya da emülatör penceresi doğrudan gösterilir.
- **Hocanın kendi telefonu / final:** Release APK dosyası GitHub Release sayfasından indirilip telefona kurulur.
- Demolar her zaman **bulut demo projesine** ve **sentetik demo hesaplarına** (`<ad>.demo@example.com`) bağlanır.

Adım adım rehber ve demo öncesi kontrol listesi: [docs/planlar/ANA-PLAN.md §9](docs/planlar/ANA-PLAN.md#9-uygulama-nasıl-çalıştırılır-ve-gösterilir).

## Testler ve CI

| Tür | Komut | Ne zaman |
|---|---|---|
| Biçim | `dart format lib test` | Her push'tan önce |
| Statik analiz | `flutter analyze` | Her push'tan önce |
| Birim ve widget testleri | `flutter test` | Her push'tan önce |
| Veritabanı ve RLS testleri (pgTAP) | `supabase db reset && supabase test db` | `supabase/` değiştiğinde |
| Uçtan uca test (E1–E8) | `flutter test integration_test/app_flow_test.dart --dart-define-from-file=.env.local.json` | Haftalık demodan önce (hafta 6'dan itibaren) |

GitHub Actions her push ve PR'da format kontrolü, `flutter analyze` ve `flutter test` çalıştırır. Veritabanı testleri hafta 2'de (M2.2) CI'a eklenir. Test kimlikleri (U, W, R, E) ve senaryolar: [docs/testing-strategy.md](docs/testing-strategy.md).

## Ekip çalışma düzeni

1. **Herkesin kendi planı vardır:** `docs/planlar/<kişi>/plan.md`. Her görevde dal adı, bağımlılıklar, adımlar, kabul ölçütleri ve testler yazar. Birkaç görevde bir "K" (kontrol) maddesi, yapılanların `main` üzerinde gerçekten çalıştığını doğrular.
2. **`main` dalına doğrudan push yapılmaz.** Her görev kendi dalında yapılır (`feature/…`, `test/…`, `docs/…`, `chore/…`, `content/…`) ve Pull Request ile birleştirilir. Birleştirme için en az 1 onay ve yeşil CI gerekir; kendi PR'ını onaylamak yoktur. Birleştirme yöntemi: **Squash and merge**.
3. **PR ve commit başlığı görev kimliğiyle başlar:** `BT1.3: Auth repository ve controller`.
4. **`/durum <isim>` komutu** (Claude Code): o kişinin sıradaki uygun işini seçer, dalı açar, işi plana göre yapar, testleri çalıştırır, planı ve günlüğü günceller, dalı push eder ve PR bağlantısını verir. `/durum` (isimsiz) ekibin ilerleme özetini gösterir. İsimler: `gamze`, `büşra t`, `büşra y`, `meyrem`. Bir iş sahibini bekliyorsa `/durum <isim> <ID>` ile başkası devralır.
5. **Herkesin bir günlüğü vardır:** `docs/planlar/<kişi>/gunluk.md` (en yeni girdi en üstte).
6. Kod yazmadan önce [docs/kod-kaliplari.md](docs/kod-kaliplari.md), ekran yapmadan önce [docs/ui/tasarim-kurallari.md](docs/ui/tasarim-kurallari.md) okunur. Claude Code için kurallar: [.claude/CLAUDE.md](.claude/CLAUDE.md).

### Claude Code komutları

| Komut | Ne yapar |
|---|---|
| `/durum <isim>` | Kişinin sıradaki uygun işini baştan sona yapar (ATDD → test → kod → doğrulama → öz-inceleme → plan/günlük → push → PR bağlantısı) |
| `/durum` | Ekibin ilerleme özeti; hiçbir şeyi değiştirmez |
| `/atdd <ID>` | Görevi koda başlamadan kabul ölçütlerine ve "hangi durumda ne döner" sözleşmesine çevirir → `docs/planlar/<kişi>/atdd/<ID>.md` |
| `/threat-model <ID>` | Kötüye kullanım senaryolarını test edilebilir güvenlik kabul ölçütlerine (AC-S) çevirir |
| `/authz-test <tablo>` | İki kullanıcılı yetkilendirme matrisini (R1–R16) pgTAP'ta denetler, yerel Supabase'de gerçek istekle sınar |
| `/supabase-check` | Migration yerelde kuruluyor mu, kolon adları eşleşiyor mu, gerçek istek çalışıyor mu, bulutta uygulanmış mı |
| `/verify` | Bütün kalite kapıları: format, analyze, test, pgTAP, gizli bilgi, log, kod kalıpları, tasarım yasakları, ATDD kapsamı |
| `/red-team <dal veya PR no>` | Birleştirmeden önce bağımsız inceleme; gözden geçiricinin GitHub'a yapıştıracağı bulgu listesi ve karar |
| `/bitir` | `/durum` dışında yapılan işi kapatır: doğrular, planı ve günlüğü günceller, kendi dalına push eder |
| `/handoff` | Yarım işi devretmek için `docs/planlar/<kişi>/devir.md` yazar |

## Belgeler

| Belge | İçerik |
|---|---|
| [docs/README.md](docs/README.md) | Belge dizini |
| [docs/planlar/ANA-PLAN.md](docs/planlar/ANA-PLAN.md) | Kurallar, takvim, kilometre taşları, iş sırası, ortak dosya sahipleri, gösterim rehberi |
| [docs/kod-kaliplari.md](docs/kod-kaliplari.md) | Uyulacak kod kalıpları ve git akışı |
| [docs/architecture.md](docs/architecture.md) | Mimari, dizin ağacı, rotalar |
| [docs/data-model.md](docs/data-model.md) | Tablolar ve gebelik hesaplama kuralları |
| [docs/security-and-privacy.md](docs/security-and-privacy.md) | RLS, anahtarlar, rıza, test senaryoları |
| [docs/testing-strategy.md](docs/testing-strategy.md) | Test katmanları ve CI |
| [docs/content-strategy.md](docs/content-strategy.md) | İçerik kaynakları ve tıbbi sınırlar |
| [docs/ui/tasarim-kurallari.md](docs/ui/tasarim-kurallari.md) | Renk paleti, biçim, tasarım yasakları |
| [docs/mvp-scope.md](docs/mvp-scope.md) | Kapsam |
| [docs/open-questions.md](docs/open-questions.md) | Karar kaydı |
| [docs/adr/](docs/adr/) | Mimari karar kayıtları |

## Ekip

| Kişi | Sorumluluk alanı | Plan |
|---|---|---|
| Gamze Nur Aslan | Teknik koordinasyon, uygulama iskeleti, yönlendirme, gebelik hesabı, uçtan uca test, sürüm | [plan](docs/planlar/gamze/plan.md) |
| Büşra Tıraş | Kimlik doğrulama, Supabase, tablo migration'ları, veri katmanı, ekranların veriye bağlanması | [plan](docs/planlar/busra-tiras/plan.md) |
| Büşra Yaşar | Gebelik ve sağlık formları, doğrulamalar, haftalık içerik, hazırlık ve tehlike işaretleri içerikleri | [plan](docs/planlar/busra-yasar/plan.md) |
| Meyrem Şenge | Güvenlik ve kişisel veri: RLS politikaları, pgTAP testleri, açık rıza, gizlilik denetimleri, güvenlik raporu | [plan](docs/planlar/meyrem/plan.md) |
| Gülbahar Çavlı | Açık görevleri devredildi ([dağılım](docs/planlar/ANA-PLAN.md#22-gülbaharın-görevlerinin-dağılımı)) | [plan](docs/planlar/gulbahar/plan.md) |

## Tasarım

Uygulama, gebelik sürecindeki birini yormayan **sakin, sıcak ve yumuşak** bir görünüme sahiptir: krem zemin, petrol (`#407C87`) ana renk, şeftali ve açık su tonlarında kartlar, gül kurusu (`#89687D`) ikincil vurgu, koyu yeşilimsi gri (`#555A54`) metin. Mor tonlar, degrade ve cam efektleri, yapay zekâ çağrıştıran ikon ve ifadeler kullanılmaz; sağlık değerleri renklerle yorumlanmaz. Ayrıntı ve kontrast tablosu: [docs/ui/tasarim-kurallari.md](docs/ui/tasarim-kurallari.md).

## Güvenlik ve gizlilik

- Uygulamada yalnızca Supabase **publishable key** bulunur. Bu anahtar gizli değildir; veriyi RLS politikaları korur.
- Her tabloda RLS açıktır, `anon` (oturumsuz) rolüne hiçbir yetki verilmez ve iki kullanıcılı izolasyon pgTAP testleriyle kanıtlanır.
- Ölçüm değerleri, notlar, e-posta ve oturum bilgileri loglanmaz; analitik veya hata izleme servisi kullanılmaz.
- Çıkışta önceki kullanıcının verileri ekrandan temizlenir ve cihazdaki randevu hatırlatmaları iptal edilir.
- Ayrıntı: [docs/security-and-privacy.md](docs/security-and-privacy.md).

## Ürün vizyonu (MVP sonrası)

Projenin ilk fikir aşamasında hedeflenen ve MVP'den sonraya bırakılan özellikler:

- Rahatlama köşesi ve sesli nefes egzersizleri
- Su, uyku ve adım takibi
- İlaç ve vitamin hatırlatıcıları
- Acil durum kişileri ve yakındaki hastaneler
- Doğum planı, bebek isimleri, sağlıklı tarifler
- Uygulama içinden hesap silme
- Karanlık mod ve dil seçeneği
- Bebek doğduktan sonraki dönem için modül

Canlı konum paylaşımı, tek tuşla acil yardım, partner hesabı, yapay zekâ tabanlı sağlık önerileri ve fotoğraf albümü bu projenin kapsamı dışındadır. Ayrıntı: [docs/mvp-scope.md](docs/mvp-scope.md).
