# Yeni tasarım fark listesi (YT.K, 2026-11-30)

**Yöntem:** Emülatör yok. Ekranlar test ortamında gerçek yazı tipleriyle **360 dp** genişlikte çizildi (`test/_gorsel/`, commit'lenmez) ve `docs/ui/yeni-tasarim/ekranlar/` PNG'leriyle tek tek karşılaştırıldı. Test çiziminde ikonlar kare görünür; bu bir fark değildir. Ayrıca `test/widget/app/yt11_tasma_test.dart` 18 ekranı 360×640 + 1,3 yazı ölçeğinde taşmaya karşı tarıyor.

**Genel kural:** Ekrandaki metinler **koddan** gelir (`devir-ve-kararlar.md` §1). PNG'deki metin farklıysa kod korundu; bu satırlar "metin (kod)" diye işaretli ve fark sayılmaz.

Durum: **Uyumlu** · **Küçük fark** (bilerek; karar notunda) · **Düzeltildi** · **Açık** (düzeltme görevi) · **Karşılaştırılmadı** (nedeni yazılı).

| # | Ekran | Durum | Not |
|---|---|---|---|
| 01 | Açılış | Karşılaştırılmadı | Yerel açılış rengi `#2F5D50` (#216); Flutter açılış ekranı YT4'te (Gamze) karşılaştırıldı. Cihazda bakılmalı |
| 02 | Giriş | Uyumlu | Başlık "Hoş geldin" — metin (kod); üst çizim oranları biraz farklı |
| 03 | Kayıt | Karşılaştırılmadı | YT4 (Gamze); giriş ekranıyla aynı düzen (`auth_form_layout`) |
| 04 | Şifre | Karşılaştırılmadı | YT4 (Gamze) |
| 05 | Şifre başarı | Küçük fark | Ayrı ekran yok (karar §3.3-8) |
| 06 | Rıza | Uyumlu | Düğme "Onayla" (karar §3.3-7) |
| 07 | Başlangıç | Karşılaştırılmadı | YT4 (Gamze); takvimli tarih seçimi ve "Bu tarihe göre" kartı taşma testinde |
| 08 | Ana sayfa | Karşılaştırılmadı | YT5.1 (Gamze); "3 soru hazır" ana sayfada yok (karar §3.3-3) |
| 09 | Hafta detayı | Uyumlu | Kullanıcının haftası kil nokta (#216) |
| 10 | Gebelik takvimi | Küçük fark | 40. hafta düz kil kenar (kesik çizgi değil); geçmiş randevular nokta almaz (#216) |
| 11 | Çanta | Uyumlu | Kategoriler + "Yalnızca eksikleri göster" (#215, #216) |
| 12 | Tehlike işaretleri | **Düzeltildi** (YT.F1) | 112 düğmesi koyu kartta beyaz çerçeveli yeşildi → beyaz düğme; yakın kişi düğmesi beyaz çerçeveli; liste satırları ayırıcılı ve kalın. Kalan: başlık AppBar'da ("Ne zaman hemen yardım almalısın?"), PNG'de kartın içinde — metin (kod) |
| 13 | Ölçümler | Küçük fark | Değer başlığın altında (360 dp / 1,3'te sağa sığmıyor); grafik başlığında büyük son değer yok (#215) |
| 14 | Ölçüm ekle | Uyumlu | Büyük serif rakam (`BigValueField`), tür ön seçimi (#216) |
| 15 | Belirtiler | Uyumlu | "Son 7 gün" şeridi, `SeverityBars` |
| 16 | Belirti ekle | Küçük fark | "Ne zaman?" çipleri yok; uyarı metni her durumda görünür (BY3.2 AC-2) |
| 17 | Randevular | Uyumlu | "İptal edildi" — metin (kod) |
| 18 | Randevu detayı | **Düzeltildi** (YT.F2) | Kesikli "Yeni bir soru yaz" alanı, tek kartta ayırıcılı kompakt satırlar, sayfayla birlikte kayar. Kalan: düzenle/sil ikonları satırın altında (PNG’de yok; davranış korunsun diye) |
| 19 | Randevu ekle | Uyumlu | Etiketler "Doktor adı", "Kaydet" — metin (kod) |
| 20 | Profil | Küçük fark | "Kaynaklar ve sorumluluk", "Hakkında" satırları yok (ekranları yok) |
| 21 | Gebelik bilgileri | Küçük fark | "Takibi sonlandır" başlığı yok (alt sayfadaki düğmeyle karışır); düğme "Gebelik takibini sonlandır" — metin (kod) |
| 22 | Takibi sonlandır | Uyumlu | Alt sayfa |
| 23 | Rızayı geri al | Uyumlu | İkon ve başlık ortada (Material diyaloğu); PNG'de solda |
| 24 | Rapor seçenekleri | Küçük fark | Tür yanında "N kayıt" yok; dönem çipleri "Son 30 gün / Gebelik başından beri" — metin (kod) |
| 25 | Rapor önizleme | Küçük fark | "İndir" düğmesi yok (indirme mekanizması yok) |
| 26 | Boş durum | Uyumlu | Randevu boş durumu; FAB yalnızca ikon |
| 27 | Hata | Uyumlu | `ErrorState`; başlık ve bölümlü kontrol yerinde (Takip, Randevular) |
| 28 | Yükleniyor | Karşılaştırılmadı | `AsyncValueView` iskeleti (YT2.1); otomatik testlerde "Yükleniyor" etiketi var |
| 29 | Araçlar | Küçük fark | Çanta satırında ilerleme ve doğum planında "N tercih" yok (#215) |
| 30 | Kasılma | Uyumlu | "Sıfırla" liste altında (#215) |
| 31 | Tekme | Uyumlu | Zaman şeridi (#218) |
| 32 | Nefes | Uyumlu | Ekran açık kalır (#216) |
| 33 | Doğum planı | Küçük fark | "PDF olarak önizle" yok (rapor ekranı aynı işi yapar) |
| 34 | Su ve vitamin | Küçük fark | Başlık "Su takibi", rota `/araclar/su` — metin (kod) |
| 35 | Bildirim | Karşılaştırılmadı | Sistem bildirimi; metinler plana göre nötr ("Su içme hatırlatman", "Günlük hatırlatman var"), PNG metinleri yalnızca örnek. Cihazda bakılmalı |
| 36 | Acil kişi | Küçük fark | "Rehberden seç" yok (paket gerekir); düğmede Türkçe ek yok ("Mehmet kişisini ara · eşim") |
| 37 | Health Connect aktarımı | Küçük fark | Tür çipleri "Kilo (3)" biçiminde — metin (kod) |
| 38 | Rutin | Uyumlu | Bal kart + ilerleme |
| 39 | İsimler | Uyumlu | Favoriler / Diğer adaylar, yıldız |
| 40 | Bağlı kaynaklar | Uyumlu | (#220, #221) |
| 41 | Uyarı ayarı | Uyumlu | Mesajda Türkçe ek yok ("(Yanıbaşı, Ayşe)") |
| 42 | Uyarı anı | Küçük fark | "Şimdi yaz: Mehmet" (ek yok); kilit ekranında açılmaz (yeni izin gerekir) |

## Düzeltme görevleri

- **YT.F1 — Tehlike işaretleri kartı** (bu dalda yapıldı): 112 ve yakın kişi düğmeleri, liste satırları.
- **YT.F2 — Randevu detayında soru listesi** (yapıldı, `feature/yt-f2-sorular`): kesikli "Yeni bir soru yaz" alanı, onay kutulu kompakt satırlar, iç kaydırma yerine sayfayla birlikte kaydırma. Davranış (ekleme, işaretleme, sıralama, cevap notu) değişmez; `appointment_detail_screen_test.dart` yeşil kalmalı.

## Cihazda bakılması gerekenler

01 (açılış), 35 (bildirim), 42 (uyarı anı, YT-S4 sırasında: `docs/test-kayitlari/uyari.md`), su/vitamin bildiriminin gelmesi (YT10).
