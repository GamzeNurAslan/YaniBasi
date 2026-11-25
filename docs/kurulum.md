# Kurulum rehberi

Bu rehber Yanıbaşı'yı **sıfırdan bir bilgisayarda** (Windows veya macOS) çalıştırmak içindir. Sonunda uygulama emülatörde açılır, yerel veritabanı çalışır ve bütün testler geçer.

- **Görev:** BT7.1 · **Yazan:** Büşra Tıraş · **Son güncelleme:** 2026-11-25
- **Süre:** İlk kurulum, indirmelerle birlikte yaklaşık 1–2 saat.
- **Kısa yol:** README'deki [Kurulum](../README.md#kurulum) bölümü özet verir. Takıldığında bu rehbere bak.

> **Hatırlatma:** Bu bir okul projesidir. Uygulamaya yalnızca **uydurma (sentetik)** veri girilir. Repoya şifre, `secret` ya da `service_role` anahtarı, `.env.local.json` veya `.env.demo.json` **girmez**.

---

## İçindekiler

1. [Ne kuracaksın](#1-ne-kuracaksın)
2. [Git](#2-git)
3. [Flutter 3.47.7](#3-flutter-3477)
4. [Android Studio ve emülatör](#4-android-studio-ve-emülatör)
5. [Docker Desktop](#5-docker-desktop)
6. [Supabase CLI](#6-supabase-cli)
7. [Repoyu klonla ve ayarla](#7-repoyu-klonla-ve-ayarla)
8. [Yerel Supabase'i başlat](#8-yerel-supabasei-başlat)
9. [Uygulamayı çalıştır](#9-uygulamayı-çalıştır)
10. [Testleri çalıştır](#10-testleri-çalıştır)
11. [Sık hatalar](#11-sık-hatalar)
12. [Kurulum bitti mi? Kontrol listesi](#12-kurulum-bitti-mi-kontrol-listesi)

---

## 1. Ne kuracaksın

| Araç | Neden | Kontrol komutu | Beklenen |
|---|---|---|---|
| Git | Kodu indirmek, dal açmak | `git --version` | herhangi bir güncel sürüm |
| **Flutter 3.47.7 stable** | Uygulama | `flutter --version` | `Flutter 3.47.7` ve `Dart 3.13` |
| Android Studio + Android SDK | Emülatör, APK | `flutter doctor` | "Android toolchain" yeşil |
| JDK 17 veya üstü | Android derlemesi | `flutter doctor -v` ("Java version") | Android Studio ile gelir, ayrıca kurulmaz |
| Docker Desktop | Yerel veritabanı | `docker info` | hata vermemeli |
| Supabase CLI | Yerel veritabanını yönetmek | `supabase --version` | 2.x (rehber 2.122.0 ile denendi) |
| GitHub CLI | Özel repoya giriş, PR | `gh --version` | herhangi bir güncel sürüm |

Boş disk alanı: en az 25 GB önerilir (Android SDK, emülatör ve Docker imajları).

> **Hangi terminal?** Windows'ta komutları **PowerShell**'de ya da **Git Bash**'te çalıştırabilirsin. Windows PowerShell 5.1 `&&` işaretini tanımaz; bu rehberde komutlar bu yüzden ayrı satırlardadır. Satırları sırayla çalıştır, biri hata verirse sonrakine geçme.

> **Flutter sürümü sabittir:** Proje boyunca **3.47.7** kullanılır, yükseltilmez (3.50'ye geçilmez). Başka bir proje için farklı bir Flutter gerekiyorsa [FVM](https://fvm.app) kullan ya da Flutter'ı ayrı bir klasöre kur. Bilgisayardaki genel Flutter'ı başka bir projenin isteğiyle değiştirme.

---

## 2. Git

- **Windows:** [git-scm.com](https://git-scm.com/download/win) adresinden kur. Kurulumda "Git Bash"i de seç; rehberdeki `bash` komutları orada da çalışır.
- **macOS:** Terminalde `git --version` yaz. Git yoksa macOS, Xcode komut satırı araçlarını kurmayı önerir; kabul et.

İlk kez kullanıyorsan adını ve e-postanı ayarla:

```bash
git config --global user.name "Adın Soyadın"
git config --global user.email "github-e-postan@ornek.com"
```

Repo **özeldir (private)**. Klonlamadan önce GitHub hesabının repoya eklenmiş olması ve daveti kabul etmen gerekir; erişimin yoksa Gamze'den iste. Sonra [GitHub CLI](https://cli.github.com) ile giriş yap:

```bash
# kurulum: Windows → winget install GitHub.cli    macOS → brew install gh
gh auth login                                  # GitHub.com → HTTPS → tarayıcıyla giriş
gh repo view GamzeNurAslan/YaniBasi            # repo bilgisi görünüyorsa erişimin var
```

---

## 3. Flutter 3.47.7

### Seçenek A: Doğrudan kurulum (önerilir)

1. Klasör seç: Windows'ta `C:\src\flutter`, macOS'ta `~/development/flutter`. Yol **boşluk ve Türkçe karakter içermesin**; `C:\Program Files\` ya da `C:\Users\Adın Soyadın\` altına koyma.
2. 3.47.7 sürümünü Git ile indir:

   ```bash
   # Windows
   git clone -b 3.47.7 --depth 1 https://github.com/flutter/flutter.git C:/src/flutter

   # macOS
   git clone -b 3.47.7 --depth 1 https://github.com/flutter/flutter.git ~/development/flutter
   ```

   `flutter doctor` bu kurulumda "unknown channel" / `[user-branch]` uyarısı gösterir. Sürüm 3.47.7 ise uyarı zararsızdır; `flutter channel` ya da `flutter upgrade` **çalıştırma**, sürümü değiştirir. Git yerine Flutter'ın SDK arşivi sayfasından (docs.flutter.dev → Install → Archive) 3.47.7 stable arşivini de indirip aynı klasöre açabilirsin.
3. `flutter/bin` klasörünü PATH'e ekle:
   - **Windows:** Başlat → "ortam değişkenleri" → Kullanıcı değişkenleri → `Path` → Yeni → `C:\src\flutter\bin`. Terminali kapatıp yeniden aç.
   - **macOS:** `~/.zshrc` dosyasına `export PATH="$HOME/development/flutter/bin:$PATH"` ekle, sonra `source ~/.zshrc` çalıştır.
4. Kontrol et:

```bash
flutter --version     # Flutter 3.47.7 ve Dart 3.13.5 görünmeli
flutter doctor        # eksikleri listeler; Android kısmını 4. adımda tamamlayacaksın
```

### Seçenek B: FVM (bilgisayarında başka Flutter sürümü de gerekiyorsa)

FVM'i [fvm.app](https://fvm.app) sayfasındaki kurulum adımlarıyla kur. Repoyu klonladıktan sonra (7. adım) proje kökünde:

```bash
fvm install 3.47.7
fvm use 3.47.7
fvm flutter --version     # Flutter 3.47.7
```

Bundan sonra rehberdeki `flutter …` ve `dart …` komutlarının başına `fvm` ekle (`fvm flutter run`, `fvm dart format lib test`). `fvm use` projede `.fvmrc` ve `.fvm/` oluşturur, `.gitignore`'u da değiştirebilir; **bunları commit'leme**.

> **Bilgisayarında başka bir Flutter sürümü varsa:** `flutter pub get` "The current Dart SDK version is … requires ^3.13.5" hatası verir. Ya FVM kullan ya da PATH'te 3.47.7'nin önce geldiğinden emin ol (`where flutter` / `which flutter`).

---

## 4. Android Studio ve emülatör

1. [Android Studio](https://developer.android.com/studio)'yu kur ve ilk açılıştaki sihirbazla **Android SDK**, **SDK Platform-Tools** ve **Android Emulator**'ü kur.
2. Android Studio → **Settings → Languages & Frameworks → Android SDK**:
   - **SDK Platforms:** Android 16 (API 36).
   - **SDK Tools:** **Android SDK Command-line Tools (latest)** kutusunu işaretle ve **Apply**. Eksikse 4. adımdaki lisans komutu çalışmaz.
3. Android Studio → **Settings → Plugins** bölümünden **Flutter** eklentisini kur (Dart da birlikte gelir).
4. Lisansları kabul et:

```bash
flutter doctor --android-licenses     # her soruya y
flutter doctor                        # Android toolchain yeşil olmalı
```

5. Emülatör oluştur: Android Studio → **Device Manager → Create device** → bir telefon (ör. "Medium Phone") → bir sistem görüntüsü → **Finish**.
6. Emülatörü başlat ve Flutter'ın gördüğünü kontrol et:

```bash
flutter emulators                     # oluşturduğun emülatör listede olmalı
flutter emulators --launch <id>
flutter devices                       # emulator-5554 gibi bir satır
```

`flutter doctor` çıktısında "Chrome" ve "Visual Studio" (macOS'ta "Xcode") satırlarının kırmızı olması sorun değildir; hedef yalnızca Android.

> **Bilgisayarın RAM'i 16 GB'tan azsa** emülatör açılırken çökebilir ("closed unexpectedly"). Bu durumda bkz. [Sık hatalar](#11-sık-hatalar): daha küçük bir emülatör seç ya da gerçek telefon kullan.

**Gerçek telefon (isteğe bağlı):**
1. Telefonda Ayarlar → Telefon hakkında → **Yapı numarası**'na 7 kez dokun.
2. Geliştirici seçeneklerinde **USB hata ayıklama**'yı aç.
3. Telefonu USB ile bağla ve `flutter devices` ile göründüğünü kontrol et.

---

## 5. Docker Desktop

Yerel Supabase, Docker içinde çalışır.

- **Windows:** [Docker Desktop](https://www.docker.com/products/docker-desktop/)'ı kur. Kurulum **WSL 2** isterse kabul et ve bilgisayarı yeniden başlat.
- **macOS:** Docker Desktop'ı kur, Applications'tan aç.

Docker Desktop **açık olmalı**. Görev çubuğundaki/menü çubuğundaki balina simgesi "running" göstermeli. Kontrol:

```bash
docker info       # hata vermiyorsa hazırsın
```

---

## 6. Supabase CLI

**Windows** ([Scoop](https://scoop.sh) ile):

```powershell
# Scoop yoksa önce: Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
#                   irm get.scoop.sh | iex
scoop bucket add supabase https://github.com/supabase/scoop-bucket.git
scoop install supabase
```

**macOS** ([Homebrew](https://brew.sh) ile):

```bash
brew install supabase/tap/supabase
```

Kontrol: `supabase --version`. Komutların sonunda "A new version of Supabase CLI is available" uyarısı görebilirsin; zararsızdır, projeyi bozmaz.

---

## 7. Repoyu klonla ve ayarla

Boşluk ve Türkçe karakter içermeyen bir klasör seç (ör. `C:\projeler` ya da `~/projeler`):

```bash
git clone https://github.com/GamzeNurAslan/YaniBasi.git
cd YaniBasi

# main dalına doğrudan push'u engelleyen kancayı aç (bir kez)
git config core.hooksPath .github/hooks

# yapılandırma dosyasını oluştur (commit'lenmez); PowerShell'de de çalışır
cp .env.example.json .env.local.json

flutter pub get
git status --short       # .env.local.json burada GÖRÜNMEMELİ
```

`.env.local.json` şu an örnek değerleri içerir. Anahtarı 8. adımda dolduracaksın.

---

## 8. Yerel Supabase'i başlat

Docker Desktop açıkken, proje kökünde:

```bash
supabase start        # ilk seferde imajları indirir (birkaç dakika sürebilir)
```

Komut bitince adresleri ve anahtarları yazar. Sonradan `supabase status` ile de görebilirsin. Uygulamaya **yalnızca publishable key** girer: `sb_publishable_` ile başlayan değer. `.env.local.json` dosyasını aç ve örnek metnin yerine onu yapıştır:

```json
{
  "SUPABASE_URL": "http://10.0.2.2:54321",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_..."
}
```

> **Dikkat:** Aynı çıktıda `sb_secret_` ile başlayan secret key, service_role ve JWT secret de yazar. Bunlar **uygulamaya, dosyaya, sohbete ya da repoya asla kopyalanmaz**.

Veritabanını hazırla ve testlerini çalıştır:

```bash
supabase db reset     # bütün migration'ları baştan uygular ve demo verisini (seed) yükler
supabase test db      # yetki testleri (pgTAP): sonda "Result: PASS" görmelisin
```

Yerel adresler:
- **Yönetim paneli (Studio):** http://127.0.0.1:54323
- **Şifre sıfırlama e-postalarının düştüğü kutu (Mailpit):** http://127.0.0.1:54324
- **Durum ve anahtarlar:** `supabase status`

İşin bitince `supabase stop` ile durdurabilirsin. Verin bir sonraki `supabase start`'ta yerinde olur; `supabase db reset` ise her şeyi baştan kurar.

---

## 9. Uygulamayı çalıştır

```bash
flutter run --dart-define-from-file=.env.local.json
```

İlk derleme Gradle ve Android bileşenlerini indirir, uzun sürebilir. Birden fazla cihaz listelenirse Android olanı seç: kimliğini `flutter devices` ile bul, komuta `-d <id>` ekle.

Uygulama emülatörde açılır. Yerel demo hesaplarıyla giriş yapabilirsin ([supabase/README.md](../supabase/README.md#demo-hesapları)):

| Hesap | Şifre | İçerik |
|---|---|---|
| `ayse.demo@example.com` | `Demo1234!` | 24. hafta, ölçümler, randevular, sorular |
| `elif.demo@example.com` | `Demo1234!` | 10. hafta, iki ölçüm |

Bu şifre **yalnızca yerel** veritabanında geçerlidir. Bulut demo hesaplarının bilgileri ekibin özel kanalındadır.

**Hangi adres?**

| Nerede çalışıyor? | `SUPABASE_URL` |
|---|---|
| Android emülatörü | `http://10.0.2.2:54321` (emülatörden bilgisayara giden adres) |
| USB'li gerçek telefon | `.env.local.json` değişmez; aşağıdaki iki komut |
| Aynı Wi-Fi'daki gerçek telefon | `http://<bilgisayarın yerel IP'si>:54321` |

USB'li gerçek telefonda:

```bash
adb reverse tcp:54321 tcp:54321
flutter run --dart-define-from-file=.env.local.json --dart-define=SUPABASE_URL=http://127.0.0.1:54321
```

`adb` bulunamazsa Android SDK'nın `platform-tools` klasörünü PATH'e ekle (Windows: `%LOCALAPPDATA%\Android\Sdk\platform-tools`, macOS: `~/Library/Android/sdk/platform-tools`). Wi-Fi yönteminde bağlantı kurulamıyorsa güvenlik duvarı 54321 portunu engelliyor olabilir; USB yöntemini kullan.

**Bulut yapılandırması (`.env.demo.json`):** Geliştirme için gerekmez. Yalnızca demo ve release APK içindir; URL ve publishable key ekibin özel kanalından alınır, dosya commit'lenmez.

**Windows kısa yolu:** Proje kökündeki `baslat.bat` dosyasına çift tıkla. Menüden:
- **[1] Geliştirme:** yerel Supabase'i başlatır, cihazı bulur, gerçek telefonda `adb reverse`'i kendisi yapar.
- **[2] Demo:** bulut projesiyle çalıştırır.
- **[3] Galeri:** yalnızca görünümleri açar; Supabase gerekmez.

Flutter sürümünü de en başta kontrol eder.

---

## 10. Testleri çalıştır

Push etmeden önce:

```bash
dart format lib test              # biçimlendirme
flutter analyze                   # "No issues found!"
flutter test -j 12                # "All tests passed!"; bilgisayar zorlanırsa: flutter test

# yalnızca supabase/ klasörü değiştiyse
supabase db reset
supabase test db                  # "Result: PASS"
```

Uçtan uca test (E1–E8) yalnızca **yerel** Supabase'e karşı ve emülatör açıkken çalışır:

```bash
flutter test integration_test/app_flow_test.dart --dart-define-from-file=.env.local.json
```

Ayrıntı: [integration_test/README.md](../integration_test/README.md). Çalışma düzeni ve PR kuralları: [.claude/CLAUDE.md](../.claude/CLAUDE.md).

---

## 11. Sık hatalar

| Belirti | Neden | Çözüm |
|---|---|---|
| `flutter pub get`: "The current Dart SDK version is … requires ^3.13.5" | Bilgisayardaki Flutter 3.47.7 değil | `flutter --version` ile bak. FVM kullan ya da PATH'te 3.47.7'yi öne al. Genel Flutter'ı yükseltme |
| Flutter komutları Windows'ta garip yol hataları veriyor | Flutter SDK ya da proje boşluklu/Türkçe karakterli bir klasörde | Flutter'ı `C:\src\flutter`, projeyi `C:\projeler\YaniBasi` gibi bir yere taşı |
| Uygulama açılıyor ama giriş "Bağlantı kurulamadı" diyor (emülatör) | `SUPABASE_URL` `127.0.0.1` ya da `localhost`; emülatörde bu, emülatörün kendisidir | `.env.local.json` içinde `http://10.0.2.2:54321` kullan |
| Aynı hata, gerçek telefonda | Telefon `10.0.2.2`'ye ulaşamaz | `adb reverse tcp:54321 tcp:54321` + `--dart-define=SUPABASE_URL=http://127.0.0.1:54321`, ya da `baslat.bat` [1] |
| Uygulama "Yapılandırma eksik" ekranında kalıyor | `--dart-define-from-file` unutuldu ya da dosyadaki bir değer boş | Komutu `--dart-define-from-file=.env.local.json` ile çalıştır |
| Uygulama açılıyor ama hiçbir hesapla giriş yapılamıyor | `.env.local.json` içinde anahtar hâlâ örnek metin | `supabase status` çıktısındaki `sb_publishable_` anahtarını yapıştır, uygulamayı durdurup yeniden çalıştır |
| Demo hesabıyla giriş reddediliyor | Demo verisi yüklenmemiş | `supabase db reset` |
| `git clone`: "Repository not found" | Repo özel; hesabın eklenmemiş ya da giriş yapılmamış | Daveti kabul et, `gh auth login`, sonra `gh auth setup-git` |
| `flutter doctor`: "cmdline-tools component is missing" | Command-line Tools kurulmamış | 4. bölüm, 2. adım |
| Windows: "Building with plugins requires symlink support" | Geliştirici Modu kapalı | Ayarlar → Geliştiriciler için → **Geliştirici Modu** açık; terminali yeniden aç |
| PowerShell: "The token '&&' is not a valid statement separator" | PowerShell 5.1 `&&` desteklemez | Komutları ayrı satırlarda çalıştır |
| PowerShell: betik çalıştırma engellendi (Scoop kurulumu) | Çalıştırma ilkesi | 6. bölümdeki `Set-ExecutionPolicy` satırı |
| `supabase start`: "failed to connect to the docker API at npipe:…" (Windows) ya da "Cannot connect to the Docker daemon" (macOS) | Docker Desktop kapalı | Docker Desktop'ı aç, balina simgesi "running" olunca tekrar dene |
| `supabase start`: port kullanımda (`54321`, `54322`…) | Başka bir Supabase projesi çalışıyor | O projede `supabase stop`, ya da `docker ps` ile çakışan konteyneri bul |
| `supabase test db` geçmiyor | Veritabanı eski ya da yarım kalmış | Önce `supabase db reset`, sonra tekrar `supabase test db` |
| `supabase db diff --linked` / `migration list --linked`: bağlantı zaman aşımı (`DbConfigLoginRoleStatusError`) | Bulut projesi kullanılmadığı için **duraklatılmış** (`supabase projects list` → `INACTIVE`) | Proje sahibi Supabase panelinden **Restore** eder. Bulut komutlarını yalnızca Büşra Tıraş (yedek: Gamze) çalıştırır |
| Emülatör açılırken çöküyor ("closed unexpectedly") | Yetersiz RAM (öneri 16 GB) ya da grafik sürücüsü | Docker ve diğer uygulamaları kapat; daha küçük bir emülatör seç; Device Manager → Edit → Graphics: **Software**; olmazsa gerçek telefon kullan |
| `git status`'ta beklemediğin `pubspec.lock` ya da `macos/Flutter/GeneratedPluginRegistrant.swift` değişikliği | `flutter pub get`, `flutter test` ya da editör bu dosyaları kendiliğinden yeniden yazar | Görevin bir paket eklemiyorsa **commit'leme**: `git checkout -- pubspec.lock macos/`. `git add -A` yerine yalnızca kendi dosyalarını ekle |
| `git push` "main dalına doğrudan push yasak" diyor | Kanca çalışıyor (doğru davranış) | Kendi dalını aç, oraya push et, PR aç |
| `flutter doctor`: "Android license status unknown" | Lisanslar kabul edilmedi | `flutter doctor --android-licenses` |
| Uygulama ağ yokken uzun süre yükleniyor kalıyor | Bilinen davranış ([#130](https://github.com/GamzeNurAslan/YaniBasi/issues/130)); kurulum hatası değil | Yaklaşık 15 sn sonra hata ve "Tekrar dene" görünür |

Burada olmayan bir sorunla karşılaşırsan ekip kanalına yaz. Çözüm bulununca bu tabloya bir PR ile ekle.

---

## 12. Kurulum bitti mi? Kontrol listesi

- [ ] `flutter --version` → 3.47.7
- [ ] `flutter doctor` → Android toolchain yeşil (Flutter satırında yalnızca "unknown channel" uyarısı olabilir)
- [ ] `docker info` hata vermiyor
- [ ] `supabase start` çalıştı; `supabase test db` → `Result: PASS`
- [ ] `.env.local.json` var, içinde yalnızca URL ve publishable key; `git status`'ta **görünmüyor**
- [ ] `flutter test` → hepsi geçti
- [ ] `flutter run --dart-define-from-file=.env.local.json` → emülatörde `ayse.demo@example.com` ile giriş yapıldı, ana sayfada "Merhaba" ve 24. hafta görünüyor
- [ ] `git config core.hooksPath` → `.github/hooks`
