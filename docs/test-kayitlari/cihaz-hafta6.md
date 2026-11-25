# Cihaz test kaydı — hafta 6 (GC6.2)

- **Hazırlayan:** Büşra Yaşar (Claude Code ile)
- **Tarih:** 2026-11-24
- **Sürüm:** release APK, `main` @ `7fabfd4` (+ #172, #174 sonrası güncel main)
- **Veri:** yalnızca sentetik (örn. `ayse.demo@example.com`)
- **Sonuç işaretleri:** ✓ geçti · ✗ başarısız · ⏳ henüz denenmedi · — uygulanamaz

> C2 (gerçek telefon, bulut demo projesi, release APK) sonuçları 2026-11-25'te elle denenip kullanıcı tarafından bildirildi. C1 sonuçları emülatörde elle denenip kullanıcı tarafından bildirildi (2026-11-24). Sonuçlar cihazda denendikçe doldurulur; denenmeyen satır ⏳ kalır, sonuç uydurulmaz. Hata bulunursa GitHub Issue açılır ve "Not" sütununa numarası yazılır. Liste: [testing-strategy §6.1](../testing-strategy.md#61-manuel-cihaz-kontrolleri-gerçek-android-cihaz).

## Cihazlar

| Kod | Cihaz | Android sürümü | Tür (gerçek/emülatör) | Ekran |
|---|---|---|---|---|
| C1 | Pixel 7 (AVD) | 13 | emülatör | 1080x2400 |
| C2 | Samsung SM-A245F (Galaxy A24) | 16 | gerçek cihaz | 1080x2340 |

## Maddeler

| # | Madde | C1 | C2 | Not |
|---|---|---|---|---|
| 1 | Release APK ile Supabase'e bağlanılıyor (INTERNET izni) | ✓ | ✓ | |
| 2 | E1: kayıt ol + giriş → gebelik formu açılır | ✓ | ✓ | |
| 3 | E2: gebelik bilgisi kaydedilir | ✓ | ✓ | |
| 4 | E3: ana sayfa hafta ve TDT gösterir | ✓ | ✓ | |
| 5 | E4: kilo + tansiyon ölçümü → listede iki kayıt | ✓ | ✓ | |
| 6 | E5: randevu + iki soru → detayda iki soru | ✓ | ✓ | |
| 7 | E6: uygulama yeniden başlatılır → oturum ve kayıtlar korunur | ✓ | ✓ | |
| 8 | E7: çıkış → giriş ekranı, bildirimler iptal | ✓ | ✓ | |
| 9 | E8: ikinci kullanıcı A'nın verisini görmez | ✓ | ✓ | |
| 10 | Ağ yokken açılış: anlamlı hata, çökme yok | ✓ | ✗ | Uçak modunda açılış ekranı sürekli dönüyor, hata yok; ağ gelince kendiliğinden açıldı (#178) |
| 11 | Geri tuşu: sekmeler, form ekranları, kaydedilmemiş değişiklik uyarısı | ✓ | ✓ | |
| 12 | Klavye form alanlarını kapatmıyor | ✓ | ✓ | |
| 13 | Küçük ekran (≤ 360 dp) ve büyük yazı tipi | ✓ | ✓ | C2: yalnızca büyük yazı tipi denendi; ≤ 360 dp C1 emülatörde ✓ |
| 14 | Bildirim izni reddedilince randevu akışı çalışıyor | ✓ | ✓ | |
| 15 | Bildirim izni verilince hatırlatma doğru saatte; yeniden başlatma sonrası da | ✓ | ✓ | |
| 16 | Çıkış sonrası bildirim gelmiyor | ✓ | ✓ | |
| 17 | Saat dilimi değişince gebelik haftası ve randevu saati doğru | ✓ | ✓ | Saat dilimi Almanya: randevu 2 saat erken göründü, Türkiye'ye dönünce ilk saat geri geldi (aynı an, beklenen) |

## Hatalar

| Issue | Madde | Cihaz | Öncelik | Özet |
|---|---|---|---|---|
| #178 | 10 | C2 | Orta | Ağ yokken açılışta sonsuz yükleme, hata mesajı yok |
