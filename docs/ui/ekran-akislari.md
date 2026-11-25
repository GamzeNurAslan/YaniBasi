# Ekran Akışları

- **Görev:** GC1.0 · **Sahibi:** Büşra Yaşar · **Gözden geçiren:** Gamze
- **Durum:** Taslak (2026-10-25); ekip ilk toplantıda itiraz ederse bu belge güncellenir.
- **Amaç:** Herkes aynı ekranları, aynı metinleri ve aynı durumları hedefler. Görünümü yazan kişi (`*_view.dart`) ve ekranı bağlayan kişi (`*_screen.dart`) bu belgedeki metni **harfi harfine** kullanır; farklı bir metin gerekiyorsa önce bu belge bir PR ile güncellenir.
- **Kaynaklar:** [architecture §3](../architecture.md#3-navigasyon-akışı) (rotalar), [mvp-scope](../mvp-scope.md), [content-strategy §5–6](../content-strategy.md#5-tıbbi-sınırlar), [tasarim-kurallari](tasarim-kurallari.md), kişisel planlardaki görev adımları.

**Nasıl okunur**

- Metinler tırnak içinde, **olduğu gibi** yazılır. `{…}` ile gösterilenler çalışma anında doldurulur.
- **†** işareti: metin planlarda yoktu, bu belgede belirlendi. İşaretsiz metinler ilgili görevin planından ya da var olan koddan alındı.
- Durum sütunlarında **—** "bu durum bu ekranda yoktur" demektir; nedeni yazılıdır, dolayısıyla durum eksik sayılmaz.
- Paket **(P)** PDF rapor, paket **(S)** belirti günlüğüdür ([ANA-PLAN §6](../planlar/ANA-PLAN.md#6-koşullu-paketler)). Kapı geçilmezse ilgili ekranlar yapılmaz ve rotaları kaldırılır.
- Kimlik harfleri: G = Gamze, BT = Büşra Tıraş, BY = Büşra Yaşar, M = Meyrem. GC görevleri Gülbahar'dan devredildi; sahipleri [ANA-PLAN §2.2](../planlar/ANA-PLAN.md#22-gülbaharın-görevlerinin-dağılımı).

---

## 1. Gezinme haritası

### 1.1 Rota ağacı

```text
/acilis                          bekleme (oturum, profil, gebelik yükleniyor)
 ├─ oturum yok
 │    /giris  ⇄  /kayit
 │    /giris  →  /sifre-sifirla  →  (kod ve yeni şifre)  →  /giris
 └─ oturum var
      ├─ rıza yok            →  /riza
      ├─ aktif gebelik yok   →  /baslangic
      └─ hepsi tamam         →  alt sekmeler
           ├─ /ana-sayfa
           │    ├─ /ana-sayfa/hafta/:hafta
           │    ├─ /ana-sayfa/takvim
           │    ├─ /ana-sayfa/hazirlik
           │    ├─ /ana-sayfa/tehlike-isaretleri
           │    └─ /ana-sayfa/rapor  →  /ana-sayfa/rapor/onizleme        (P)
           ├─ /takip
           │    ├─ /takip/yeni
           │    ├─ /takip/:id
           │    └─ /takip/belirti  →  /takip/belirti/yeni                (S)
           ├─ /randevular
           │    ├─ /randevular/yeni
           │    ├─ /randevular/:id  →  /randevular/:id/duzenle
           └─ /profil
                └─ /profil/gebelik
```

Alt gezinme çubuğunda dört sekme vardır, bu sırayla: **Ana sayfa · Takip · Randevular · Profil**. "Rahatla" sekmesi MVP dışıdır ([Q9](../open-questions.md#q9-alt-sekmeler)).

### 1.2 Hangi ekrandan nereye

| Ekran | Nereye gidilir (dokunma → rota) |
|---|---|
| `/giris` | "Hesabın yok mu? Kayıt ol" → `/kayit` · "Şifremi unuttum" → `/sifre-sifirla` · başarılı giriş → yönlendirme kuralları (rıza / başlangıç / ana sayfa) |
| `/kayit` | "Hesabın var mı? Giriş yap" → `/giris` · başarılı kayıt → yönlendirme kuralları (e-posta doğrulaması kapalı, oturum hemen açılır) |
| `/sifre-sifirla` | "Giriş ekranına dön" → `/giris` · şifre güncellenince SnackBar + `/giris` |
| `/riza` | "Onayla" → `/baslangic` ya da `/ana-sayfa` (gebelik durumuna göre) · "Çıkış yap" → `/giris` |
| `/baslangic` | "Başla" → `/ana-sayfa` |
| `/ana-sayfa` | gebelik kartı → `/ana-sayfa/hafta/{hafta}` ve `/ana-sayfa/takvim` · haftalık içerik kartı → `/ana-sayfa/hafta/{hafta}` · randevu kartı → `/randevular/:id` · "Randevu ekle" → `/randevular/yeni` · hazırlık kartı → `/ana-sayfa/hazirlik` · "Ne zaman hemen yardım almalısın?" → `/ana-sayfa/tehlike-isaretleri` · rapor girişi (P) → `/ana-sayfa/rapor` |
| `/ana-sayfa/takvim` | hafta karesi → `/ana-sayfa/hafta/{hafta}` |
| `/ana-sayfa/rapor` (P) | "Önizle" → `/ana-sayfa/rapor/onizleme` |
| `/takip` | "+" → `/takip/yeni` · satıra dokun → `/takip/:id` · belirti girişi (S) → `/takip/belirti` |
| `/takip/belirti` (S) | "+" → `/takip/belirti/yeni` |
| `/randevular` | "+" → `/randevular/yeni` · satıra dokun → `/randevular/:id` |
| `/randevular/:id` | "Düzenle" → `/randevular/:id/duzenle` · kaydedince / silince `/randevular` |
| `/profil` | "Gebelik bilgilerini düzenle" → `/profil/gebelik` · "Rızamı geri al" → `/riza` · "Çıkış yap" → `/giris` |
| `/profil/gebelik` | "Kaydet" → `/profil` · takibi sonlandırınca → `/baslangic` |

Form ve detay ekranlarında geri tuşu bir önceki ekrana döner; kaydedince `context.pop()` kullanılır. Alt sekmeler arasında geçişte her sekmenin kendi geçmişi korunur.

### 1.3 Yönlendirme kuralları (özet)

[architecture §3](../architecture.md#3-navigasyon-akışı) kuralları geçerlidir; ekran açısından sonuç: oturum yokken yalnızca `/giris`, `/kayit`, `/sifre-sifirla` görünür; rıza verilmeden `/riza` dışında hiçbir ekran açılmaz; aktif gebelik yokken yalnızca `/baslangic` açılır. Bu sırada kullanıcı geri tuşuyla korumalı bir ekrana **dönemez**.

---

## 2. Ortak metin kılavuzu

### 2.1 Dil

- **"Sen" dili:** "Adını yaz.", "Doktoruna danış." Resmî "siz" ve "-nız" biçimleri kullanılmaz.
- Kısa cümleler; bir cümlede bir fikir. Ünlem işareti kullanılmaz. Suçlayıcı dil yok ("Yanlış girdin" değil, "Şifre en az 8 karakter olmalı.").
- Tıbbi sınır ([content-strategy §5](../content-strategy.md#5-tıbbi-sınırlar)): ölçüm değerleri **yorumlanmaz**. "Yüksek", "düşük", "normal", "riskli", "sağlıklı" sözcükleri ve değerin yanında renk/ikon yoktur. Uygulama yardımın ulaşacağını ima etmez.
- Emoji ve [tasarim-kurallari §4](tasarim-kurallari.md#4-yasaklar)'te yasaklanan ifadeler kullanılmaz.

### 2.2 Düğme adları

| Eylem | Metin | Not |
|---|---|---|
| Kaydetmek | "Kaydet" | Yeni kayıtta da, düzenlemede de. İlk kullanım formu istisnadır: "Başla" |
| Yeni kayıt başlatmak | "Ekle" (liste ekranlarında "+" düğmesi, `tooltip` ile "Ölçüm ekle", "Randevu ekle", "Belirti ekle") | FAB'da yalnızca "+" ikonu; `tooltip` zorunlu |
| Diyaloğu kapatmak | "Vazgeç" | Her onay diyaloğunun sol düğmesi |
| Silmek | "Sil" | Her zaman onaylı; onay diyaloğunun sağ düğmesi |
| Yeniden denemek | "Tekrar dene" | `ErrorState` ve hata SnackBar'larında |
| Düzenlemek | "Düzenle" | Kalem ikonunda `tooltip: "Düzenle"` |
| Randevuyu iptal etmek | "İptal et" | Yalnızca randevu durumu için; "Vazgeç" ile karıştırılmaz |
| Oturumu kapatmak | "Çıkış yap" | |
| Girişteki ana eylemler | "Giriş yap", "Kayıt ol", "Kod gönder", "Şifremi güncelle", "Onayla" | |

Ana eylem butonu `primary` dolgu + beyaz metin; ikincil buton kenarlıklı. Bir ekranda tek ana buton bulunur. İşlem sürerken buton devre dışıdır ve içinde gösterge döner (`AppButton.isLoading`).

### 2.3 Onay diyalogları

Biçim: **başlık** (soru), **gövde** (sonuç, tek cümle), iki düğme: "Vazgeç" · eylem adı. Gövdede geri alınamayan işlemde "Bu işlem geri alınamaz." yazılır.

| Diyalog | Başlık | Gövde | Düğmeler |
|---|---|---|---|
| Ölçüm silme | "Bu ölçümü silmek istiyor musun?" | "Bu işlem geri alınamaz." † | Vazgeç · Sil |
| Randevu silme | "Bu randevuyu silmek istiyor musun?" † | "Randevu ve soruları silinecek." | Vazgeç · Sil |
| Randevu iptali | "Bu randevuyu iptal etmek istiyor musun?" † | "Randevu listede \"İptal edildi\" olarak kalır, hatırlatma gönderilmez." † | Vazgeç · İptal et |
| Randevuyu tamamlama | "Bu randevuyu tamamlandı olarak işaretlemek istiyor musun?" † (GC6.1) | "Randevu listede \"Tamamlandı\" olarak kalır." † (GC6.1) | Vazgeç · İşaretle |
| Soru silme | "Bu soruyu silmek istiyor musun?" † | "Bu işlem geri alınamaz." † | Vazgeç · Sil |
| Belirti silme (S) | "Bu kaydı silmek istiyor musun?" † | "Bu işlem geri alınamaz." † | Vazgeç · Sil |
| Rıza geri alma | "Rızanı geri almak istiyor musun?" † | "Rızanı geri alırsan uygulamayı kullanmaya devam etmek için yeniden onay vermen gerekir." | Vazgeç · Rızamı geri al |
| Kaydedilmemiş formdan geri tuşu | "Değişiklikler kaydedilmesin mi?" (GC6.1) | "Yaptığın değişiklikler kaybolacak." † (GC6.1) | Vazgeç · Kaydetmeden çık. Yalnızca formda bir değişiklik varsa ve geri dönülecek ekran varsa sorulur (ölçüm, randevu, belirti ve gebelik formları) |
| Gebelik takibini sonlandırma | "Gebelik takibini sonlandırmak istiyor musun?" † | "İstediğin zaman yeni bir takip başlatabilirsin." † | Vazgeç · iki seçenek: "Doğum gerçekleşti" · "Takibi sonlandır" (ek açıklama istenmez, yargısız dil) |

### 2.4 Hata mesajı biçimi

- Kullanıcıya her zaman `userMessageOf(error)` gösterilir; `e.toString()`, SQL mesajı ve kayıt içeriği **asla**. Mesajlar [`app_failure.dart`](../../lib/core/errors/app_failure.dart) içindedir:

  | Tür | Metin |
  |---|---|
  | Ağ | "Bağlantı kurulamadı. İnternetini kontrol edip tekrar dene." |
  | Yetki | "Bu işlem için yetkin yok. Çıkış yapıp tekrar giriş yapmayı dene." |
  | Çakışma | "Bu kayıt zaten var." |
  | Doğrulama | "Girdiğin bilgiler geçerli değil. Kontrol edip tekrar dene." |
  | Giriş | "Giriş işlemi tamamlanamadı. Tekrar dene." |
  | Bilinmeyen | "Bir şeyler ters gitti. Tekrar dene." |

- **Nerede görünür:** form gönderme hatası formun **üstünde** (`errorMessage`, `error` renginde metin + ikon); alan hatası alanın **altında**; liste/ekran yükleme hatası ekranın ortasında `ErrorState` + "Tekrar dene"; işlem sonucu (silme, işaretleme) geçici SnackBar.
- **Tek tek kartlarda hata:** ana sayfada bir kaynak hata verirse yalnızca o kart `ErrorState` gösterir; diğer kartlar çalışmaya devam eder.
- **Alan hatası teknik dilde, tıbbi değil:** aralık dışı ölçüm için "Bu değer geçerli bir ölçüm aralığında değil, kontrol et."

### 2.5 Sağlık notları (sabit metinler)

Metinler [`Disclaimers`](../../lib/features/content/domain/disclaimers.dart) sınıfından alınır, ekranlara elle kopyalanmaz.

| Sabit | Metin | Nerede |
|---|---|---|
| `studentProject` | "Bu bir öğrenci projesidir. Gerçek sağlık bilgilerini girme." | `/kayit` (uyarı kutusu), `/riza` (vurgulu kutu) |
| `estimate` | "Tahmini hesaplamadır, doktorunun değerlendirmesinin yerine geçmez." | `/baslangic`, `/profil/gebelik`, gebelik kartı |
| `measurements` | "Bu kayıtlar kişisel takip içindir. Değerlerin hakkında doktoruna danış." | `/takip`, `/takip/yeni`, `/takip/:id` |
| `contentReview` | "Metinler kaynaklardan özetlenmiştir, bir sağlık profesyoneli tarafından incelenmemiştir." | `/ana-sayfa/hafta/:hafta` (Q14 sonrası güncellenir) |
| `general` | "Uygulamadaki bilgiler takip ve bilgilendirme amaçlıdır; doktor muayenesinin veya tıbbi önerinin yerine geçmez." | `/profil`, `/ana-sayfa/hafta/:hafta` |

### 2.6 Biçimler

| Ne | Biçim | Örnek |
|---|---|---|
| Tarih (uzun) | `d MMMM y`, `tr_TR` | "8 Ekim 2026" |
| Tarih + saat (liste) | `d MMM HH:mm`, `tr_TR` | "12 Kas 09:30" |
| Randevu zamanı (kart) | `d MMMM HH:mm` | "12 Kasım 14:00" |
| Ondalık ayırıcı | virgül | "72,5 kg" |
| Gebelik yaşı | "{hafta} hafta {gün} gün" | "24 hafta 3 gün" |
| Trimester | "{n}. trimester" | "2. trimester" |
| Birimler | kg · mmHg · atım/dk · mg/dl | "120/80 mmHg · nabız 72" |

Saatler cihazın yerel saatinde gösterilir: 14:00 seçilen randevu 14:00 görünür.

---

## 3. Ekranlar

### 3.1 Ekran envanteri

| # | Rota | Amaç | Görünüm dosyası | Görünümü yazan | Ekranı bağlayan | Paket |
|---|---|---|---|---|---|---|
| 1 | `/acilis` | Oturum, profil ve gebelik yüklenirken bekletmek | — (yalnızca gösterge) | G1.1 | G1.1 | |
| 2 | `/giris` | E-posta ve şifreyle giriş | `auth/presentation/sign_in_view.dart` | GC1.2 | BT1.4 | |
| 3 | `/kayit` | Hesap oluşturmak | `auth/presentation/sign_up_view.dart` | GC1.2 | BT1.4 | |
| 4 | `/sifre-sifirla` | E-postaya gelen kodla şifre yenilemek | `auth/presentation/reset_password_view.dart` | GC1.2 | BT1.4 | |
| 5 | `/riza` | Açık rızayı almak | `consent/presentation/consent_view.dart` | M1.3 | M1.3 | |
| 6 | `/baslangic` | Ad ve gebelik tarihini almak | `pregnancy/presentation/onboarding_view.dart` | BY1.1 | BT2.3 | |
| 7 | `/ana-sayfa` | Günün özeti: hafta, içerik, randevu, liste | `home/presentation/home_view.dart` + `pregnancy_progress_card.dart` (GC2.1) + `weekly_content_card.dart` (GC2.3) | GC1.2, GC2.1, GC2.3, G4.2 | G2.2, G4.2 | |
| 8 | `/ana-sayfa/hafta/:hafta` | Haftalık içerik ve kaynaklar | `content/presentation/week_detail_view.dart` | BY2.2 | BY2.2 | |
| 9 | `/ana-sayfa/takvim` | 40 haftalık gebelik takvimi | `pregnancy/presentation/pregnancy_calendar_view.dart` | GC2.2 | GC2.2 | |
| 10 | `/ana-sayfa/hazirlik` | Hastane çantası listesi | `checklist/presentation/checklist_view.dart` | GC4.3 | GC4.3 | |
| 11 | `/ana-sayfa/tehlike-isaretleri` | Ne zaman hemen yardım alınacağı | — (statik ekran, görünüm yok) | BY4.2 | BY4.2 | |
| 12 | `/ana-sayfa/rapor` | Rapor kapsamını seçmek | `report/presentation/report_options_view.dart` | BY5.3 | BT5.2 | P |
| 13 | `/ana-sayfa/rapor/onizleme` | Raporu önizlemek ve paylaşmak | `report/presentation/report_preview_view.dart` | GC5.1 | BT5.2, GC5.2 | P |
| 14 | `/takip` | Ölçüm listesi ve kilo grafiği | `measurements/presentation/measurement_list_view.dart` + `weight_chart.dart` | GC3.1, GC3.2 | BT3.3 | |
| 15 | `/takip/yeni`, `/takip/:id` | Ölçüm eklemek / düzenlemek | `measurements/presentation/measurement_form_view.dart` | BY3.1 | BT3.3 | |
| 16 | `/takip/belirti` | Belirti kayıtları listesi | `symptoms/presentation/symptom_list_view.dart` | BY3.2 | BT3.5 | S |
| 17 | `/takip/belirti/yeni` | Belirti eklemek | `symptoms/presentation/symptom_form_view.dart` | BY3.2 | BT3.5 | S |
| 18 | `/randevular` | Yaklaşan ve geçmiş randevular | `appointments/presentation/appointment_list_view.dart` | GC4.1 | BT4.4 | |
| 19 | `/randevular/yeni`, `/randevular/:id/duzenle` | Randevu eklemek / düzenlemek | `appointments/presentation/appointment_form_view.dart` | GC4.1 | BT4.4 | |
| 20 | `/randevular/:id` | Randevu ayrıntısı, sorular, not | `appointment_detail_view.dart` (GC4.1) + `appointment_questions_view.dart` (BY4.1, BY5.1) | GC4.1, BY4.1 | BT4.4 | |
| 21 | `/profil` | Ad, e-posta, rıza durumu, çıkış | `profile/presentation/profile_view.dart` | GC1.2 | BT1.5 | |
| 22 | `/profil/gebelik` | Gebelik tarihlerini düzenlemek / sonlandırmak | `pregnancy/presentation/onboarding_view.dart` (`showNameField: false`) | BY1.1 | BT2.3 | |

Bütün MVP rotaları (24 rota yolu) bu tabloda ve §1.1 ağacında yer alır.

### 3.2 Durum metinleri

Her ekranın dört durumu: **yükleniyor**, **boş**, **hata**, **veri**. Veri durumunda yalnızca ekranın kendine özgü metinleri verilir; kullanıcının kendi yazdığı içerik gösterilir.

#### Açılış ve hesap

| Rota | Yükleniyor | Boş | Hata | Veri |
|---|---|---|---|---|
| `/acilis` | Ortada dönen gösterge ve altında "Yanıbaşı" † | — (bekleme ekranı, içerik yok) | Oturum, profil veya gebelik yüklenemezse ya da 20 sn içinde sonuç gelmezse `ErrorState`: "Bağlantı kurulamadı. İnternetini kontrol edip tekrar dene." + "Tekrar dene" † | — (yükleme bitince yönlendirme olur, ekran kalmaz) |
| `/giris` | Gönderirken "Giriş yap" butonu devre dışı + gösterge | — (form ekranı) | Formun üstünde `errorMessage` (ör. "Giriş işlemi tamamlanamadı. Tekrar dene."); alan hataları: "E-posta adresini yaz." / "Geçerli bir e-posta adresi gir." / "Şifre en az 8 karakter olmalı." | Başlık "Hoş geldin"; alanlar "E-posta", "Şifre"; "Giriş yap"; "Şifremi unuttum"; "Hesabın yok mu? Kayıt ol" |
| `/kayit` | "Kayıt ol" butonu devre dışı + gösterge | — | Formun üstünde `errorMessage`; alan hataları: "Adını yaz.", "Ad en fazla 50 karakter olabilir.", e-posta ve şifre hataları (yukarıdaki gibi), "Şifreler aynı değil." | Başlık "Hesap oluştur"; üstte uyarı kutusu (`studentProject`); alanlar "Ad", "E-posta", "Şifre", "Şifre tekrar"; "Kayıt ol"; "Hesabın var mı? Giriş yap" |
| `/sifre-sifirla` | Gönderirken ilgili buton devre dışı + gösterge | — | Formun üstünde `errorMessage`; "6 haneli kodu yaz."; "Şifre en az 8 karakter olmalı."; "Şifreler aynı değil." | Başlık "Şifreni sıfırla". 1. adım: "E-posta" + "Kod gönder". 2. adım: bilgi mesajı "{e-posta} adresine 6 haneli bir kod gönderdik." †; "Kod", "Yeni şifre", "Yeni şifre tekrar", "Şifremi güncelle", "Kodu tekrar gönder"; her iki adımda "Giriş ekranına dön". Bitince SnackBar "Şifren güncellendi." † |
| `/riza` | "Onayla" devre dışı + gösterge | — (metin sabit) | Formun üstünde `errorMessage` | Başlık "Sağlık verilerinin işlenmesi"; kaydırılabilir rıza metni; vurgulu kutuda `studentProject`; **işaretsiz** onay kutusu; "Onayla" (kutu işaretlenene kadar devre dışı); "Çıkış yap" |
| `/baslangic` | "Başla" devre dışı + gösterge | — | Formun üstünde `errorMessage`; "Adını yaz."; "Son adet tarihi bugünden sonra olamaz."; "Bu tarih çok eski, kontrol et."; "Tahmini doğum tarihi en fazla 40 hafta sonrası olabilir."; "Son adet tarihini ya da doktorunun verdiği tahmini doğum tarihini gir."; "Tahmini doğum tarihi son adet tarihinden sonra olmalı." Uyarı kutusu (engellemez): "Bu tarih 42 haftadan eski. Lütfen kontrol et." | Başlık "Hoş geldin, birlikte başlayalım" †; "Adın"; seçenekler "Son adet tarihimi biliyorum" / "Doktorumun verdiği tahmini doğum tarihi"; seçilen tarih "17 Mayıs 2026"; `estimate`; "Başla" |

#### Ana sayfa ve içerik

| Rota | Yükleniyor | Boş | Hata | Veri |
|---|---|---|---|---|
| `/ana-sayfa` | Her kart kendi yüklenme göstergesini gösterir; sayfa iskeleti ("Merhaba…") hemen görünür † | Gebelik kartı hiçbir zaman boş değildir (gebelik yoksa `/baslangic`'a gidilir). Randevu yoksa kartta "Yaklaşan randevun yok" + "Randevu ekle". Haftalık içerik yoksa "{hafta}. hafta için içerik hazırlanıyor." | Hata yalnızca o kartta: "Bir şeyler ters gitti. Tekrar dene." + "Tekrar dene"; diğer kartlar görünür kalır | "Merhaba, {ad}" (ad yoksa "Merhaba"); gebelik kartı; haftalık içerik kartı; randevu kartı ("{başlık}" + "12 Kasım 14:00"); hazırlık kartı ("Hastane çantası: 12/30"); en altta "Ne zaman hemen yardım almalısın?" kartı. **Sabit ad, hafta veya sahte veri yok** |
| Gebelik kartı | Gösterge | — | Kartta hata (yukarıdaki gibi) | "24 hafta 3 gün" · "2. trimester" · "Tahmini doğuma 110 gün" · "Tahmini doğum tarihi: 8 Ekim 2026" + kaynak ("doktorunun verdiği tarih" / "son adet tarihine göre") · ilerleme çubuğu · `estimate`. TDT günü: "Tahmini doğum tarihi bugün". TDT geçmişse: "Tahmini tarih {n} gün önceydi." 42 hafta sonrası: bilgi kutusu "Tahmini doğum tarihi geçti. Bilgilerini güncelle ya da gebelik takibini sonlandır." Negatif sayaç gösterilmez |
| `/ana-sayfa/hafta/:hafta` | Gösterge | İçerik yok, taslak ya da geçersiz hafta: "Bu hafta için içerik hazırlanıyor." | "İçerik yüklenemedi. Tekrar dene." † + "Tekrar dene" | Hafta başlığı; bölümler "Bebeğin", "Sen", "Öneriler"; kaynak listesi (dokununca tarayıcıda açılır; açılamazsa SnackBar "Bağlantı açılamadı."); "Son gözden geçirme: 5 Kasım 2026"; `contentReview` ve `general` |
| `/ana-sayfa/takvim` | Gösterge | — (her zaman 40 hafta gösterilir) | `ErrorState` + "Tekrar dene" (gebelik özeti yüklenemezse) | 1–40. haftalar, 5 sütunlu ızgara, trimester başlıkları ("1. trimester", "2. trimester", "3. trimester"); geçmiş haftalar soluk; bu hafta vurgulu (renk + kalın yazı + erişilebilirlik etiketi "Bu hafta") |
| `/ana-sayfa/hazirlik` | Gösterge | — (şablon her zaman dolu; liste boş olamaz) | `ErrorState` + "Tekrar dene". İşaretleme kaydedilemezse işaret geri alınır, SnackBar "Kaydedilemedi, tekrar dene." | Üstte "12/30 hazır" + ilerleme çubuğu; grup başlıkları "Senin için", "Bebek için", "Belgeler"; onay kutulu maddeler |
| `/ana-sayfa/tehlike-isaretleri` | — (statik, veri yüklenmez) | — (statik) | — (statik; kaynak bağlantısı açılamazsa SnackBar "Bağlantı açılamadı.") | Başlık "Ne zaman hemen yardım almalısın?"; kaynaklı belirti listesi; "Bu belirtilerden biri varsa 112'yi ara veya en yakın sağlık kuruluşuna başvur. Bu uygulama acil yardım sağlamaz."; kaynak bağlantısı |
| `/ana-sayfa/rapor` (P) | Gösterge | — (seçim formu) | Formun üstünde `errorMessage` | Başlık "Rapor oluştur" †; tarih aralığı + ön ayarlar "Son 30 gün", "Gebelik başından beri"; ölçüm türü onay kutuları; anahtarlar "Randevuları ekle", "Soruları ve notları ekle"; "Önizle" |
| `/ana-sayfa/rapor/onizleme` (P) | "Rapor hazırlanıyor." † (gösterge) | "Bu aralıkta kayıt yok." ve "Paylaş" devre dışı | `ErrorState` + "Tekrar dene" | Başlık "Yanıbaşı kişisel kayıt özeti"; oluşturma tarihi; ad (varsa); hafta ve TDT; seçilen aralık; ölçüm tablosu; randevular ve notlar; alt bilgi "Bu rapor kişisel kayıtlardan oluşturulmuştur, tıbbi değerlendirme içermez."; "Paylaş". **E-posta ve kullanıcı kimliği görünmez**; üretim sürerken "Paylaş" devre dışı + gösterge |

#### Takip

| Rota | Yükleniyor | Boş | Hata | Veri |
|---|---|---|---|---|
| `/takip` | Gösterge (çipler ve başlık görünür kalır) | "Henüz ölçüm eklemedin. İlk ölçümünü eklemek için + düğmesine dokun." + "Ölçüm ekle". Seçili tür/aralıkta kayıt yoksa: "Bu aralıkta ölçüm yok." † | `ErrorState` + "Tekrar dene" | Tür çipleri "Tümü", "Kilo", "Tansiyon", "Nabız", "Kan şekeri"; aralık çipleri; kilo grafiği; satırlar "72,5 kg", "120/80 mmHg · nabız 72", "72 atım/dk", "95 mg/dl · açlık" + "12 Kas 09:30" (+ varsa not özeti). Değerler **yorumsuz ve renksiz**; altta `measurements`. Silme: onay diyaloğu (§2.3) |
| Kilo grafiği | Gösterge | Kilo ölçümü yok: "Grafik için kilo ölçümü ekle." Tek ölçüm: nokta + "Grafik için en az iki ölçüm gerekli." | Liste ile aynı `ErrorState` | Tarih (gün/ay, Türkçe) ve kg ekseni (virgüllü); dokununca değer + tarih. Liste ve grafik **aynı** filtrelenmiş listeden beslenir |
| `/takip/yeni`, `/takip/:id` | Düzenlemede kayıt yüklenirken gösterge | — (form ekranı) | Formun üstünde `errorMessage`; alan hataları: "Bu alanı doldur.", "Geçerli bir sayı gir.", "Bu değer geçerli bir ölçüm aralığında değil, kontrol et.", "Büyük tansiyon küçük tansiyondan büyük olmalı.", "Not en fazla 500 karakter olabilir." Kayıt bulunamazsa: "Bu ölçüm bulunamadı." † | Tür seçimi (düzenlemede kilitli); türe göre alanlar ve birim; kan şekerinde "Açlık", "Tokluk", "Rastgele"; tarih ve saat (varsayılan şimdi, gelecek seçilemez); "Not"; `measurements`; "Kaydet" |
| `/takip/belirti` (S) | Gösterge | "Henüz belirti kaydı eklemedin. Eklemek için + düğmesine dokun." † | `ErrorState` + "Tekrar dene" | Belirti, şiddet, tarih satırları; silme onaylı. Şiddet etiketi yorum değildir, kullanıcının verdiği derecedir |
| `/takip/belirti/yeni` (S) | "Kaydet" devre dışı + gösterge | — | Formun üstünde `errorMessage` | Üstte uyarı kutusu: "Belirti kaydı tanı amaçlı değildir. Şiddetli ya da endişe verici bir belirtin varsa 112'yi ara veya bir sağlık kuruluşuna başvur." (BY3.2 planı; `Disclaimers.symptoms`); belirti çipleri; şiddet 1–5 ("Çok hafif" … "Çok şiddetli"); tarih-saat; not (en fazla 500); "Kaydet" |

#### Randevular

| Rota | Yükleniyor | Boş | Hata | Veri |
|---|---|---|---|---|
| `/randevular` | Gösterge | "Henüz randevu eklemedin. İlk randevunu eklemek için + düğmesine dokun." † + "Randevu ekle". Yalnızca bir bölüm boşsa o bölümde: "Yaklaşan randevun yok." / "Geçmiş randevun yok." † | `ErrorState` + "Tekrar dene" | Bölümler "Yaklaşan", "Geçmiş"; satır: başlık + "12 Kasım 14:00" + durum rozeti "Planlandı" / "Tamamlandı" / "İptal edildi" (renk + metin birlikte) |
| `/randevular/yeni`, `/randevular/:id/duzenle` | Düzenlemede gösterge | — (form ekranı) | Formun üstünde `errorMessage`; alan hataları (başlık 1–120, doktor ≤ 120, yer ≤ 200, not ≤ 2000); geçmiş tarihte uyarı (engellemez): "Bu tarih geçmişte. Geçmiş bir randevuyu kaydediyorsan sorun yok." Bildirim izni kapalıysa bilgi kutusu: "Bildirim izni kapalı; hatırlatma gönderilemez. Ayarlardan açabilirsin." | "Başlık", "Tarih", "Saat", "Doktor adı", "Yer", "Notlar", "Hatırlatma"; altında "Hatırlatma yaklaşık zamanda gelir."; "Kaydet" |
| `/randevular/:id` | Gösterge | Soru yoksa soru bölümünde: "Doktoruna sormak istediklerini buraya not al." Not yoksa boş alan ve "Randevu notu ekle" † | `ErrorState` + "Tekrar dene"; randevu bulunamazsa "Bu randevu bulunamadı." † | Bilgi kartı (başlık, "12 Kasım 14:00", doktor, yer, notlar); "Tamamlandı olarak işaretle", "İptal et", "Düzenle", "Sil"; sorular (onay kutusu "Soruldu", düzenle, sil, sürükle); her soruda "Doktorun cevabı / notun"; iptal edilmiş randevuda sorular salt okunur |

#### Profil

| Rota | Yükleniyor | Boş | Hata | Veri |
|---|---|---|---|---|
| `/profil` | Gösterge | Ad yoksa "Adını ekle" bağlantısı; rıza yoksa "Açık rıza henüz verilmedi." | `ErrorState` + "Tekrar dene". Ad kaydedilemezse alanın altında `userMessageOf` metni | Ad ("Adı düzenle": kalem → alan → "Kaydet"), e-posta (salt okunur), "Açık rıza: 20 Ekim 2026'da verildi", "Gebelik bilgilerini düzenle", "Rızamı geri al", `general`, "Çıkış yap" |
| `/profil/gebelik` | Gösterge (mevcut tarihler yüklenirken) | — (aktif gebelik yoksa zaten `/baslangic`'a yönlenir) | Formun üstünde `errorMessage` (ör. "Bu kayıt zaten var.") | `/baslangic` formu, ad alanı olmadan; mevcut tarihler dolu; "Kaydet"; altında "Gebelik takibini sonlandır" (diyalog §2.3); `estimate` |

### 3.3 Renkler

Renkler yalnızca [`AppColors` / `colorScheme`](tasarim-kurallari.md#1-palet) adlarıyla verilir. Aksi belirtilmedikçe: sayfa zemini `white`, metin ve ikon `ink`, kart yüzeyi `paper` + `stone` kenarlık, ana buton `primary` + beyaz metin, alanlar `mist`, hata `error`, alt gezinme `paper` + `seafoam` gösterge + `primary` ikon.

| Ekran | Zemin | Vurgu ve özel yüzeyler |
|---|---|---|
| `/acilis` | `white` | Gösterge `primary` |
| `/giris`, `/sifre-sifirla` | `white` | Alan dolgusu `mist`, odakta `primary` kenar; hata `error`; bilgi mesajı `aqua` zemin |
| `/kayit` | `white` | Öğrenci projesi uyarısı `peach` zemin; diğerleri giriş ekranı gibi |
| `/riza` | `white` | `studentProject` kutusu `peach`; onay kutusu `primary` |
| `/baslangic`, `/profil/gebelik` | `white` | Tarih uyarısı `peach`; seçili segment `seafoam`; `estimate` küçük `ink` metin |
| `/ana-sayfa` | `white` | Gebelik kartı `peach`, hafta rozeti `rose`, ilerleme `primary` üstünde `stone` iz; diğer kartlar `paper` + `stone`; yardım kartı `aqua` |
| `/ana-sayfa/hafta/:hafta` | `white` | Bölüm başlıkları `ink` (en çok `w600`); kaynak bağlantıları `primary` (yalnızca ≥ 14 sp kalın) |
| `/ana-sayfa/takvim` | `white` | Bu hafta `aqua` zemin + kalın yazı; geçmiş haftalar `paper` + `ink` soluk (metin `pebble` olmaz); trimester başlıkları `rose` |
| `/ana-sayfa/hazirlik` | `white` | Onay kutusu ve ilerleme `primary`; grup başlıkları `ink` |
| `/ana-sayfa/tehlike-isaretleri` | `white` | Liste `paper` kartta; 112 metni `peach` kutuda (kırmızı yok) |
| `/ana-sayfa/rapor`, `/ana-sayfa/rapor/onizleme` | `white` | Önizleme "kâğıdı" `paper`; tablo ayırıcıları `stone`; renkli değer yok |
| `/takip` | `white` | Seçili çip `seafoam`; grafik çizgisi `primary`, ızgara `stone`; **değerler renklendirilmez** |
| `/takip/yeni`, `/takip/:id` | `white` | Seçili tür `seafoam`; alanlar `mist` |
| `/takip/belirti`, `/takip/belirti/yeni` (S) | `white` | Uyarı kutusu `peach`; seçili çip `seafoam` |
| `/randevular` | `white` | Rozetler: Planlandı `aqua`, Tamamlandı `seafoam`, İptal edildi `stone`; hepsinde `ink` metin |
| `/randevular/yeni`, `/randevular/:id/duzenle` | `white` | Bildirim izni bilgi kutusu `peach` |
| `/randevular/:id` | `white` | Bilgi kartı `paper`; sorular `paper`; "Soruldu" kutusu `primary` |
| `/profil` | `white` | Kartlar `paper`; "Çıkış yap" ikincil (kenarlıklı) |

---

## 4. Tel çerçeveler

Ölçüler yaklaşıktır; boşluk 8'in katlarıdır, kenar boşluğu 20. `[ ]` düğmeyi, `(  )` çipi gösterir.

### 4.1 Ana sayfa

```text
┌──────────────────────────────────┐   white
│ Merhaba, Ayşe                    │   ink, 24 sp
│                                  │
│ ┌──────────────────────────────┐ │   peach kart
│ │ (24. hafta)         rose rozet│ │
│ │ 24 hafta 3 gün               │ │
│ │ 2. trimester                 │ │
│ │ ██████████░░░░░░░░░░░░░░     │ │   primary / stone
│ │ Tahmini doğuma 110 gün       │ │
│ │ Tahmini doğum: 8 Ekim 2026   │ │
│ │ Tahmini hesaplamadır, …      │ │   küçük ink metin
│ └──────────────────────────────┘ │
│ ┌──────────────────────────────┐ │   paper kart
│ │ 24. hafta: Bebeğin …         │ │
│ │ Devamını oku                 │ │
│ └──────────────────────────────┘ │
│ ┌──────────────────────────────┐ │
│ │ Yaklaşan randevun            │ │
│ │ Kontrol · 12 Kasım 14:00     │ │
│ └──────────────────────────────┘ │
│ ┌──────────────────────────────┐ │
│ │ Hastane çantası: 12/30       │ │
│ └──────────────────────────────┘ │
│ ┌──────────────────────────────┐ │   aqua kart
│ │ Ne zaman hemen yardım        │ │
│ │ almalısın?                  >│ │
│ └──────────────────────────────┘ │
├──────────────────────────────────┤   paper
│ Ana sayfa  Takip  Randevular  Profil │
└──────────────────────────────────┘
```

Her kart, kendi verisi gelmediyse §3.2'deki durumu gösterir; sıra sabittir ve `null` bölüm hiç çizilmez.

### 4.2 Ölçüm listesi

```text
┌──────────────────────────────────┐
│ Takip                            │
│ (Tümü)(Kilo)(Tansiyon)(Nabız)(Kan şekeri) │   seçili: seafoam
│ (Son 30 gün)(Gebelik başından beri)       │
│ ┌──────────────────────────────┐ │
│ │   kilo grafiği (primary çizgi)│ │
│ └──────────────────────────────┘ │
│ ▢ 72,5 kg                        │
│   12 Kas 09:30                   │
│ ▢ 120/80 mmHg · nabız 72         │
│   10 Kas 08:15                   │
│ ▢ 95 mg/dl · açlık               │
│   9 Kas 07:50                    │
│                                  │
│ Bu kayıtlar kişisel takip için…  │
│                             [ + ]│   FAB, tooltip "Ölçüm ekle"
├──────────────────────────────────┤
│ Ana sayfa  Takip  Randevular  Profil │
└──────────────────────────────────┘
```

Boş durum: liste ve grafik yerine ortada ikon, "Henüz ölçüm eklemedin. İlk ölçümünü eklemek için + düğmesine dokun." ve [ Ölçüm ekle ].

### 4.3 Randevu ayrıntısı

```text
┌──────────────────────────────────┐
│ <  Randevu                 [düzenle] [sil] │   (outlined ikonlar; tooltip "Düzenle", "Sil")
│ ┌──────────────────────────────┐ │   paper kart
│ │ Kontrol                      │ │
│ │ 12 Kasım 14:00   (Planlandı) │ │   aqua rozet
│ │ Dr. {ad} · {yer}             │ │
│ │ {notlar}                     │ │
│ └──────────────────────────────┘ │
│ [ Tamamlandı olarak işaretle ]   │   ana buton
│ [ İptal et ]                     │   ikincil
│                                  │
│ Sorular                          │
│ [ ] Şeker testi ne zaman?          │
│     Doktorun cevabı / notun: …   │
│ [x] Vitamin kullanmalı mıyım?      │
│ [ Yeni soru …              Ekle ]│
└──────────────────────────────────┘
```

Boş soru alanı: "Doktoruna sormak istediklerini buraya not al."

---

## 5. Açık noktalar

Bunlar belge ile mevcut kod ya da planlar arasındaki küçük ayrışmalardır; ilgili kişi görevini yaparken uyumlu hâle getirir:

1. **"Rızamı geri al":** Çözüldü (GC1.K). `profile_view.dart` içindeki "Rızamı geri çek" metni belgeye ve M1.3 planına uygun "Rızamı geri al" yapıldı.
2. **Profilde rıza satırı:** Kodda "Açık rıza verildi", plan "Açık rıza: 20 Ekim 2026'da verildi" diyor. Tarih biliniyorsa tarihli biçim, bilinmiyorsa "Açık rıza verildi" gösterilir.
3. **Yer tutucu ekranlar:** `PlaceholderScreen` ("Yakında") yalnızca ilgili ekran yazılana kadar kalır; hiçbir ekran sahte veriyle doldurulmaz.
4. **İçerik incelemesi:** `contentReview` metni, Q14 gereği Gamze incelemeyi tamamlayınca BY6.2'de güncellenir.
5. **Tehlike işaretleri listesi:** Metin BY4.2'de kaynağıyla birlikte yazılır; bu belge yalnızca başlığı ve 112 cümlesini sabitler.

---

## 6. GC6.1 kontrolü (2026-11-18)

Her ekran bu belgeyle karşılaştırıldı (Büşra Tıraş, GC6.1). Otomatik tarama: her rota 360×800 dp ve yazı ölçeği 1,3'te açıldı. Taramada taşma, 48 dp dokunma alanı (`androidTapTargetGuideline`), etiketli dokunma alanı (`labeledTapTargetGuideline`) ve ikon düğmelerinde `tooltip` denetlendi; tarama dosyası commit'lenmedi. Metinler §2–§3.2 ile karşılaştırıldı.

| # | Rota | Sonuç | Düzeltme |
|---|---|---|---|
| 1 | `/acilis` | ✓ | — |
| 2 | `/giris` | ✓ | — |
| 3 | `/kayit` | ✓ | — |
| 4 | `/sifre-sifirla` | ✓ | — |
| 5 | `/riza` | ✓ | — |
| 6 | `/baslangic` | ✓ | Geri dönülecek ekran olmadığı için kaydedilmemiş değişiklik sorusu çıkmaz |
| 7 | `/ana-sayfa` | ✓ | — |
| 8 | `/ana-sayfa/hafta/:hafta` | ✓ | Yükleme hatasında "İçerik yüklenemedi. Tekrar dene." |
| 9 | `/ana-sayfa/takvim` | ✓ | — |
| 10 | `/ana-sayfa/hazirlik` | ✓ | — |
| 11 | `/ana-sayfa/tehlike-isaretleri` | ✓ | — |
| 12 | `/ana-sayfa/rapor` (P) | ✓ (BT5.2) | Başlık "Rapor seçimi" → "Rapor oluştur" |
| 13 | `/ana-sayfa/rapor/onizleme` (P) | ✓ (BT5.2) | Yükleniyor "Rapor hazırlanıyor."; "Paylaş" GC5.2 bağlanana kadar devre dışı |
| 14 | `/takip` | ✓ | 1,3 yazı ölçeğinde 123 px taşma giderildi (çipler ve grafik listeyle birlikte kayar); ilk kullanım boş metni tam hâliyle; filtre seçiliyken "Bu aralıkta ölçüm yok."; silme diyaloğu §2.3 |
| 15 | `/takip/yeni`, `/takip/:id` | ✓ | Kaydedilmemiş değişiklik sorusu; "Bu ölçüm bulunamadı." |
| 16 | `/takip/belirti` (S) | ✓ | Boş metin ve silme diyaloğu §2.3 |
| 17 | `/takip/belirti/yeni` (S) | ✓ | Kaydedilmemiş değişiklik sorusu; uyarı metni belgeye işlendi |
| 18 | `/randevular` | ✓ | Boş metin tam hâliyle; "Geçmiş randevun yok." |
| 19 | `/randevular/yeni`, `/randevular/:id/duzenle` | ✓ | Kaydedilmemiş değişiklik sorusu; "Bu randevu bulunamadı." |
| 20 | `/randevular/:id` | ✓ | İptal, tamamlama, silme ve soru silme diyalogları §2.3; not yoksa "Randevu notu ekle"; "Bu randevu bulunamadı." |
| 21 | `/profil` | ✓ | — |
| 22 | `/profil/gebelik` | ✓ | Kaydedilmemiş değişiklik sorusu; ilk yükleme hatasında sonsuz gösterge yerine `ErrorState` + "Tekrar dene" (BT6.1 B2) |

Bilinçli olarak bırakılan farklar:

- **Kayıttan sonra yönlendirme:** §1.2 `context.pop()` diyor. Ekranlar router callback'leriyle `context.go(...)` kullanıyor; sonuç aynı (liste ya da detay açılır). Kaydedilmemiş değişiklik sorusu `go` ile tetiklenmez.
- **Kilo grafiği boş durumları:** GC3.2 görünümünde; bu kontrolde değişmedi.
