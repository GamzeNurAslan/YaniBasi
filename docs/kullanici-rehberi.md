# Yanıbaşı kullanıcı rehberi

> **Bu bir öğrenci projesidir.** Gerçek sağlık bilgilerini girme. Uygulama yalnızca uydurma (sentetik) verilerle denenir ve gerçek kullanıcıya açık değildir.

Yanıbaşı, gebelik sürecini takip etmene yardım eden bir Android uygulamasıdır: gebelik haftanı gösterir, ölçümlerini ve randevularını bir arada tutar, doktora götüreceğin soruları hazırlamanı sağlar.

> **Önemli:** Uygulamadaki bilgiler takip ve bilgilendirme amaçlıdır; doktor muayenesinin veya tıbbi önerinin yerine geçmez. Tahmini doğum tarihi bir hesaplamadır, kesin tarih değildir. Endişe verici bir durumda 112'yi ara veya bir sağlık kuruluşuna başvur.

## İçindekiler

1. [Uygulamayı kurma](#1-uygulamayı-kurma)
2. [Kayıt ve giriş](#2-kayıt-ve-giriş)
3. [Açık rıza](#3-açık-rıza)
4. [Başlangıç formu](#4-başlangıç-formu)
5. [Ana sayfa](#5-ana-sayfa)
6. [Ölçümler ve belirti günlüğü](#6-ölçümler-ve-belirti-günlüğü)
7. [Randevular ve sorular](#7-randevular-ve-sorular)
8. [Hazırlık listesi](#8-hazırlık-listesi)
9. [Doktor için rapor](#9-doktor-için-rapor)
10. [Ne zaman hemen yardım almalısın?](#10-ne-zaman-hemen-yardım-almalısın)
11. [Profil ve çıkış](#11-profil-ve-çıkış)

---

## 1. Uygulamayı kurma

Uygulama Play Store'da değildir; ekip sana bir APK dosyası (`app-release.apk`) verir.

1. APK dosyasını telefonuna aktar (kablo, e-posta veya bir bulut klasörü).
2. Dosyaya dokun. Telefon "bilinmeyen kaynaklardan yükleme" izni isterse, açılan ayarda bu uygulamaya (dosyayı açtığın uygulama) izin ver ve geri dön.
3. **Yükle**'ye dokun. İşlem bitince uygulama ana ekranında **Yanıbaşı** adıyla ve petrol zeminli, iki daireli ikonla görünür.
4. Uygulamayı aç. Giriş ekranını görmelisin.

İnternet bağlantısı gerekir; veriler ağ üzerinden kaydedilir.

![Giriş ekranı](sunum/ekranlar/01-giris.png)

## 2. Kayıt ve giriş

- Hesabın varsa e-posta ve şifrenle **Giriş yap**'a dokun.
- Yoksa **Hesabın yok mu? Kayıt ol**'a dokun; ad, e-posta ve şifre (iki kez) gir. Kayıt ekranında "Bu bir öğrenci projesidir. Gerçek sağlık bilgilerini girme." uyarısı görünür.
- Doğrulama e-postası gelirse içindeki bağlantıya dokun, sonra giriş yap.
- Şifreni unuttuysan giriş ekranında **Şifremi unuttum**'a dokun, e-postanı yaz ve **Kod gönder**'e dokun.

Demo için ekibin verdiği hazır hesabı kullanabilirsin.

![Kayıt ekranı](sunum/ekranlar/02-kayit.png)

## 3. Açık rıza

İlk girişte uygulama hangi verileri işlediğini (gebelik tarihleri, ölçümler, randevu notları) ve verilerin yalnızca sana ait olduğunu anlatır. Kutuyu işaretleyip **Onayla**'ya dokunmadan ilerleyemezsin. Rızanı istediğin zaman **Profil** ekranından geri alabilirsin. Bu ekran, gerçek bir uygulamada açık rızanın nasıl alınacağını göstermek içindir.

![Açık rıza ekranı](sunum/ekranlar/03-riza.png)

## 4. Başlangıç formu

Henüz gebelik bilgin yoksa bir form açılır.

1. Adını kontrol et.
2. Şunlardan birini seç: **Son adet tarihimi biliyorum** veya **Doktorumun verdiği tahmini doğum tarihi**.
3. Tarihi seç. Son adet tarihi gelecekte olamaz.
4. **Başla**'ya dokun.

Tarih boş veya geçersizse form hatayı gösterir ve kaydetmez.

![Başlangıç formu](sunum/ekranlar/04-baslangic.png)

## 5. Ana sayfa

Ana sayfa, uygulamanın merkezidir. Üstte gebelik haftan ve günün, hangi trimesterde olduğun, tahmini doğum tarihin ve doğuma kalan gün görünür. Altında kartlar vardır:

- **Bu haftayı oku:** bu haftanın içeriği ([haftalık içerik](sunum/ekranlar/07-hafta-detay.png)).
- **Takvim:** 1'den 40'a kadar bütün haftalar; bu haftan vurgulanır ([takvim](sunum/ekranlar/08-takvim.png)).
- **Yaklaşan randevun**, **Hazırlık listesi**, **Doktor için rapor** ve **Ne zaman hemen yardım almalısın?** kartları ve **112'yi ara** düğmesi.

Altta dört sekme vardır: **Ana sayfa**, **Takip**, **Randevular**, **Profil**.

![Ana sayfa](sunum/ekranlar/05-ana-sayfa.png)

## 6. Ölçümler ve belirti günlüğü

**Takip** sekmesi ölçümlerini bir arada gösterir: kilo, tansiyon, nabız ve kan şekeri.

- Üstteki seçeneklerle ölçüm türünü ve zaman aralığını (**Son 7 gün**, **Son 30 gün**, **Gebelik başından beri**) seçersin.
- Seçtiğin türün grafiği ve altında kayıtların listelenir.
- Bir kaydın yanındaki **⋮** menüsünden kaydı silebilirsin (onay sorulur).

**Ölçüm eklemek için** sağ alttaki **+** düğmesine dokun, ölçüm türünü seç, değeri gir, tarihi ve saati kontrol et, istersen not ekle ve **Kaydet**'e dokun.

| Ölçüm | Kabul edilen aralık |
|---|---|
| Kilo | 20–300 kg |
| Tansiyon | büyük 50–260, küçük 30–160 mmHg |
| Nabız | 30–220 atım/dk |
| Kan şekeri | 20–600 mg/dl |

Aralık dışı bir değer girersen uygulama "Bu değer geçerli bir ölçüm aralığında değil, kontrol et." der ve kaydetmez. Bu aralıklar yazım hatalarını yakalamak içindir; değerinin normal olup olmadığını söylemez. Değerlerini doktoruna danış.

**Belirti günlüğü:** Takip ekranının sağ üstünden açılır. **Belirti ekle** ile bulantı, baş ağrısı, yorgunluk gibi belirtilerden birini, şiddetini (1–5), tarihi ve saati kaydedersin. Belirti kaydı tanı amaçlı değildir.

![Takip: ölçüm listesi ve grafik](sunum/ekranlar/13-takip.png)

## 7. Randevular ve sorular

**Randevular** sekmesi yaklaşan ve geçmiş randevularını listeler.

**Randevu eklemek için** **+** düğmesine dokun. Başlık zorunludur; tarih ve saat hazır gelir, istediğin gibi değiştirirsin. Doktor adı, yer ve not isteğe bağlıdır.

**Hatırlatma:** **Yok**, **1 saat önce**, **1 gün önce** veya **2 gün önce** seçebilirsin. Hatırlatma yaklaşık zamanda gelir. Telefon bildirim izni isterse izin verirsen hatırlatma gelir; izin vermezsen randevular yine çalışır, yalnızca bildirim gelmez.

**Randevu ayrıntısında** şunları yaparsın:

- **Tamamlandı olarak işaretle** veya **İptal et** (randevu listede bu durumla kalır; iptalde hatırlatma silinir).
- **Düzenle** veya **Sil**.
- **Sorular:** doktoruna sormak istediklerini yaz, **Ekle**'ye dokun. Soruyu "Soruldu" diye işaretleyebilir, düzenleyebilir, silebilir ve sırasını değiştirebilirsin. Randevudan sonra her soruya **Cevap notu** ekleyebilirsin.

İptal edilmiş bir randevunun soruları yalnızca okunabilir.

![Randevu ayrıntısı](sunum/ekranlar/18-randevu-detay.png)

![Randevu soruları ve cevap notu](sunum/ekranlar/19-randevu-sorular.png)

## 8. Hazırlık listesi

Ana sayfadaki **Hazırlık listesi** kartından açılır. Hastane çantan için bölümlere ayrılmış bir kontrol listesidir (**Belgeler**, **Senin için**, **Bebek için**). Bir maddeyi işaretlemek veya işareti kaldırmak için kutusuna dokun. Üstte "5/30 hazır" gibi ilerleme görünür; aynı ilerleme ana sayfadaki kartta da gösterilir. İşaretlerin hesabına kaydedilir.

![Hazırlık listesi](sunum/ekranlar/09-hazirlik.png)

## 9. Doktor için rapor

Ana sayfadaki **Doktor için rapor** kartından açılır. Bu rapor, doktora göstermek için seçtiğin bilgilerin PDF özetidir.

1. **Tarih aralığı:** **Son 30 gün**, **Gebelik başından beri** veya başlangıç ve bitiş tarihini kendin seç.
2. **Ölçümler:** hangi ölçüm türlerinin rapora gireceğini seç.
3. **Randevular:** randevuları ve (ayrı bir anahtarla) sorularını ve notlarını rapora ekleyip eklemeyeceğini seç.
4. **Önizle**'ye dokun; raporun özetini görürsün.
5. **Paylaş**'a dokun ve raporu göndermek istediğin uygulamayı seç.

Rapor yalnızca bu telefonda oluşturulur; paylaşıp paylaşmamaya sen karar verirsin. Paylaşma bittiğinde geçici dosya silinir.

![Rapor seçenekleri](sunum/ekranlar/11-rapor-secim.png)

## 10. Ne zaman hemen yardım almalısın?

Ana sayfadaki bu kart, gebelikte acil başvuruyu gerektirebilecek tehlike işaretlerini kaynağıyla birlikte listeler. Üstteki **112'yi ara** düğmesi telefon uygulamasını açar; aramayı sen başlatırsın. Bu uygulama acil yardım sağlamaz. Bu işaretlerden biri varsa 112'yi ara veya en yakın sağlık kuruluşuna başvur.

![Tehlike işaretleri](sunum/ekranlar/10-tehlike.png)

## 11. Profil ve çıkış

**Profil** sekmesinde şunlar vardır:

- **Hesabın:** adın ve e-postan; kalem simgesiyle adını değiştirebilirsin.
- **Açık rıza:** rıza tarihin ve **Rızamı geri al** düğmesi.
- **Gebelik bilgilerini düzenle:** tarihi değiştir ve **Kaydet**; ya da **Gebelik takibini sonlandır** ile ("Doğum gerçekleşti" veya "Takibi sonlandır") takibi kapat. Sonlandırınca başlangıç formuna dönersin.
- **Çıkış yap:** onay istenir. Çıkışta cihazdaki randevu hatırlatmaları iptal edilir.

![Profil](sunum/ekranlar/21-profil.png)
