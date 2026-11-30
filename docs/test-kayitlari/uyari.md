# YT-S4 — "Yakınına haber ver" telefon denemesi (sahte nabız kaynağıyla)

> **Durum: Geçti (2. deneme, 2026-11-30, Büşra Tıraş).** 1. deneme yarım kaldı, bulunan hatalar #225 ile düzeltildi; 2. denemede 14 adımın 14'ü oldu. **Telefonda sahte nabız verisiyle denendi** (nedeni aşağıda).
> Sonuç sütunlarını deneme sırasında doldur.

> **Not — gerçek nabız verisi yerine sahte kaynakla denendi.** Nedeni: bu
> telefonda (Samsung SM-A245F, Galaxy A24) nabız sensörü yok ve Samsung Health
> bu cihazda nabzın elle girilmesine izin vermiyor (yalnızca kilo ve boy; BT7.H5'te
> de görüldü). Bu yüzden Health Connect'e gerçek ya da elle nabız verisi
> yazılamıyor. Uyarı akışı (tetikleme, 60 sn sayım, iptal, SMS uygulamasının
> açılması) uygulamanın sahte Health Connect kaynağıyla denenir:
> `--dart-define=HEALTH_SOURCE=fake --dart-define=HEALTH_FAKE_HR=130`. Bu tanım
> verilince sahte kaynak, okunan aralığın son 15 dakikasına dakikada bir 130
> atım/dk nabız örneği koyar (varsayılan kapalı; testler ve normal derleme
> etkilenmez). Gerçek Health Connect'ten nabız okuma kodu (BT7.H4) otomatik
> testlerle ve `health` 13.3.2 kaynak koduyla doğrulandı; bu denemenin konusu
> değildir.

## Ortam

