# ADR-003: Veri erişimi ve veri modelleri

- **Durum:** Accepted (2026-10-18; ekip ilk toplantıda itiraz ederse güncellenir)
- **Tarih:** 2026-10-17
- **Brif karşılaştırması:** Kod üretimi kullanılmaması **Agree** (brif §3.7). Repository yapısı **Modify** (ayrı soyut sınıf yok). Ölçüm modeli **Modify** (brif iki seçeneği açık bırakmıştı; tek tablo + türe özgü kolonlar seçildi). Gebelik geçmişi **Modify** (brif "açık karar" demişti; geçmiş destekli model seçildi).

## Bağlam

- Yaklaşık 6 tablo ve 7–8 model sınıfı var. Supabase yanıtları `Map<String, dynamic>` olarak geliyor.
- Flutter rehberi repository desenini "Strongly recommend", değişmez modelleri "Strongly recommend", `freezed`/`built_value` kullanımını "Recommend", soyut repository sınıflarını "Strongly recommend" olarak sınıflandırıyor.
- Tarih alanları gün kaymasına açık: `date` ve `timestamptz` ayrımı var ([data-model.md §4.3](../data-model.md#43-tarih-aritmetiği-saat-dilimi-güvenliği)).

## Karar

### Veri erişimi

1. Her özellik için tek bir **repository** sınıfı (`features/<özellik>/data/<özellik>_repository.dart`). Repository `SupabaseClient` alır, sorguyu yapar, sonucu modele çevirir ve hataları `AppFailure` türüne eşler.
2. Ayrı bir "service" katmanı (Flutter rehberindeki anlamıyla) **yok**. Supabase istemcisi zaten servis görevi görüyor.
3. Ayrı **soyut repository sınıfı yok.** Dart'ta her sınıf örtük bir arayüz olduğu için testte `implements` ile fake yazılabilir. Rehberdeki "farklı ortamlar için farklı uygulama" ihtiyacı burada yerel/bulut URL'si ile karşılanıyor.
4. `domain/` katmanı yalnızca gerçek iş kuralı olan yerlerde bulunur. Use-case sınıfı **yok**. Rehber bunu karmaşık mantık veya birden çok repository birleşimi için "Conditional" olarak sınıflandırıyor. Ana sayfa birden çok kaynağı birleştiriyor, ama bu iş bir controller içinde yapılabilecek kadar basit.
5. Sorgular **gereken kolonları** seçer (`select('id, type, measured_at, weight_kg, …')`); `select('*')` kullanılmaz. Liste sorguları sayfalanır veya sınırlanır (ör. son 100 ölçüm).

### Modeller

1. **Elle yazılmış, değişmez** Dart sınıfları: `final` alanlar, `const` kurucu, `fromJson`/`toJson`, gerektiğinde `copyWith`. `freezed`, `json_serializable` ve `build_runner` kullanılmaz.
2. Durum alanları Dart `enum` olarak tutulur ve JSON eşlemesi açıkça yazılır. Bilinmeyen bir değer açık bir hata verir, sessizce varsayılana düşmez.
3. `date` kolonları `core/dates/calendar_date.dart` yardımcılarıyla `'YYYY-MM-DD'` ↔ tarih olarak çevrilir. `timestamptz` alanları `DateTime.parse(...).toLocal()` ile okunur ve `toUtc().toIso8601String()` ile yazılır.
4. Her modelin gidiş-dönüş testi yazılır (U5). Bu test, kod üretimi olmamasının getirdiği hata riskini dengeler.
5. API modeli ile domain modeli **ayrı değildir**. Rehber bunu büyük uygulamalar için "Conditional" sayıyor.

### Ölçüm modeli

Türe özgü kolonları ve **şekil `CHECK`'i** olan tek `health_measurements` tablosu ([data-model.md §5.3](../data-model.md#53-health_measurements-tek-tablo-türe-özgü-kolonlar)). Dart tarafında tek bir `Measurement` sınıfı ve türe göre doldurulan alanlar kullanılır.

### Gebelik modeli

Geçmişi destekleyen `pregnancies` tablosu, kısmi unique indeksle en fazla bir aktif kayıt, kaydedilmeyen türetilmiş değerler ([data-model.md §5.2](../data-model.md#52-pregnancies)).

## Alternatifler

### Model üretimi

| Seçenek | Artı | Eksi | Sonuç |
|---|---|---|---|
| **Elle yazılmış modeller** | Ek araç yok; okunması kolay; ~8 sınıf için yönetilebilir | Tekrarlayan `fromJson`/`toJson`; alan adı yazım hatası riski (testlerle kapatılıyor) | **Seçildi** |
| `freezed` + `json_serializable` | Eşitlik, `copyWith`, JSON otomatik; Flutter rehberi öneriyor | `build_runner` adımı, üretilen dosyalarda çakışma, 5 kişide sürüm uyumu, öğrenme maliyeti | Reddedildi (yeniden değerlendirme koşuluna bakın) |
| Ham `Map` kullanımı | Sıfır kod | Tip güvenliği yok; hatalar UI'da ortaya çıkar | Reddedildi |

### Ölçüm saklama

| Seçenek | Artı | Eksi | Sonuç |
|---|---|---|---|
| **Tek tablo + türe özgü kolonlar + şekil CHECK** | Tek repository, tek RLS politika seti, tek liste/grafik sorgusu; tansiyonun iki değeri doğal; DB türe göre geçerliliği zorluyor | Her satırda boş kolonlar; yeni tür eklemek migration gerektirir | **Seçildi** |
| Tek tablo + genel `value1`/`value2`/`unit` | Esnek | Anlamsız kolonlar; birim karışıklığı; doğrulama zayıf (brif §16.3'ün uyardığı durum) | Reddedildi |
| Tür başına tablo (4 tablo) | Her tablo sade | 4 kat RLS, test, repository ve sorgu; birleşik geçmiş listesi için `union` | Reddedildi |
| `jsonb` değer kolonu | Esnek | DB'de doğrulama zor, sorgu ve grafik karmaşık | Reddedildi |

### Randevu soruları

Ayrı `appointment_questions` tablosu (seçildi) ile `appointments.questions jsonb` karşılaştırıldı. Tek tek işaretleme, sıralama ve düzenleme gerektiği için ayrı tablo seçildi ([data-model.md §5.5](../data-model.md#55-appointment_questions)).

### Hazırlık listesi

Şablonun yerel JSON'da, yalnızca işaretlerin DB'de tutulması (`checklist_progress`, seçildi) ile şablonun DB'ye kopyalanması karşılaştırıldı. Kopyalama, kullanıcı başına tekrarlanan veri ve şablon güncelleme sorunu getirdiği için reddedildi ([data-model.md §5.6](../data-model.md#56-checklist_progress)).

## Gerekçe

- Projede 8 civarında model var. Kod üretiminin kazandırdığı süre, `build_runner` öğrenme maliyetini ve çakışma riskini karşılamıyor.
- Ölçümlerde DB düzeyindeki şekil kontrolü, istemci hatalı veri gönderse bile bütünlüğü korur. Brif §4.1 *"Yalnızca Flutter doğrulamasına güvenilmemelidir"* diyor.
- Bileşik FK'ler ([ADR-004](ADR-004-security-and-rls.md)), modelde her alt kaydın `user_id` taşımasını gerektiriyor. Bu tekrar bilinçli bir seçimdir ve RLS'yi basitleştirir.

## Sonuçlar ve ödünleşimler

- (+) Basit araç zinciri; her ekip üyesi model kodunu okuyabilir.
- (−) Eşitlik (`==`/`hashCode`) yalnızca gerektiği yerde elle yazılır. Riverpod'un gereksiz yeniden çizimleri önlemesi için bazı modellerde gerekebilir.
- (−) Şema değişikliği hem migration'ı hem modeli hem testi etkiler. Ortak veri sözleşmesi (Gamze'nin sorumluluğu) migration PR'ı ile aynı anda güncellenir.

## Güvenlik ve test etkileri

- U5 (model gidiş-dönüş), U2 (tarih), U6 (hata eşleme) testleri.
- Repository'ler `user_id` göndermez; DB varsayılanı `auth.uid()` kullanılır. Gönderilirse RLS yine doğrular.

## Sonuç (2026-11-19)

Karar uygulandı. Özellik repository'leri somut Dart sınıflarıdır; testlerde
fake repository'ler kullanılır. Gebelik, ölçüm, randevu, içerik, kontrol listesi,
belirti ve rapor modelleri elle yazılmış değişmez domain sınıflarındadır;
`freezed` veya JSON kod üretimi eklenmedi.

## Kaynaklar

| Başlık | URL | Kontrol | Desteklediği karar | Sınırlama |
|---|---|---|---|---|
| Flutter: Architecture recommendations | https://docs.flutter.dev/app-architecture/recommendations | 2026-10-17 | Repository, değişmez modeller, `freezed` (Recommend), ayrı API/domain modelleri (Conditional), soyut repository (Strongly recommend) | Soyut repository önerisi, Dart'ın örtük arayüzleri nedeniyle uyarlandı |
| Flutter: App architecture guide | https://docs.flutter.dev/app-architecture/guide | 2026-10-17 | Use-case'leri yalnızca gerektiğinde ekleme | — |
| T.C. Sağlık Bakanlığı Doğum Öncesi Bakım Yönetim Rehberi (2018) | https://platform.who.int/docs/default-source/mca-documents/policy-documents/guideline/TUR-MN-21-01-GUIDELINE-2018-tur-Antenatal-Care-Management-Guidelines.pdf | 2026-10-17 | mg/dl birimi | 2018 tarihli |

## Yeniden değerlendirme koşulları

- Model sayısı 15'i geçerse veya JSON eşleme hataları tekrarlanırsa → `json_serializable` (yalnızca JSON için) değerlendirilir.
- Q1 incelemesinde mevcut ölçüm tablosu farklı bir yapıdaysa ve içinde veri varsa → geçiş maliyeti karşılaştırılır.
- Kullanıcının kendi ölçüm türünü tanımlaması istenirse → tek tablo yapısı yeniden ele alınır.
