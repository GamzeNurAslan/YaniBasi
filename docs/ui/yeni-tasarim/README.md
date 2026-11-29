# Yeni tasarım (v1.3, onaylandı)

- **Durum:** Onaylandı. Meyrem, 2026-11-29. Sarı tonu: kayısı (`#F9E3C3`).
- **Geçiş planı:** [docs/planlar/yeni-tasarim/plan.md](../../planlar/yeni-tasarim/plan.md)
- **Ne bu:** Uygulamanın yeni görsel tasarımı. 42 ekran ve bir tasarım sistemi panosu, Figma benzeri bir HTML tuvalinde. Kod değil, **referans**: Flutter'a geçiş plana göre yapılır.

## Nasıl bakılır

| Ne istiyorsun | Nereye bak |
|---|---|
| Bir ekranın tamamını görmek (en kolay) | `ekranlar/NN-ad.png`. Telefon tam boy açılmış, kaydırılan içerik de görünür. Altında o ekranın tasarım notları var |
| Bütün tuvali gezmek | `index.html` dosyasını Chrome veya Edge'de aç. İnternet gerekir (yazı tipleri Google Fonts'tan yüklenir) |
| Tek bir ekranı tarayıcıda açmak | `index.html?frame=f-ana` (çerçeve kimlikleri aşağıdaki tabloda) |
| Renk, yazı, bileşen değerleri | `index.html` → "00 Tasarım sistemi" panoları ya da plan §4 |

Tuvalde kasılma zamanlayıcı, tekme sayacı, nefes egzersizi ve su sayacı çalışır. Düğmelere dokunarak deneyebilirsin.

## Ekranlar

| No | Dosya | Çerçeve kimliği | Ekran |
|---|---|---|---|
| 01 | `ekranlar/01-acilis.png` | `f-acilis` | Açılış |
| 02 | `ekranlar/02-giris.png` | `f-giris` | Giriş |
| 03 | `ekranlar/03-kayit.png` | `f-kayit` | Kayıt |
| 04 | `ekranlar/04-sifre.png` | `f-sifre` | Şifre sıfırla |
| 05 | `ekranlar/05-sifre-ok.png` | `f-sifre-ok` | Bağlantı gönderildi |
| 06 | `ekranlar/06-riza.png` | `f-riza` | Açık rıza |
| 07 | `ekranlar/07-baslangic.png` | `f-baslangic` | Gebelik başlangıcı |
| 08 | `ekranlar/08-ana.png` | `f-ana` | Ana sayfa |
| 09 | `ekranlar/09-hafta.png` | `f-hafta` | Haftalık içerik |
| 10 | `ekranlar/10-takvim.png` | `f-takvim` | Gebelik takvimi |
| 11 | `ekranlar/11-canta.png` | `f-canta` | Hastane çantası |
| 12 | `ekranlar/12-tehlike.png` | `f-tehlike` | Tehlike işaretleri |
| 13 | `ekranlar/13-olcum.png` | `f-olcum` | Ölçümler |
| 14 | `ekranlar/14-olcum-ekle.png` | `f-olcum-ekle` | Ölçüm ekle |
| 15 | `ekranlar/15-belirti.png` | `f-belirti` | Belirtiler |
| 16 | `ekranlar/16-belirti-ekle.png` | `f-belirti-ekle` | Belirti ekle |
| 17 | `ekranlar/17-randevu.png` | `f-randevu` | Randevular |
| 18 | `ekranlar/18-randevu-detay.png` | `f-randevu-detay` | Randevu detayı |
| 19 | `ekranlar/19-randevu-form.png` | `f-randevu-form` | Randevu ekle |
| 20 | `ekranlar/20-profil.png` | `f-profil` | Profil |
| 21 | `ekranlar/21-gebelik.png` | `f-gebelik` | Gebelik bilgileri |
| 22 | `ekranlar/22-sonlandir.png` | `f-sonlandir` | Takibi sonlandır (alt sayfa) |
| 23 | `ekranlar/23-riza-geri.png` | `f-riza-geri` | Rızayı geri al (diyalog) |
| 24 | `ekranlar/24-rapor.png` | `f-rapor` | Rapor seçenekleri |
| 25 | `ekranlar/25-rapor-onizle.png` | `f-rapor-onizle` | Rapor önizleme |
| 26 | `ekranlar/26-bos.png` | `f-bos` | Boş durum |
| 27 | `ekranlar/27-hata.png` | `f-hata` | Bağlantı hatası |
| 28 | `ekranlar/28-yukleniyor.png` | `f-yukleniyor` | Yükleniyor (iskelet) |
| 29 | `ekranlar/29-araclar.png` | `f-araclar` | Araçlar sekmesi |
| 30 | `ekranlar/30-kasilma.png` | `f-kasilma` | Kasılma zamanlayıcı |
| 31 | `ekranlar/31-tekme.png` | `f-tekme` | Tekme sayacı |
| 32 | `ekranlar/32-nefes.png` | `f-nefes` | Nefes egzersizi |
| 33 | `ekranlar/33-dogum-plani.png` | `f-dogum-plani` | Doğum planı |
| 34 | `ekranlar/34-hatirlatici.png` | `f-hatirlatici` | Su ve vitamin |
| 35 | `ekranlar/35-bildirim.png` | `f-bildirim` | Bildirimler (kilit ekranı) |
| 36 | `ekranlar/36-yakin.png` | `f-yakin` | Acil durum kişisi |
| 37 | `ekranlar/37-health.png` | `f-health` | Health Connect aktarımı |
| 38 | `ekranlar/38-rutin.png` | `f-rutin` | Günlük rutin |
| 39 | `ekranlar/39-isimler.png` | `f-isimler` | Bebek isimleri |
| 40 | `ekranlar/40-saat.png` | `f-saat` | Akıllı saat ve bağlı kaynaklar |
| 41 | `ekranlar/41-uyari-ayar.png` | `f-uyari-ayar` | Yakınına haber ver |
| 42 | `ekranlar/42-uyari-an.png` | `f-uyari-an` | Uyarı anı |

## Önemli

- **Metinler:** Mevcut ekranlarda metin koddan gelir, tasarımdaki örnek metinden değil. Tasarım ile kod metni farklıysa kod kazanır (testler metne bakar). Yalnızca yeni ekranlarda tasarım metni kullanılır.
- **Örnek veriler sentetiktir:** Ayşe, Mehmet, Dr. Elif Kaya, ölçümler ve tarihler uydurmadır.
- **Bildirim metinleri:** Kilit ekranı metni `security-and-privacy.md §6.5` kuralına uyar (nötr metin). Tasarımdaki 35. ekran yalnızca görünüm örneğidir.
- **Değiştirme:** Bu klasör onaylanmış referanstır. Tasarım değişirse yeni sürüm notuyla (index.html → "Sürüm notları") ve PNG'ler yeniden üretilerek güncellenir.

## PNG'leri yeniden üretmek (Windows)

```powershell
$ids = "f-acilis f-giris ...".Split(" ")   # tablodaki çerçeve kimlikleri, sırayla
$i = 1; foreach ($id in $ids) {
  $n = "{0:D2}-{1}.png" -f $i, $id.Substring(2)
  Start-Process "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" -ArgumentList "--headless=new","--hide-scrollbars","--window-size=392,2800","--virtual-time-budget=4000","--screenshot=$PWD\ekranlar\$n","file:///$PWD/index.html?frame=$id" -Wait
  $i++
}
```

Ardından alttaki boş gri alanı kırp (Python PIL ile ya da elle).