- Cihaz: **Samsung SM-A245F (Galaxy A24) · Android 16** (cihaz kimliği `R68W90294PY`)
- Kod: `main` `cd3b278` (YT-S1…S3 #221, düzeltme #225)
- Veritabanı: **yerel Supabase**, telefona USB üzerinden `adb reverse`
- Hesap: `ayse.demo@example.com` (yerel seed)
- Veri kaynağı: **sahte** Health Connect (`HEALTH_SOURCE=fake`, ekranda "Prototip" notu görünür), canlı nabız 130
- Acil durum kişisi: **kendi telefon numaran** (gerçek bir yakın değil)

## Hazırlık (PowerShell, bilgisayarda)

Her komutu sırayla, ayrı satır olarak çalıştır.

1. Projeye geç ve güncel `main`'i al:
   ```powershell
   cd C:\projeler\YaniBasi
   git switch main
   git pull
   ```
2. Docker Desktop açık olsun. Yerel Supabase'i başlat (zaten çalışıyorsa "already running" der, sorun değil):
   ```powershell
   supabase start
   ```
3. Telefonu USB ile bağla (USB hata ayıklama açık). Telefonun göründüğünü kontrol et; listede `R68W90294PY` olmalı:
   ```powershell
   adb devices
   flutter devices
   ```
4. Telefonun bilgisayardaki yerel Supabase'e ulaşması için:
   ```powershell
   adb reverse tcp:54321 tcp:54321
   ```
5. Uygulamayı sahte kaynak ve canlı nabız 130 ile telefona kur ve aç (birkaç dakika sürer):
   ```powershell
   flutter run --release -d R68W90294PY --dart-define-from-file=.env.local.json --dart-define=HEALTH_SOURCE=fake --dart-define=HEALTH_FAKE_HR=130
   ```
   Uygulama açılınca terminali kapatma (kapatırsan uygulama telefonda kalır, sorun değil).

## Telefonda hazırlık

6. `ayse.demo@example.com` ile giriş yap.
7. **Araçlar → Yakınımı ara**: Adı `Deneme`, Yakınlığı `Diğer`, Telefon **kendi numaran** → **Kaydet**.
8. **Profil → Bağlı kaynaklar**: "Prototip: uydurma kaynak kullanılıyor." notunu ve dört izin çipinin tikli olduğunu gör.
9. **Yakınına haber ver** satırına dokun. Alanların **boş** geldiğini ve anahtarın **kapalı ve pasif** olduğunu gör (uygulama değer önermiyor).

## 1. deneme (2026-11-30) — sonuç ve bulunan hata

Ortam: release, `HEALTH_SOURCE=fake`, `HEALTH_FAKE_HR=130`; değerler nabız 60, süre 5 dk.

| # | Adım | Sonuç |
|---|---|---|
| 1 | Değerleri yaz, gidecek mesaj | Geçti: mesajda 130 ve konum yok |
| 2–3 | Deneme uyarısı, 60 sn | Geçti: "Deneme bitti…" yazdı, SMS açılmadı |
| 4 | Anahtarı aç (kapatıp tekrar açıldı), arka plana alıp dön, 5 dk bekle | **Kaldı:** gerçek uyarı hiç açılmadı. Deneme ekranı kapatılmadan arka plandan dönünce bir uyarı ekranı daha açıldı |
| 5–13 | — | Yapılamadı |

**Bulunan hatalar** (düzeltme: `fix/yts4-uyari-tetikleme`):

1. **Anahtar açılınca kontrol eski kuralı okuyordu.** İzleyici, kural değiştiği anda kontrolü başlatıyordu; kontrol kuralı `.future` üzerinden okuduğu için o anda hâlâ "kapalı" görüyor ve "etkin değil" diyordu. Bu yüzden anahtarı açmak hemen uyarı açmıyordu; uyarı ancak 5 dakikalık zamanlayıcıda ya da uygulamaya dönünce gelebiliyordu. Düzeltme: kontrol kuralın güncel değerini okur, izleyici kontrolü bildirim bittikten sonra başlatır.
2. **Uyarı ekranı açıkken de kontrol yapılıyordu.** Deneme ekranı açıkken uygulamaya dönülünce gerçek uyarı tetiklendi, "son uyarı" anı yazıldı (30 dk soğuma başladı) ve denemenin üstüne ikinci bir ekran açıldı. Sonraki bütün denemeler soğumaya takıldı; ekranda bunu gösteren bir şey yoktu. Düzeltme: deneme ya da gerçek, bir uyarı ekranı açıkken kontrol yapılmaz ve soğuma başlamaz.
3. **Soğuma görünmüyor ve sıfırlanamıyordu.** Düzeltme: ayar ekranı soğumayı yazar ("Son uyarı 08:12 · yeni uyarı en erken 08:42"); anahtar kapalıdan açığa alınınca soğuma sıfırlanır.

Sorulan noktalar: (a) deneme uyarısı soğuma başlatmıyordu, ama deneme açıkken tetiklenen gerçek uyarı başlatıyordu (hata 2). (b) Uygulamaya dönünce kontrol çalışıyordu; anahtar açılınca eski kuralı okuyordu (hata 1). (c) Sahte canlı nabız release'te de var; son 10 dakikada 11 örnek verir, 5 dakikalık pencerede 6 örnek ve %100 kapsam: yeterli. (d) Dönüşte açılan ikinci ekran, deneme açıkken tetiklenen gerçek uyarıydı (hata 2).

## 2. deneme — adımlar ve sonuç

Önce bilgisayarda "Hazırlık" adımlarını yeniden yap (güncel `main` ve yeniden kurulum şart). Telefonda uygulama ayarları duruyorsa adım 6–9 atlanabilir.

| # | Adım | Beklenen | Görülen | Saat |
|---|---|---|---|---|
| 1 | Yakınına haber ver: anahtar **kapalı**, nabız `60`, süre `5` | Gidecek mesajda "5 dakikadır … (Yanıbaşı, Ayşe)"; 130 ve konum yok | Oldu: anahtar kapalıydı, değerler 95/5'ti, 60/5 yapıldı; mesajda 130 ve konum yok | 30.11.2026 |
| 2 | **Deneme uyarısı gönder**, dokunma, 60 sn bekle | "Deneme bitti…"; SMS açılmaz. "İyiyim, iptal et" ile kapat | Oldu: deneme ekranı, 60 sn, "Deneme bitti…", SMS açılmadı; iptal ile ayara döndü | 30.11.2026 |
| 3 | Anahtarı **aç** | Birkaç saniye içinde gerçek uyarı ("Akıllı saat" etiketi, "Nabzın 5 dakikadır belirlediğin sınırın üstünde", 60 sn) | Oldu: uyarı hemen açıldı, "Akıllı saat", 60 sn | 30.11.2026 |
| 4 | **Hiçbir şeye dokunma**, 60 sn bekle | SMS uygulaması kendi numaran ve mesaj yazılı açılır | Oldu: 60 sn sonra SMS uygulaması açıldı | 30.11.2026 |
| 5 | Mesajı kontrol et (istersen kendi numarana gönder) | "Saatindeki nabız ölçümü 5 dakikadır belirlediği sınırın üzerinde. Ulaşmayı dene. (Yanıbaşı, Ayşe)"; 130 ve konum yok; boşluklarda `+` yok | Oldu: alıcı kendi numara; 130 ve konum yok; `+` yok | 30.11.2026 |
| 6 | Uygulamaya dön; Yakınına haber ver ekranına bak | Koyu kartta "Son uyarı SS:DD · yeni uyarı en erken SS:DD" | Oldu: "Son uyarı 18:59 · yeni uyarı en erken 19:29" | 30.11.2026 |
| 7 | Uygulamayı arka plana al, 10 sn sonra geri dön | Uyarı **açılmaz** (soğuma) | Oldu: uyarı açılmadı | 30.11.2026 |
| 8 | Anahtarı **kapat**, sonra **aç** | Soğuma sıfırlanır; birkaç saniye içinde uyarı açılır | Oldu: uyarı yeniden açıldı | 30.11.2026 |
| 9 | **İyiyim, iptal et** | Ekran kapanır, SMS açılmaz | Oldu: ekran kapandı, SMS açılmadı | 30.11.2026 |
| 10 | Anahtarı kapat, aç; uyarıda **Şimdi yaz: Deneme** | SMS uygulaması hemen, mesaj yazılı açılır | Oldu: SMS hemen açıldı | 30.11.2026 |
| 11 | Anahtarı kapat, aç; uyarıda **112** | Arama ekranı 112 yazılı açılır; **aramayı başlatma**. Sonra uygulamaya dön, "İyiyim, iptal et" | Oldu: arama ekranı 112 yazılı açıldı, arama başlatılmadı | 30.11.2026 |
| 12 | Anahtar açıkken **Deneme uyarısı gönder**; deneme açıkken uygulamayı arka plana alıp geri dön | Üstüne ikinci bir uyarı açılmaz; yalnızca deneme ekranı | Oldu: yalnızca deneme ekranı; ikinci uyarı açılmadı | 30.11.2026 |
| 13 | Uygulama arka plandayken 10 dk bekle (telefonu kullanma) | Uyarı **gelmez** (seçenek A: yalnızca uygulama açıkken) | Oldu: 10 dk arka planda uyarı gelmedi | 30.11.2026 |
| 14 | Anahtarı **kapat** | Deneme bitti | Oldu: anahtar kapatıldı | 30.11.2026 |

## Bitince (PowerShell)

```powershell
adb reverse --remove-all
```

İstersen yerel Supabase'i durdur: `supabase stop`.

## Kabul

- [x] Tetikleme, iptal, şimdi yaz ve SMS uygulamasının açılması cihazda görüldü (sahte nabız kaynağıyla)
- [x] Mesajda nabız değeri ve konum yok
- [x] Gerçek bir kişiye mesaj gitmedi (yalnızca kendi numaran)
- [x] Not: gerçek Health Connect nabız verisiyle denenemedi (cihazda sensör yok, elle giriş yok)
