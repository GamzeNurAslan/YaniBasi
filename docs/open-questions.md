# Açık Sorular, Riskler ve Onay Bekleyen Kararlar

- **Tarih:** 2026-10-17
- **Öncelik:** **P0** kodlamaya başlamadan önce · **P1** ilgili özellik başlamadan önce · **P2** final öncesi
- 🔒 = sonradan değiştirmesi pahalı karar (veri sahipliği, ilişkiler, RLS, tarih hesabı, içerik saklama)

## 1. Sorular

### Q1 🔒 P0: Mevcut Supabase şeması nedir?
- **Neden önemli:** Bütün veri modeli ve RLS önerileri mevcut tablolarla karşılaştırılmadan uygulanamaz. RLS kapalı bir tablo varsa publishable key'e sahip herkes o tabloya erişebilir.
- **Mevcut bilgi:** Brif tabloların oluşturulduğunu ve sorumlunun Gamze olduğunu söylüyor. README "temel profil altyapısı hazırlanmıştır" diyor. Repoda şema dosyası yok.
- **Eksik bilgi:** Tablolar, kolonlar, FK'ler, RLS, politikalar, GRANT'lar, trigger'lar, migration geçmişi, tablolarda gerçek veri olup olmadığı.
- **Risk:** Mevcut şemayla çelişen kod; veri kaybı; güvenlik açığı.
- **Gereken işlem:** [data-model.md §2](data-model.md#2-erişim-sağlandığında-yapılacak-inceleme) içindeki salt okunur dump ve sorgular; sonuçların PR olarak eklenmesi; §2.4 fark tablosunun doldurulması.

### Q2 P0: Projede publishable key mi, legacy `anon` key mi kullanılıyor? Proje bölgesi nedir?
- **Neden önemli:** Legacy anahtarlar 2026 sonunda kaldırılıyor. Bölge, KVKK md. 9 değerlendirmesi için gerekli.
- **Mevcut bilgi:** Kod `publishableKey` parametresini kullanıyor, ama parametreye verilen değerin türü bilinmiyor.
- **Gereken işlem:** Dashboard → API Keys ve Project Settings → Region bilgisi `docs/` altına not edilir.

### Q3 P0: Ekip hangi Flutter sürümünü kullanacak?
- **Neden önemli:** `sdk: ^3.13.5` kısıtı Flutter 3.47.x gerektiriyor. Bu makinede 3.44.7 kurulu ve bağımlılıklar çözülemedi.
- **Seçenekler:** (a) Herkes Flutter **3.47.x**'e geçer (öneri; mevcut lock dosyasıyla uyumlu). (b) SDK kısıtı `^3.12.0`'a düşürülür (`go_router` 18 ve `riverpod` 3.4 Dart ≥3.12 istiyor).
- **Risk:** "Bende çalışıyor" sorunları, lock dosyası çakışmaları. Kasım 2026'da çıkacak Flutter 3.50'ye proje ortasında geçilmemeli.
- **Gereken işlem:** Gamze `flutter --version` çıktısını paylaşır; ekip aynı yama sürümünü kurar; sürüm README'ye yazılır.

### Q4 P0: E-posta doğrulama ve şifre sıfırlama nasıl yapılacak?
- **Neden önemli:** Görev dağılımı hafta 1'de planlıyor. Supabase'in varsayılan SMTP'si yalnızca ekip üyelerinin adreslerine ve saatte en fazla 2 e-posta gönderiyor.
- **Seçenekler:** [security-and-privacy.md §6.2](security-and-privacy.md#62-e-posta-doğrulama-ve-şifre-sıfırlama-önemli-kısıt) (A: özel SMTP + yerelde kapalı; B: tamamen kapalı; C: yerel e-posta yakalayıcı).
- **Eksik bilgi:** Ekip özel bir SMTP hesabı açmak istiyor mu? Ders demosunda e-posta doğrulaması bekleniyor mu?
- **Risk:** Hafta 1 demosunun takılması; kullanıcı hesaplarının oluşturulamaması.

### Q5 P1: Uygulama gerçek kullanıcılara açılacak mı? Veri sorumlusu kim?
- **Neden önemli:** Sağlık verisi özel nitelikli veridir. Açık rıza, aydınlatma, yurt dışına aktarım ve VERBİS konuları hukuki değerlendirme gerektirir.
- **Mevcut bilgi:** Görev dağılımı demoda gerçek kişisel sağlık verisi kullanılmamasını öngörüyor (Meyrem, hafta 7).
- **Risk:** Gerçek veriyle KVKK'ya aykırı işleme.
- **Gereken işlem:** Ders yürütücüsüne sorulmalı. Cevap "hayır" ise uygulamaya "öğrenci projesi, gerçek veri girmeyin" uyarısı eklenir ve rıza ekranı demo amaçlı kalır. Cevap "evet" ise ⚖️ hukuk değerlendirmesi yapılır.

### Q6 P1: Hesap silme uygulama içinden olacak mı?
- **Mevcut öneri:** MVP'de manuel silme süreci, Edge Function sonraki sürümde.
- **Risk:** Play'de yayınlanırsa zorunlu bir gereksinim; KVKK md. 11 kapsamında silme talebi.
- **Gereken işlem:** Q5 cevabına bağlı.

### Q7 P0: PDF rapor MVP'de mi?
- **Çelişki:** Görev dağılımı (§5) PDF raporu MVP'ye ve hafta 5'e almış. Brif (§23.1) ertelenecekler arasında sayıyor.
- **Öneri:** Kapı koşullu ([mvp-scope.md](mvp-scope.md)): 4. hafta sonunda E1–E8 ve RLS testleri yeşilse hafta 5'te yapılır.
- **Risk:** Hafta 5 PDF'e harcanırken çekirdek akışın kırık kalması. Ters yönde, ekibin "projeyi ayırt eden özellik" olarak gördüğü işin kaybedilmesi.
- **Gereken işlem:** Ekip toplantısında karar verilir; görev dağılımını değiştirmek ekibin işidir.

### Q8 P1: Belirti/ağrı günlüğü MVP'de mi?
- **Çelişki:** Görev dağılımı hafta 3'te "temel kayıt akışı" diyor. Brif (§16.7) otomatik olarak MVP'ye alınmamasını istiyor.
- **Öneri:** Sonraki sürüm. Alınırsa [data-model.md §7](data-model.md#7-mvp-dışı-tablolar-ileride-gerekirse) içindeki ayrı tablo taslağı kullanılmalı; `health_measurements` tablosuna eklenmemeli.

### Q9 P1: Alt sekmeler ne olacak?
- **Mevcut durum:** Ana sayfa, Rahatla, Takip, Profil.
- **Öneri:** Ana sayfa, Takip (ölçümler), Randevular, Profil. Rahatla sekmesi sonraki sürümde. Hazırlık listesine ana sayfadan erişilir.
- **Risk:** UI sorumlusunun (Gülbahar) ekran akışlarını tasarlarken belirsizlik yaşaması.

### Q10 🔒 P0: Tek aktif gebelik ve gebelik geçmişi kuralı onaylanıyor mu?
- **Öneri:** Model geçmişi destekler; kısmi unique indeks ile en fazla bir aktif kayıt; arayüz yalnızca aktif kaydı gösterir; gebelik silme arayüzde yok.
- **Neden pahalı:** Bu kural sonradan değişirse bütün alt tabloların FK'leri ve sorguları etkilenir.

### Q11 🔒 P0: Ölçümler tek tabloda mı tutulacak?
- **Öneri:** Türe özgü kolonlar ve şekil `CHECK`'i olan tek `health_measurements` tablosu ([ADR-003](adr/ADR-003-data-access-and-data-models.md)).
- **Neden pahalı:** Grafik, liste ve PDF sorgularının hepsi buna bağlı.
- **Eksik bilgi:** Mevcut şemada ölçüm tablosu varsa yapısı (Q1).

### Q12 P0: Ortak dosyaların ve migration'ların sahibi kim?
- **Neden önemli:** `supabase/migrations/`, `app/router.dart`, `core/` gibi dosyalarda eşzamanlı değişiklik çakışma üretir.
- **Görev dağılımındaki ilgili sorumluluklar:** Gamze (ortak veri sözleşmeleri, mimari koordinasyon), Büşra Tıraş (veritabanı işlemleri; hafta 6'da migration ve ilişki kontrolü), Meyrem (sürümlenmiş RLS politikaları).
- **Belirsizlik:** Tablo migration'ı ile o tablonun RLS migration'ını kimin yazacağı. Aynı dosya mı, ayrı dosyalar mı?
- **Öneri (atama değil):** Her tablo için **tek** migration dosyası (tablo + GRANT + RLS birlikte; Supabase de bunu öneriyor), iki kişinin onayıyla birleştirilir. Kararı ekip verir.

### Q13 P1: Riverpod'u ekipte bilen var mı?
- **Neden önemli:** Öğrenme maliyeti [ADR-002](adr/ADR-002-state-management-and-routing.md) içindeki seçimin ana riski.
- **Gereken işlem:** Ekip deneyimi sorulur. Kimse bilmiyorsa hafta 1'de, bir özellik üzerinde örnek kalıp (repository provider + AsyncNotifier + override'lı test) yazılır ve diğer özellikler bu kalıbı kopyalar.

### Q14 P1: Sağlık içeriklerini kim gözden geçirecek?
- **Mevcut bilgi:** İçerik sorumlusu Büşra Yaşar.
- **Eksik bilgi:** Ekipte veya danışmanlar arasında hekim, ebe ya da hemşire var mı?
- **Gereken işlem:** Yoksa uygulama içi not buna göre yazılır ([content-strategy.md §4](content-strategy.md#4-gözden-geçirme-süreci)).

### Q15 🔒 P1: Tarih ve ölçüm doğrulama eşikleri
- **Konu:** Trimester sınırları, SAT/TDT makullük aralıkları, ölçüm giriş aralıkları ([data-model.md §4.4, §5.3](data-model.md#44-girdi-doğrulama-uygulama-tarafı)).
- **Gereken işlem:** İçerik sorumlusu bir kaynakla teyit eder, Gamze hesaplama testlerine işler. DB `CHECK` aralıkları migration'dan önce kesinleşir.

### Q16 P2: `applicationId` ve uygulama adı
- **Mevcut:** `com.example.yanibasi_app`, etiket `yanibasi_app`.
- **Neden önemli:** Derin bağlantı şeması seçilirse ve Play'de yayın olursa değiştirilemez.
- **Gereken işlem:** Ekip bir kimlik seçer (örn. `com.<ekip>.yanibasi`) ve uygulama adı "Yanıbaşı" yapılır.

## 2. Riskler

| Risk | Olasılık | Etki | Azaltma |
|---|---|---|---|
| Mevcut şemada RLS kapalı veya eksik | Bilinmiyor | Kritik | Q1, ilk iş |
| Release APK'da INTERNET izni eksik | **Kesin** (bugünkü durum) | Yüksek | Manifest düzeltmesi; hafta 1'de release APK ile duman testi |
| SDK sürüm farkı | **Kesin** (bu makinede) | Yüksek | Q3 |
| SMTP kısıtı nedeniyle auth akışlarının takılması | Yüksek | Orta | Q4 |
| Bulut projesinin hareketsizlikte duraklaması / yedek olmaması | Orta | Orta | Demodan önce kontrol; `seed.sql` ile yeniden üretilebilir veri |
| 30 Ekim 2026'dan sonra oluşturulan tabloların Data API'de görünmemesi | Yüksek | Orta (kafa karıştırıcı "tablo yok" hataları) | Her migration'da açık GRANT |
| Kapsam şişmesi (PDF + grafik + bildirim + belirti) | Yüksek | Yüksek | Kapı koşulu ([mvp-scope.md](mvp-scope.md)) |
| Riverpod öğrenme maliyeti | Orta | Orta | Q13, tek örnek kalıp |
| Bildirimlerin cihaz üreticisine göre gecikmesi | Orta | Düşük | Kesin zamanlı alarm vaat edilmez; izin reddinde uygulama çalışır |
| Sağlık içeriğinde yanlış bilgi | Orta | Yüksek | Kaynak zorunluluğu, ikinci kişi incelemesi, tıbbi sınır metinleri |

## 3. Brif ile görev dağılımı arasındaki diğer notlar

| Konu | Brif | Görev dağılımı | Durum |
|---|---|---|---|
| Profil ve gebelik verisi | Ayrı kavramlar (§4.1) | Hafta 1, Büşra Yaşar: "anne adayı profil formu… gebelik başlangıç verileri" | Çelişki değil. Tek form iki tabloya yazabilir; veri modeli ayrı kalmalı. |
| Brif dosyası biçimi | `docs/arsiv/mimari-brif.md` §1–14 bir Python betiğinin (`pypandoc`) içinde metin dizesi olarak duruyor; §15 ve sonrası betiğin dışında | — | Belgenin kendisinde biçim sorunu. İçerik eksiksiz okundu. |
| ADR numaraları | Brif §2 ile §25 farklı numaralandırma veriyor | — | Görev talimatındaki ve brif §25'teki liste kullanıldı |

## 4. Geliştirmeye başlamadan önce ekibin onaylaması gereken kararlar

1. **Q1:** Mevcut şemanın incelenmesi ve fark tablosunun doldurulması. Diğer veri kararlarının ön koşulu.
2. **Q3:** Flutter sürümünün sabitlenmesi.
3. **[ADR-001](adr/ADR-001-architecture-and-backend.md):** Flutter + Supabase, ayrı API yok.
4. **[ADR-002](adr/ADR-002-state-management-and-routing.md):** Riverpod (kod üretimi yok) + `go_router` (Q13 ile birlikte).
5. **[ADR-003](adr/ADR-003-data-access-and-data-models.md) + Q10 + Q11:** Repository kuralı, elle yazılmış modeller, gebelik ve ölçüm modeli.
6. **[ADR-004](adr/ADR-004-security-and-rls.md) + Q12:** RLS kalıbı, bileşik FK, açık GRANT, migration sahipliği.
7. **Q4:** E-posta doğrulama ve şifre sıfırlama yaklaşımı.
8. **Q7, Q8:** PDF ve belirti günlüğünün kapsamı.
9. **[ADR-006](adr/ADR-006-content-strategy.md):** İçeriğin yerel JSON'da tutulması.
