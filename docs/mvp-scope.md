# MVP Kapsamı

- **Durum:** Accepted (2026-10-18; ekip ilk toplantıda itiraz ederse güncellenir)
- **Tarih:** 2026-10-17
- **Kaynak belgeler:** README (özellik listesi), brif `docs/arsiv/mimari-brif.md` §8 ve §23, görev dağılımı `docs/arsiv/gorev-dagilimi.md` §5

> **Karar (2026-10-18):** Aşağıdaki sınıflandırma [karar kaydındaki](open-questions.md) Q4, Q7, Q8 ve Q9 kararlarıyla güncellendi. İlk taslakta görev dağılımıyla ayrışan noktalar (⚠️) bu kararlarla kapandı.

## 1. Değerlendirme ölçütleri

Kullanıcı değeri, ana akışa katkı, uygulama + **test + hata düzeltme** maliyeti, güvenlik/gizlilik etkisi, harici servis bağımlılığı ve diğer özelliklere bağımlılık.

**Zaman bütçesi:** Görev dağılımı 6. haftayı entegrasyon/test/hata düzeltmeye, 7. haftayı final ve APK'ya ayırıyor. Bu, brifin önerisiyle de uyumlu (**Agree**). Özellik geliştirme fiilen 5 hafta sürüyor ve her haftada RLS ile test işi paralel yürüyor. Kapsam buna göre sınırlanmalıdır.

## 2. Sınıflandırma

### MVP

