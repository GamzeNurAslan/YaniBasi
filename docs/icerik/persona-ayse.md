# Demo personası: Ayşe, 24. hafta

> **Bu bir öğrenci projesidir.** Ayşe uydurma (sentetik) bir kişidir; gerçek bir kişi, hasta veya sağlık kaydıyla ilgisi yoktur. Aşağıdaki adlar, ölçümler ve randevular yalnızca uygulamayı anlatmak içindir. Hiçbir değer tıbbi bir örnek veya referans değildir; uygulama değerleri yorumlamaz.

Bu belge demo senaryosunun ham maddesidir. Gamze bunu G7.2'de demo senaryosuna dönüştürür.

## 1. Hikâye

Ayşe, ilk gebeliğinin 24. haftasında. Masa başı bir işte çalışıyor. Ölçümlerini bir defterde tutuyor ama kontrole giderken doktoruna sormak istediklerini hep unutuyor. Önümüzdeki hafta bir kontrolü var ve hastane çantasını hazırlamaya yeni başlamış. Yanıbaşı ile ölçümlerini, randevusunu, sorularını ve hazırlık listesini tek yerde tutmak istiyor.

Demoda Ayşe'nin bir sabahı gösterilir: uygulamayı açar, haftasına bakar, ölçümünü girer, yaklaşan randevusuna bir soru ekler ve çantasındaki bir maddeyi işaretler.

## 2. Hesap ve ortam

| Ortam | Hesap | Veri |
|---|---|---|
| **Yerel** (`supabase db reset` sonrası, emülatör) | `ayse.demo@example.com` | Seed hazır (bölüm 3). Şifre: [kurulum.md §9](../kurulum.md) |
| **Bulut demo projesi** | Ekibin demo hesabı (bilgiler ekibin özel kanalında) | Seed yoktur; veriler bölüm 4'teki gibi elle girilir |

Yerel seed tarihleri **göreli**dir: Ayşe her `db reset` sonrası tam 24+0 haftadadır; bu yüzden aşağıda gerçek takvim tarihi yerine "bugün" ve "N gün önce/sonra" yazılır. Seed yalnızca yerel veritabanı içindir, buluta uygulanmaz.

## 3. Hazır veri (seed, BT7.2)

Aşağıdakiler `supabase/seed.sql` ile birebir aynıdır (kaynak: o dosya). Demodan önce `supabase db reset` çalıştırılırsa bu durum garantidir.

| Alan | Değer |
|---|---|
| Ad | Ayşe |
| Gebelik | Son adet tarihi = bugünden 168 gün önce → **24 hafta 0 gün**, 2. trimester; tahmini doğum tarihi bugünden 112 gün sonra |
| Rıza | 20 gün önce verilmiş (rıza ekranı gösterilmez) |
| Kilo | Haftada bir, 10 kayıt: 62,0 kg → 66,5 kg (haftada +0,5 kg); en son kayıt bugün, notu "Sabah, kahvaltıdan önce" |
| Tansiyon | 3 kayıt: 14 gün önce 112/72 (nabız 78), 7 gün önce 115/74, 1 gün önce 110/70 (nabız 80) |
| Nabız, kan şekeri | Kayıt yok (demoda girilir) |
| Geçmiş randevu | "Ayrıntılı ultrason", 28 gün önce 14:00, Dr. Deniz Örnek, Örnek Hastanesi 2. kat, **Tamamlandı**; sorusu "Bebeğin gelişimi haftasına uygun mu?" (soruldu), cevap notu "Gelişim haftasına uygun dendi." |
| Yaklaşan randevu | "24. hafta kontrolü", 7 gün sonra 14:00, Dr. Deniz Örnek, Örnek Hastanesi 2. kat, not "Şeker yükleme testi konuşulacak.", hatırlatma **1 gün önce**, **Planlandı** |
| Yaklaşan randevunun soruları | 1) "Şeker yükleme testine aç mı gitmeliyim?" 2) "Demir takviyesine devam etmeli miyim?" (ikisi de sorulmadı) |
| Hazırlık listesi | Hastane çantası **5/30**: kimlik kartı, gebelik takip dosyası, sabahlık, terlik, bebek zıbını işaretli |
| Belirti günlüğü | Boş |

İkinci demo hesabı `elif.demo@example.com` (10. hafta, 2 kilo kaydı) yalnızca "iki hesap birbirinin verisini görmez" gösterimi içindir.

## 4. Bulutta elle girilecek veri

Bulut demo projesinde seed olmadığı için, demodan önce (veya demo sırasında) şu sırayla girilir. Tarihler "bugün"e göre hesaplanır.

