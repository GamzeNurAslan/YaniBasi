# YT-S1, YT-S2, YT-S3 — "Yakınına haber ver" (seçenek A; PNG 41, 42)

Karar: Q18 / ADR-007 "Uyarı" (YT-S0). Veri yalnızca cihazda (`LocalStore`, kullanıcıya özel anahtar): kural ve "son tetikleme" anı. Nabız değerleri saklanmaz, loglanmaz. Yeni paket ve izin yok; `AndroidManifest.xml`'e `<queries>` (sms/smsto) eklendi (izin değil). Migration, RLS yok.

## Kabul ölçütleri
- **AC-1 (S1) Kural:** `HeartRateAlertRule { enabled, thresholdBpm?, minutes? }`; alanlar boş başlar (uygulama değer önermez); nabız 60–220, dakika 5–60; bozuk/eski/aralık dışı JSON kapalı kurala düşer.
- **AC-2 (S1) Ayar ekranı (41, `/profil/baglantilar/uyari`):** koyu kartta anahtar (iki değer geçerli ve acil durum kişisi varken açılır; değilse neden yazılı), "Ne zaman?" iki alan, "Sınırı doktorunla konuşarak belirle…" notu, "Kime?" (kişi kartı + "Değiştir" ya da "Önce acil durum kişisi ekle" → `/araclar/yakin`), "Gidecek mesaj" önizlemesi, "Mesaja sağlık değeri ya da konum eklenmez", tıbbi sınır notu, "Deneme uyarısı gönder" (`/uyari?deneme=1`). "Bağlı kaynaklar"da "Yakınına haber ver · Açık/Kapalı" satırı.
- **AC-3 (S1) Mesaj:** "Saatindeki nabız ölçümü <dk> dakikadır belirlediği sınırın üzerinde. Ulaşmayı dene. (Yanıbaşı, <Ad>)". Türkçe ek yazılmaz; nabız değeri ve konum yok.
- **AC-4 (S2) Değerlendirme:** saf fonksiyon; pencere `[now − dk, now]`, ≥ 3 örnek, hepsi `>` sınır, kapsam ≥ %80 → tetikle; 30 dk soğuma; kural kapalı/eksikse etkin değil.
- **AC-5 (S3) Tetikleme:** yalnızca uygulama ön plandayken ve kural etkinken 5 dakikada bir + açılışta/ön plana dönüşte + "Kayıtları oku" sonrası; arka planda zamanlayıcı durur. Tetiklenince son tetikleme anı yerelde, `/uyari` açılır.
- **AC-6 (S3) Uyarı anı (42):** koyu tam ekran, 60 sn geri sayım (ten rengi halka), "İyiyim, iptal et" (en büyük), "Şimdi yaz: <Ad>", "112"; geri tuşu = iptal. Süre dolunca ya da "Şimdi yaz": SMS uygulaması mesaj yazılı açılır (`sms:<numara>?body=…`), gönderen kullanıcı. Açılamazsa "Mesaj uygulaması açılamadı." + "Ara". Deneme kipinde SMS açılmaz.

## Tehdit modeli (üçüncü kişiye mesaj)
| # | Kötüye kullanım / risk | AC-S |
|---|---|---|
| T1 | Yanlış alarmla gerçek kişiye mesaj gider | **AC-S1:** önce kullanıcıya 60 sn sorulur, en büyük düğme iptal; SMS kendiliğinden gönderilmez (kullanıcı gönderir); 30 dk soğuma |
| T2 | Mesajla sağlık verisi ya da konum sızar | **AC-S2:** mesaj sabit; testte gövdede nabız değeri yok, konum yok |
| T3 | Uygulama sınır önererek tıbbi yorum yapar | **AC-S3:** alanlar boş başlar; varsayılan değer yok (test) |
| T4 | Arka planda gizli okuma | **AC-S4:** arka planda zamanlayıcı durur (test); kural kapalıyken okuma yapılmaz (test) |
| T5 | Başka kullanıcının kuralı/kişisi kullanılır | **AC-S5:** anahtarlar `userKey(userId, …)`; çıkışta oturum değişince sağlayıcılar sıfırlanır |
| T6 | Nabız değerleri loglanır/saklanır | **AC-S6:** yalnızca "son tetikleme" anı yazılır; `print`/`log` yok |

## Davranış sözleşmesi (S2)
| Durum | Sonuç |
|---|---|
| Boş liste / 2 örnek | yeterli veri yok |
| Hepsi yüksek, kapsam %50 | yeterli veri yok |
| Hepsi yüksek, kapsam %90 | tetikle |
| Biri sınıra eşit / biri düşük | tetikleme yok |
| Son tetiklemeden 29 dk / 30 dk sonra | soğuma / tetikle |
| `enabled: false` ya da eksik | etkin değil |
| Uyarı ekranı (deneme dahil) açık | değerlendirme yok (`screenOpen`), soğuma yazılmaz |
| Anahtar kapalıdan açığa | 30 dk soğuma sıfırlanır; kontrol hemen çalışır |
| UTC örnek, yerel `now` | doğru pencere |

## Test eşlemesi
AC-1, AC-3, AC-4: `test/unit/health_alert/heart_rate_alert_test.dart`; AC-2: `test/widget/health_alert/alert_flow_test.dart` ("ayar ekranı"), `connected_sources_test.dart` ("uyarı satırı"); AC-5: `alert_flow_test.dart` ("tetikleme": sahte kaynakla uçtan uca, kural kapalıyken okuma yok, arka planda kontrol yok); AC-6: `alert_flow_test.dart` ("uyarı anı görünümü", "uyarı anı ekranı": SMS adresi, iptal, deneme, açılamazsa). Görsel: PNG 41, 42 ile 360 dp'de. **Cihaz:** YT-S4 (`docs/test-kayitlari/uyari.md`).

## Plandan sapmalar (karar notu)
- SMS adresi `Uri.parse('sms:<n>?body=' + encodeComponent(...))`: plandaki `queryParameters` boşluğu `+` yapar, bazı SMS uygulamaları `+` gösterir.
- Kilit ekranında tam ekran açılış (`USE_FULL_SCREEN_INTENT`) yok: yeni izin gerekir; seçenek A'da uygulama zaten açıkken çalışır.
- "Şimdi yaz" düğmesi eksiz: "Şimdi yaz: Mehmet"; alt metin "yakınına (Mehmet)".

## YT-S4 1. deneme sonrası düzeltme (2026-11-30)
- **AC-7:** Anahtar açılınca kontrol güncel kuralla hemen çalışır (önce: `.future` eski değeri veriyordu).
- **AC-8:** Bir uyarı ekranı (deneme ya da gerçek) açıkken değerlendirme yapılmaz, soğuma başlamaz, ikinci uyarı açılmaz.
- **AC-9:** Ayar ekranı soğumayı yazar ("Son uyarı SS:DD · yeni uyarı en erken SS:DD"); anahtar kapalıdan açığa alınınca soğuma sıfırlanır.

Test eşlemesi: `test/widget/health_alert/yts4_bulgu_test.dart`.