| Özellik | Gerekçe | Not |
|---|---|---|
| Kayıt, giriş, çıkış, oturumun sürmesi | Bütün kişisel veri akışlarının ön koşulu | E-posta + şifre; e-posta doğrulaması kapalı (Q4) |
| Şifre sıfırlama (e-postayla gelen **kod**) | Görev dağılımı hafta 1 | `verifyOTP(type: recovery)`; derin bağlantı yok (Q4) |
| Profil (görünen ad, açık rıza kaydı) ve öğrenci projesi uyarısı | Kişiselleştirme; rıza ekranı demo amaçlı (Q5) | Minimum alan ([data-model.md §5.1](data-model.md#51-profiles)) |
| Gebelik bilgisi + hafta/gün/trimester/TDT hesabı | Uygulamanın çekirdeği; hata maliyeti yüksek | Saf fonksiyon + kapsamlı birim testi |
| Kaynaklı haftalık içerik | Kullanıcı değeri yüksek, teknik risk düşük (yerel JSON) | Önce demoda kullanılacak haftalar |
| Sağlık ölçümleri: **kilo, tansiyon, nabız, kan şekeri** (ekle/listele/düzenle/sil) | Görev dağılımı hafta 3, README | Kan şekerinde ölçüm bağlamı (açlık/tokluk/rastgele) seçilir |
| Basit kilo grafiği | Görev dağılımında var, demo değeri yüksek | Yalnızca kilo, tek zaman aralığı seçimi; `fl_chart` ([ADR-007](adr/ADR-007-external-integrations.md)) |
| Doktor randevusu (ekle/listele/düzenle/iptal/tamamlandı) | Görev dağılımı hafta 4 | |
| Randevu soruları ve randevu notu | Projeyi ayırt eden hazırlık özelliği; düşük maliyet | |
| Hastane çantası hazırlık listesi | Düşük maliyet, demo değeri | Sabit şablon + kullanıcı işaretleri |
| Randevu için **yerel** hatırlatma (tek bildirim) | Görev dağılımı hafta 4; veri cihazda kalır | İzin reddedilirse uygulama çalışmaya devam eder; kesin zamanlı alarm yok ([ADR-007](adr/ADR-007-external-integrations.md)) |
| RLS + bileşik FK + iki kullanıcılı testler | Zorunlu güvenlik gereksinimi | Her tabloyla birlikte, sonradan değil |
| Yükleniyor / boş / hata durumları | Görev dağılımı ve brif | Ortak `AsyncValueView` |
| Çekirdek akış testleri (U, W, R, E1–E8) | [testing-strategy.md](testing-strategy.md) | |
| Uygulama içi tıbbi sınır ve uyarı metinleri | [content-strategy.md §5](content-strategy.md#5-tıbbi-sınırlar) | |
| **Health Connect'ten ölçüm aktarma: kilo, tansiyon, kan şekeri, nabız** (2026-11-28, ders hocası isteği; Q17) | Hoca isteği; telefonda (tartı, tansiyon aleti, saat veya başka uygulamayla) kaydedilmiş değerleri elle yeniden girmeyi önler | Yalnızca uygulamada elle girilebilen dört tür; yalnızca okuma izinleri; yalnızca kullanıcı başlatınca ve seçtiği kayıtlar; arka plan okuması yok; elle girişteki doğrulama aralıkları aynen geçerli. Adım/uyku kapsam dışı ([ADR-007](adr/ADR-007-external-integrations.md)) |
| **"Yakınına haber ver" — nabız uyarısı, seçenek A** (2026-11-30; Q18, YT-S) | Ders hocasının akıllı saat isteği; acil durum kişisine tek dokunuşla haber | Yalnızca uygulama açıkken okuma; eşik ve süreyi kullanıcı yazar (uygulama değer önermez); önce kullanıcıya 60 sn sorulur; SMS uygulaması mesaj yazılı açılır, kendiliğinden gönderilmez; mesajda değer ve konum yok; yeni izin yok ([ADR-007](adr/ADR-007-external-integrations.md)) |

### MVP (koşullu)

| Özellik | Koşul | Karar veren |
|---|---|---|
| **PDF kişisel rapor** (paket P) | **Kapı (G5.0, hafta 5 ilk gün):** E1–E8 akışı `main` dalında çalışıyor, bütün pgTAP testleri yeşil, CI yeşil. Cihazda üretilir, kullanıcı paylaşır, sunucuya yüklenmez (Q7). | Gamze |
| **Belirti/ağrı günlüğü** (paket S) | Hafta 3 çarşamba: çekirdek ölçüm işleri (BY3.1, BT3.2, M3.1) birleşmiş. Ayrı `symptom_logs` tablosu (Q8). **2026-11-01: yapılacak** (karar: Meyrem). | Gamze |

Kapı geçilmezse ilgili maddeler planlarda `[-]` yapılır ve özellik "Sonraki sürüm"e taşınır.

### Sonraki sürüm

| Özellik | Gerekçe | Ayrışma |
|---|---|---|
| Gelişmiş grafikler (çoklu ölçüm, tarih filtresi kombinasyonları) | Test maliyeti | Görev dağılımı tarih filtresi istiyor. Öneri: tek aralık seçimi MVP'de, kombinasyonlar sonra. |
| Hesabın tamamını uygulama içinden silme | Edge Function ve secret key yönetimi gerektiriyor | Q6 kararı: sonraki sürüm; cascade zinciri pgTAP R15 ile test edilir |
| Rahatla sekmesi / nefes egzersizleri | İçerik ve ses varlığı gerekiyor | Sekme MVP'de yok (Q9 kararı) |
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
| Sağlık platformlarından adım, uyku ve diğer verileri otomatik alma | Ek izinler ve platform entegrasyonu. Yalnızca Health Connect'ten kullanıcı onaylı kilo, tansiyon, kan şekeri ve nabız okuma MVP'ye alındı (Q17) |
| Fotoğraf/anı albümü | Storage, büyük dosya ve gizlilik |
| iOS, web, masaüstü için tam test | Hedef Android; diğer platformlar yalnızca derlenir |

## 3. Haftalık demo akışıyla uyum

Haftalık demolar [ANA-PLAN §4](planlar/ANA-PLAN.md#4-hafta-kilometre-taşları-gamze-haftalık-demo-sonunda-işaretler) kilometre taşlarında tanımlıdır. Koşullu paketlerin kararı hafta 3 (S) ve hafta 5 (P) kilometre taşlarına yazılır.