1. **Başlangıç formu:** ad Ayşe; **Son adet tarihimi biliyorum**; tarih = bugünden 168 gün önce → ana sayfada 24 hafta 0 gün.
2. **Kilo:** haftada bir, 62,0 / 62,5 / … / 66,5 kg (10 kayıt; tarihleri 63 gün önceden bugüne). Grafik için birkaç kayıt yeterlidir; demo öncesi grafiğin çizildiğini kontrol et.
3. **Tansiyon:** 14 gün önce 112/72 (nabız 78), 7 gün önce 115/74, 1 gün önce 110/70 (nabız 80).
4. **Geçmiş randevu:** "Ayrıntılı ultrason", 28 gün önce 14:00, Dr. Deniz Örnek, Örnek Hastanesi 2. kat; soru "Bebeğin gelişimi haftasına uygun mu?" işaretli, cevap notu "Gelişim haftasına uygun dendi."; durum Tamamlandı.
5. **Yaklaşan randevu:** "24. hafta kontrolü", 7 gün sonra 14:00, aynı doktor ve yer, not "Şeker yükleme testi konuşulacak.", hatırlatma 1 gün önce; iki soru (bölüm 3'teki gibi).
6. **Hazırlık listesi:** kimlik kartı, gebelik takip dosyası, sabahlık, terlik, bebek zıbını işaretlenir.

## 5. Demo sırası (yaklaşık 8–10 dakika)

Her adımın ekran görüntüsü [docs/sunum/ekranlar/](../sunum/ekranlar/) altındadır.

| # | Ekran | Yapılacak | Ayşe'nin ihtiyacı (söylenecek cümle) | Görüntü |
|---|---|---|---|---|
| 1 | Giriş | `ayse.demo@example.com` ile giriş | "Hesabım var, giriş yapıyorum." | `01-giris` |
| 2 | Ana sayfa | Haftaya bak: 24 hafta 0 gün, tahmini doğum tarihi | "Kaçıncı haftada olduğumu bir bakışta görüyorum." | `05-ana-sayfa` |
| 3 | Haftalık içerik | **Bu haftayı oku** | "Bu haftanın bilgisini okuyorum." | `07-hafta-detay` |
| 4 | Takip | **Takip** sekmesi: kilo grafiği ve liste | "Defterde tuttuğum kilolarım artık grafikte." | `13-takip` |
| 5 | Ölçüm ekle | **+** → Tansiyon → **113 / 72** → Kaydet | "Bu sabahki tansiyonumu ekliyorum." | `14-olcum-yeni` |
| 6 | Ölçüm ekle | **+** → Kan şekeri → **92** → Açlık → Kaydet | "Kan şekerimi de buraya yazıyorum." | `14-olcum-yeni` |
| 7 | Randevular | Yaklaşan randevuya dokun | "Haftaya kontrolüm var." | `17-randevular`, `18-randevu-detay` |
| 8 | Randevu soruları | Yeni soru: **"Doğum öncesi eğitim sınıfına ne zaman başlamalıyım?"** → Ekle; ilk soruyu **Soruldu** diye işaretle | "Doktora soracaklarımı artık unutmuyorum." | `19-randevu-sorular` |
| 9 | Hazırlık | Ana sayfa → **Hazırlık listesi** → **Havlu**'yu işaretle (5/30 → 6/30) | "Çantamı hazırlamaya başlıyorum." | `09-hazirlik` |
| 10 | Rapor | Ana sayfa → **Doktor için rapor** → Son 30 gün → **Önizle**; **Paylaş**'a basılmaz | "Doktora gösterebileceğim bir özet çıkıyor; paylaşıp paylaşmayacağıma ben karar veriyorum." | `11-rapor-secim`, `12-rapor-onizleme` |
| 11 | Tehlike işaretleri | Ana sayfa → **Ne zaman hemen yardım almalısın?**; **112'yi ara** düğmesi gösterilir, aranmaz | "Bu uygulama acil yardım sağlamaz; ne zaman 112'yi arayacağımı gösteriyor." | `10-tehlike` |
| 12 | Profil | **Profil** → rıza tarihi; **Çıkış yap** | "Rızamı istediğim zaman geri alabiliyorum." | `21-profil`, `23-cikis-onay` |

**Gösterimde söylenmeyecekler:** Değerler için "normal", "yüksek", "iyi" gibi yorum yapılmaz; uygulama da yapmaz (sağlık değerleri renklendirilmez). Tahmini doğum tarihi için "kesin" denmez. Uygulama tanı koymaz.

## 6. Demodan sonra

Yerel demoda girilen veriler (tansiyon, kan şekeri, yeni soru, işaretler) bir sonraki `supabase db reset` ile silinir ve persona yeniden bölüm 3'teki hâline döner. Bulutta girilen veriler demo hesabında kalır; tekrar demo öncesi gereksiz kayıtlar uygulamadan silinir.
