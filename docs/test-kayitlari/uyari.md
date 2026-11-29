# YT-S4 — "Yakınına haber ver" telefon denemesi (sahte nabız kaynağıyla)

> **Durum:** Bekliyor (Büşra Tıraş, 2026-12-01 sabah). Sonuç sütunlarını deneme
> sırasında doldur.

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
- Kod: `main` (YT-S1…S3 #221 ve bu dalın birleşmiş hâli)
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

## Adımlar ve sonuç

| # | Adım | Beklenen | Görülen | Saat |
|---|---|---|---|---|
| 1 | "Nabız şunun üstünde" = `60`, "En az şu kadar" = `5` yaz; anahtarı **henüz açma** | Anahtar etkin olur; "Gidecek mesaj"ta "5 dakikadır … (Yanıbaşı, Ayşe)"; değer ve konum yok | | |
| 2 | **Deneme uyarısı gönder** | Koyu tam ekran, "Deneme" etiketi, 60 sn sayım. **Dokunma**, süre dolsun | | |
| 3 | 60 sn bekle | "Deneme bitti: gerçek uyarıda şimdi mesaj açılırdı." yazar; **SMS uygulaması açılmaz**. "İyiyim, iptal et" ile kapat | | |
| 4 | Anahtarı **Aç** | Birkaç saniye içinde gerçek uyarı ekranı açılır ("Akıllı saat" etiketi, "Nabzın 5 dakikadır belirlediğin sınırın üstünde", 60 sn sayım) | | |
| 5 | **Hiçbir şeye dokunma**, 60 sn bekle | SMS uygulaması **kendi numaran** ve mesaj yazılı açılır | | |
| 6 | Mesajı oku, istersen gönder (kendi numarana) | "Saatindeki nabız ölçümü 5 dakikadır belirlediği sınırın üzerinde. Ulaşmayı dene. (Yanıbaşı, Ayşe)"; **130 ya da konum yok**; boşluklar doğru (`+` yok) | | |
| 7 | Uygulamaya dön; Profil → Bağlı kaynaklar → Yakınına haber ver → anahtarı kapat, tekrar aç | Uyarı **açılmaz** (30 dk soğuma) | | |
| 8 | Uygulamayı arka plana al (ana ekran tuşu), 10 dk bekle, telefonu kullanma | Uyarı **gelmez** (seçenek A: yalnızca uygulama açıkken) | | |
| 9 | Adım 5'ten **en az 30 dk** sonra uygulamayı aç | Uyarı ekranı açılır | | |
| 10 | **İyiyim, iptal et** | Ekran kapanır, SMS açılmaz | | |
| 11 | Adım 9'dan 30 dk sonra uygulamayı aç; uyarıda **Şimdi yaz: Deneme** | SMS uygulaması hemen, mesaj yazılı açılır | | |
| 12 | Herhangi bir uyarıda **112** | Arama ekranı 112 yazılı açılır; **aramayı başlatma** | | |
| 13 | Profil → Bağlı kaynaklar → Yakınına haber ver → anahtarı **kapat** | Deneme bitti, uyarı artık gelmez | | |

Kısa yol: 30 dakika beklemek istemezsen adım 9–11'i atla; adım 10 (iptal) ve 11 (şimdi yaz) otomatik testlerde de doğrulandı (`test/widget/health_alert/alert_flow_test.dart`). Atladıysan "Görülen" sütununa "atlandı (otomatik test)" yaz.

## Bitince (PowerShell)

```powershell
adb reverse --remove-all
```

İstersen yerel Supabase'i durdur: `supabase stop`.

## Kabul

- [ ] Tetikleme, iptal ve SMS uygulamasının açılması cihazda görüldü (sahte nabız kaynağıyla)
- [ ] Mesajda nabız değeri ve konum yok
- [ ] Gerçek bir kişiye mesaj gitmedi (yalnızca kendi numaran)
- [ ] Not: gerçek Health Connect nabız verisiyle denenemedi (cihazda sensör yok, elle giriş yok)
