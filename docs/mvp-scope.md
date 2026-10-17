# MVP Kapsamı

- **Durum:** Proposed. Ekip onayı bekleniyor.
- **Tarih:** 2026-10-17
- **Kaynak belgeler:** README (özellik listesi), brif `docs/arsiv/mimari-brif.md` §8 ve §23, görev dağılımı `docs/arsiv/gorev-dagilimi.md` §5

> Bu belge görev dağılımını değiştirmez. Görev dağılımıyla ayrıştığı noktalar **⚠️** ile işaretlenmiştir ve [open-questions.md](open-questions.md) içinde onaya sunulmuştur.

## 1. Değerlendirme ölçütleri

Kullanıcı değeri, ana akışa katkı, uygulama + **test + hata düzeltme** maliyeti, güvenlik/gizlilik etkisi, harici servis bağımlılığı ve diğer özelliklere bağımlılık.

**Zaman bütçesi:** Görev dağılımı 6. haftayı entegrasyon/test/hata düzeltmeye, 7. haftayı final ve APK'ya ayırıyor. Bu, brifin önerisiyle de uyumlu (**Agree**). Özellik geliştirme fiilen 5 hafta sürüyor ve her haftada RLS ile test işi paralel yürüyor. Kapsam buna göre sınırlanmalıdır.

## 2. Sınıflandırma

### MVP

| Özellik | Gerekçe | Not |
|---|---|---|
| Kayıt, giriş, çıkış, oturumun sürmesi | Bütün kişisel veri akışlarının ön koşulu | E-posta + şifre |
| Profil (görünen ad, açık rıza kaydı) | Kişiselleştirme ve KVKK rıza kaydı | Minimum alan ([data-model.md §5.1](data-model.md#51-profiles)) |
| Gebelik bilgisi + hafta/gün/trimester/TDT hesabı | Uygulamanın çekirdeği; hata maliyeti yüksek | Saf fonksiyon + kapsamlı birim testi |
| Kaynaklı haftalık içerik | Kullanıcı değeri yüksek, teknik risk düşük (yerel JSON) | Önce demoda kullanılacak haftalar |
| Sağlık ölçümleri: **kilo, tansiyon, nabız** (ekle/listele/düzenle/sil) | Görev dağılımı hafta 3 | Kan şekeri şemada var, arayüzde koşullu (aşağıda) |
| Basit kilo grafiği | Görev dağılımında var, demo değeri yüksek | Yalnızca kilo, tek zaman aralığı seçimi; `fl_chart` ([ADR-007](adr/ADR-007-external-integrations.md)) |
| Doktor randevusu (ekle/listele/düzenle/iptal/tamamlandı) | Görev dağılımı hafta 4 | |
| Randevu soruları ve randevu notu | Projeyi ayırt eden hazırlık özelliği; düşük maliyet | |
| Hastane çantası hazırlık listesi | Düşük maliyet, demo değeri | Sabit şablon + kullanıcı işaretleri |
| Randevu için **yerel** hatırlatma (tek bildirim) | Görev dağılımı hafta 4; veri cihazda kalır | İzin reddedilirse uygulama çalışmaya devam eder; kesin zamanlı alarm yok ([ADR-007](adr/ADR-007-external-integrations.md)) |
| RLS + bileşik FK + iki kullanıcılı testler | Zorunlu güvenlik gereksinimi | Her tabloyla birlikte, sonradan değil |
| Yükleniyor / boş / hata durumları | Görev dağılımı ve brif | Ortak `AsyncValueView` |
| Çekirdek akış testleri (U, W, R, E1–E8) | [testing-strategy.md](testing-strategy.md) | |
| Uygulama içi tıbbi sınır ve uyarı metinleri | [content-strategy.md §5](content-strategy.md#5-tıbbi-sınırlar) | |

### MVP (koşullu): çekirdek akış kapısından sonra

**Kapı koşulu:** E1–E8 akışı ana dalda çalışıyor, R1–R15 pgTAP testleri yeşil, CI yeşil.

| Özellik | Gerekçe | Ayrışma |
|---|---|---|
| Kan şekeri formu | Şema hazır, form ek maliyeti düşük; ama ölçüm bağlamı (açlık/tokluk) ek arayüz gerektiriyor | Görev dağılımı hafta 3'te yalnızca kilo, tansiyon, nabız sayılmış; README ve brif dört ölçümü de anıyor |
| Şifre sıfırlama | Supabase varsayılan SMTP'si yalnızca ekip adreslerine saatte 2 e-posta gönderiyor ([security-and-privacy.md §6.2](security-and-privacy.md#62-e-posta-doğrulama-ve-şifre-sıfırlama-önemli-kısıt)) | ⚠️ Görev dağılımı hafta 1'de planlıyor (Q4) |
| E-posta doğrulama (yalnızca demo projesinde) | Aynı SMTP kısıtı | ⚠️ Görev dağılımı hafta 1 (Q4) |

### Sonraki sürüm

| Özellik | Gerekçe | Ayrışma |
|---|---|---|
| **PDF kişisel rapor** | Değerli ama Türkçe karakter için font gömme, kayıt seçimi, önizleme ve paylaşım akışı gerektiriyor. Dosya cihaz dışına çıktığı için ek gizlilik riski taşıyor. Hafta 5'in tamamını kaplıyor. | ⚠️ **Görev dağılımı MVP'ye ve hafta 5'e almış.** Brif §23.1 ise ertelenecekler arasında sayıyor. Öneri: kapı koşulu 4. hafta sonunda sağlanmışsa hafta 5'te yapılsın, sağlanmamışsa ertelensin (Q7). |
| Belirti/ağrı günlüğü | Hassas serbest metin; ölçümlerden ayrı tablo ve form | ⚠️ Görev dağılımı hafta 3'te "temel kayıt akışı" olarak planlıyor (Q8). Şema taslağı hazır ([data-model.md §7](data-model.md#7-mvp-dışı-tablolar-ileride-gerekirse)). |
| Gelişmiş grafikler (çoklu ölçüm, tarih filtresi kombinasyonları) | Test maliyeti | Görev dağılımı tarih filtresi istiyor. Öneri: tek aralık seçimi MVP'de, kombinasyonlar sonra. |
| Hesabın tamamını uygulama içinden silme | Edge Function ve secret key yönetimi gerektiriyor | MVP'de manuel süreç ([security-and-privacy.md §8](security-and-privacy.md#8-hesap-silme-ve-veri-saklama)) (Q6) |
| Rahatla sekmesi / nefes egzersizleri | Mevcut yer tutucu sekme; içerik ve ses varlığı gerekiyor | Sekme MVP'de gizlenebilir (Q9) |
| Su, uyku, adım takibi | README'de var; sağlık verisi değil alışkanlık takibi | Görev dağılımında "zaman kalırsa" |
| Acil durum kişileri ve telefonla arama | Üçüncü kişi verisi | Görev dağılımında "zaman kalırsa" |
| Yakındaki hastaneler (liste veya harita) | Google Maps anahtarı, maliyet, konum izni | Görev dağılımında "zaman kalırsa" |
| Bebek isimleri, doğum planı, tarifler, motivasyon sözleri | Düşük çekirdek değer | — |
| Karanlık mod, dil seçeneği | Tema altyapısı hazır; test yükü | — |
| Bebek doğduktan sonraki modül | Ayrı ürün kapsamı | Görev dağılımında "zaman kalırsa" |

### Kapsam dışı (bu proje için)

| Özellik | Gerekçe |
|---|---|
| Canlı konum paylaşımı | Hassas veri, arka plan konum izni, gerçek zamanlılık, güvenlik riski |
| Tek tuşla acil yardım / uzaktan acil bildirim | Kullanıcının hayati bir durumda uygulamaya güvenmesi riski; doğru çalışması garanti edilemez |
| Partner hesabı ve ortak veri | RLS modelinin bütünüyle yeniden yazılması gerekir |
| AI tabanlı sağlık danışmanlığı, uzman soru-cevap | Tıbbi sorumluluk ve denetim |
| Firebase Cloud Messaging (push) | Sunucudan bildirim gerektiren bir senaryo yok |
| Sağlık platformlarından otomatik veri alma | Ek izinler ve platform entegrasyonu |
| Fotoğraf/anı albümü | Storage, büyük dosya ve gizlilik |
| iOS, web, masaüstü için tam test | Hedef Android; diğer platformlar yalnızca derlenir |

## 3. Haftalık demo akışıyla uyum (bilgi amaçlı)

Görev dağılımındaki haftalık demolar korunur. Bu sınıflandırma onaylanırsa yalnızca şu demolar etkilenir:

- **Hafta 1:** e-posta doğrulama ve şifre sıfırlama SMTP kararına bağlı (Q4).
- **Hafta 3:** belirti günlüğü (Q8).
- **Hafta 5:** PDF (Q7).

Haftaların yeniden planlanması bu belgenin kapsamı dışındadır.
