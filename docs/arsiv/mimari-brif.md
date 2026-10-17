> **Arşiv belgesi.** Bu brif, 2026-10-17 mimari araştırmasının başlangıç girdisiydi. Güncel kararlar `docs/` altındaki belgelerde ve ADR'lerdedir; çelişki olursa onlar geçerlidir. Orijinal dosya bir Python betiğinin içine gömülüydü; yalnızca betik satırları çıkarıldı, metin değiştirilmedi.

# Yanıbaşı — Mimari Ön Kararlar ve Teknik Araştırma Brifi

> **Belgenin amacı:** Bu belge, Yanıbaşı projesinin mimari ve teknik kararlarını araştırmak, tartışmak ve gerekçeli biçimde belgelendirmek için hazırlanmış bir başlangıç brifidir. Nihai mimari karar kaydı değildir. Claude bu belgeyi, mevcut kod tabanını ve ekip görev dağılımı belgesini birlikte incelemeli; güncel resmî dokümantasyonu araştırmalı; önerileri doğrulamalı, itiraz etmeli ve sonuçları `docs/` altında karar kayıtları hâline getirmelidir.
>
> **Önemli:** Bu belgedeki öneriler körü körüne uygulanmamalıdır. Mevcut kod, gerçek Supabase şeması, SDK sürümleri, dersin teslim koşulları ve yedi haftalık süreyle karşılaştırılmalıdır. Bir öneri gereksiz, uyumsuz veya riskliyse gerekçesiyle değiştirilebilir.

---

## 1. Proje bağlamı ve çalışma ilkeleri

### 1.1 Proje özeti

Yanıbaşı, gebelik sürecinde anne adaylarına takip, bilgilendirme ve günlük yaşam desteği sunmayı amaçlayan Flutter tabanlı bir mobil uygulamadır. Bu, beş kişilik öğrenci ekibinin yaklaşık yedi haftada tamamlamayı hedeflediği bir üniversite projesidir. Öğretim görevlisi tarafından belirlenmiş bir backend veya API teknolojisi zorunluluğu bulunmamaktadır.

Uygulama tıbbi tanı koyan, tedavi öneren veya acil sağlık hizmetinin yerine geçen bir sistem olarak tasarlanmamalıdır. Kullanıcının kendi girdiği kayıtları takip etmesine ve kaynakları belli genel bilgilere erişmesine yardımcı olmalıdır.

### 1.2 Mevcut durum

Şu ana kadar bilinenler:

- GitHub deposu oluşturuldu.
- Flutter uygulamasının başlangıç iskeleti eklendi.
- `lib/` içinde şu an yalnızca `main.dart` bulunuyor.
- `main.dart`, `MaterialApp`, tema, alt navigasyon ve örnek ana sayfa/rahatlama/takip/profil ekranlarını içeriyor.
- Ana sayfadaki isim, gebelik haftası, su tüketimi ve kartlar sabit örnek veriler. Bunlar gerçek kullanıcı verisi değildir.
- `supabase_flutter` bağımlılığı ekli ve `main.dart` içinde Supabase başlatılıyor.
- Supabase projesi ve tablolar oluşturulmuş. Ancak bu brifi hazırlayan kişi mevcut şemayı, RLS politikalarını veya migration geçmişini henüz incelemedi. Gamze bu alandaki mevcut çalışmanın sorumlusudur.
- `pubspec.yaml` içinde `flutter`, `cupertino_icons`, `supabase_flutter`; geliştirme bağımlılıklarında `flutter_test` ve `flutter_lints` bulunuyor.
- SDK aralığı `^3.13.5` olarak yazılmıştır. Kurulu Flutter/Dart sürümleri ve paket uyumluluğu ayrıca doğrulanmalıdır.
- Firebase Cloud Messaging ve Google Maps README'de gelecekte eklenebilecek teknolojiler olarak anılmıştır; bunların MVP için zorunlu olduğuna dair karar yoktur.
- Node.js/REST API zorunluluğu yoktur.
- Henüz ayrıntılı mimari kararlar, test stratejisi ve içerik yönetimi üzerinde ekipçe kesinleşmiş bir tasarım yoktur.

### 1.3 Projenin temel kısıtları

1. Takvim yaklaşık yedi haftadır.
2. Ekip beş kişidir; görev dağılımı ayrıca proje köküne eklenecek bir belgede bulunacaktır.
3. İlk hedef, sunumda uçtan uca gösterilebilen, gerçekten çalışan ve güvenli bir MVP'dir.
4. Süreyi tüketen ancak kullanıcıya değer katmayan katmanlar, paketler, altyapılar veya dokümantasyon üretilmemelidir.
5. Güvenlik, kişisel verilerin korunması ve gebelik hesaplarının doğruluğu “vakit kalırsa” yapılacak işler değildir.
6. Mevcut Supabase şeması görülmeden yeni şema doğrudan uygulanmamalı; önce karşılaştırma yapılmalıdır.
7. Kod yazımına geçmeden önce kritik mimari kararlar gerekçeleriyle kaydedilmelidir. Ancak tüm küçük ayrıntıların karara bağlanması beklenerek geliştirme de gereksiz yere durdurulmamalıdır.

### 1.4 Karar verme ilkeleri

- Önce gereksinim ve gerçek kullanıcı akışı, sonra teknoloji.
- Önce çalışan basit çözüm, ihtiyaç doğarsa daha karmaşık çözüm.
- Güvenlik sınırları arayüzde değil, güvenilir backend/veritabanı katmanında uygulanmalıdır.
- Kritik iş kuralları widget'ların içine gömülmemelidir.
- Her önemli kararın gerekçesi, alternatifleri, sonuçları ve yeniden değerlendirme koşulları belgelenmelidir.
- Kararlar güncel resmî dokümantasyonla doğrulanmalıdır. Blog veya eski örnekler tek başına yeterli kanıt sayılmamalıdır.
- Claude, mevcut uygulamayı görmeden “baştan yazma” önermemeli; her değişikliğin faydasını ve maliyetini açıklamalıdır.
- Kararların durumu açıkça etiketlenmelidir: **Öneri**, **Doğrulandı**, **Kabul edildi**, **Reddedildi**, **Açık soru**.

---

## 2. Claude'dan beklenen çalışma şekli

Bu belgeyi okuduktan sonra hemen uygulama kodu üretme veya paket ekleme. Önce araştırma ve karar analizi yap.

### Aşama A: Mevcut durumu incele

1. Git deposunun gerçek içeriğini incele.
2. `pubspec.yaml`, `pubspec.lock`, `analysis_options.yaml`, `main.dart`, testler ve varsa diğer dosyaları oku.
3. Mevcut Supabase şeması, ilişkiler, indeksler, RLS politikaları, Auth ayarları ve migration geçmişini ekipte ilgili kişiden talep et. Erişimin yoksa varmış gibi davranma.
4. README'de yazan özellikleri çalışan özellikler olarak kabul etme. Kodla doğrulanmayan her şeyi “planlanan” olarak işaretle.
5. Proje kökünde bulunan ekip görev dağılımı belgesini oku. Mimari, görev sahipliğini ve paralel çalışmayı desteklemelidir.
6. Gerçek SDK ve paket sürümlerini doğrula. `pubspec.yaml` içindeki SDK aralığını tek başına kurulu SDK'nın kanıtı sayma.

### Aşama B: Güncel kaynaklarla araştır

Gereken alanlarda öncelikle resmî kaynaklara başvur:

- Flutter mimari önerileri ve test dokümantasyonu
- Dart/Flutter paketlerinin resmî dokümantasyonu
- Riverpod ve `go_router` resmî dokümantasyonu
- Supabase Flutter, Auth, PostgreSQL, RLS, Storage, Edge Functions ve yerel geliştirme/migration dokümantasyonu
- Firebase Cloud Messaging ve Flutter yerel bildirim paketlerinin resmî belgeleri
- Google Maps/konum izinleriyle ilgili resmî belgeler, yalnızca bu özellikler kapsamda kalırsa
- Türkiye'de kişisel veri ve sağlık verisi işlenmesiyle ilgili güncel KVKK kaynakları; gerektiğinde kurumun/uzmanın hukuki değerlendirme yapması gerektiğini açıkça belirt

Her önemli teknik öneri için kaynak URL'si, kaynağın güncelliği ve karar üzerindeki etkisini belirt. Doğrulayamadığın şeyi doğrulanmış gibi yazma. Paketlerin sürümlerini kontrol et; yalnızca “en yeni” olduğu için sürüm seçme.

### Aşama C: Alternatifleri karşılaştır

Her ana karar için:
- İhtiyaç ve bağlam
- En az iki gerçekçi seçenek (gereksiz seçenekler ekleme)
- Artılar ve eksiler
- Yedi haftalık projeye etkisi
- Güvenlik/test/bakım etkisi
- Önerilen karar ve gerekçesi
- Kararın hangi durumda yeniden açılacağı

### Aşama D: Dokümantasyon üret

Araştırmadan sonra aşağıdaki belgeleri `docs/` altında oluştur veya mevcut belgeleri düzenle. İlk turda yalnızca teknik karar ve tasarım belgeleri hazırlanmalı; ayrıntılı haftalık görev planı ve kod uygulaması sonraki aşamadır.

Önerilen dosyalar:

- `docs/architecture.md`
- `docs/adr/ADR-001-architecture-and-backend.md`
- `docs/adr/ADR-002-state-management-and-routing.md`
- `docs/adr/ADR-003-data-access-and-models.md`
- `docs/adr/ADR-004-testing-strategy.md`
- `docs/adr/ADR-005-content-and-health-information.md`
- `docs/security-and-privacy.md`
- `docs/data-model.md`
- `docs/testing-strategy.md`
- `docs/content-strategy.md`
- `docs/open-questions.md`

Gerekli görmediğin bir belgeyi sırf listede var diye üretme. Aynı bilgiyi birden çok dosyada tekrar etmekten kaçın. `architecture.md` üst düzey genel bakış olmalı; ADR'ler tekil kararları, diğer belgeler ayrıntıları içermelidir. Dosya sayısını değil, bakım kolaylığını optimize et.

---

## 3. Mimari ve backend yaklaşımı

### 3.1 Ön değerlendirme

Mevcut başlangıç için ilk aday mimari:

- Flutter + Dart
- Supabase Auth
- Supabase PostgreSQL
- PostgreSQL Row Level Security (RLS)
- Özellik bazlı, hafif katmanlı Flutter kod organizasyonu
- Riverpod durum yönetimi adayı
- `go_router` navigasyon adayı
- Flutter birim/widget testleri ve Supabase/PostgreSQL güvenlik testleri

Bunlar nihai karar değil, doğrulanması gereken önerilerdir.

### 3.2 Node.js API gerekli mi?

Öğretim görevlisi Node.js veya REST API zorunluluğu koymamıştır. Bu nedenle yalnızca “profesyonel görünmesi” için Node.js API eklenmemelidir.

Karşılaştırılacak seçenekler:

**Seçenek A: Flutter → Supabase**
- Flutter, Supabase Auth ile kullanıcı oturumu açar.
- İzin verilen veri işlemleri Supabase istemcisi üzerinden yapılır.
- PostgreSQL RLS her kullanıcıya ait satırların erişimini sınırlar.
- Güvenilir sunucu işlemleri gerektiğinde Supabase Edge Functions veya uygun backend mekanizması değerlendirilir.

**Seçenek B: Flutter → Node.js API → PostgreSQL/Supabase**
- Özel bir API katmanı tüm istemci isteklerini karşılar.
- Ek dağıtım, kimlik doğrulama, hata yönetimi, API testleri ve bakım gerekir.
- Merkezi sunucu iş kuralları veya özel entegrasyonlar varsa faydalı olabilir.

**Başlangıç önerisi:** Somut gereksinim ortaya çıkmadıkça Seçenek A. Claude bu öneriyi, mevcut şema ve özellikler üzerinden sınamalı. Node.js kullanmamak, güvenlik veya mimariyi ihmal etmek anlamına gelmez.

### 3.3 Supabase güvenlik kuralları

- `service_role` veya benzeri ayrıcalıklı secret anahtarlar mobil uygulamaya hiçbir koşulda konmamalıdır.
- Publishable/anon istemci anahtarı gizli sunucu sırrı olarak tanımlanmamalıdır; ancak tek başına erişim güvenliği sağlamaz. RLS ve uygun API politikaları zorunludur.
- RLS, kullanıcıya özel bütün tablolarda uygulanmalı ve doğrulanmalıdır.
- Yetkilendirme yalnızca ekranları gizlemeye veya istemci tarafındaki kontrole dayandırılmamalıdır.
- Kullanıcıya ait satırlarda sahiplik ilişkisi tutarlı biçimde tanımlanmalıdır. `auth.uid()` veya güncel Supabase dokümantasyonundaki doğru mekanizmayla doğrulama yapılmalıdır.
- RLS için yalnızca `SELECT` değil, `INSERT`, `UPDATE` ve `DELETE` politikaları da incelenmelidir.
- Başka kullanıcıya ait `id` göndererek kayıt okuma/değiştirme denemeleri test edilmelidir.
- RLS'nin Storage dosyaları için de ayrıca ele alınması gerekir. Veritabanı RLS'si Storage erişimini otomatik olarak çözmez.
- Kullanıcı hesabı silinirse ilişkili verilerin ne olacağı kararlaştırılmalıdır.
- Hata mesajları token, özel anahtar veya hassas veri sızdırmamalıdır.
- RLS politikalarının yalnızca varlığı değil, doğru davranışı test edilmelidir.

### 3.4 Flutter katmanları ve sorumluluklar

Önerilen genel yapı:

```text
lib/
  main.dart
  app/
    app.dart
    router.dart
    theme/
      app_theme.dart
  core/
    config/
    errors/
    utils/
    widgets/
  features/
    auth/
      data/
      domain/
      presentation/
    home/
      presentation/
    pregnancy/
      data/
      domain/
      presentation/
    health_tracking/
      data/
      domain/
      presentation/
    appointments/
    content/
    relaxation/
    reports/
    profile/
```

Bu bir başlangıç şablonudur, değişmez bir klasör sözleşmesi değildir.

Kurallar:
- `main.dart` yalnızca uygulamayı başlatmalı ve gerekli başlangıç bağımlılıklarını kurmalıdır.
- `app/` uygulama kabuğu, tema ve navigasyonu içerir.
- `core/` gerçekten birden fazla özellik tarafından kullanılan ortak kodları içerir; tüm kodları buraya yığmak yasaktır.
- `features/` özellik sahipliğini ve kod sınırlarını belirginleştirir.
- `presentation/` ekranlar, widget'lar ve kullanıcı etkileşimlerini içerir.
- `domain/` kritik iş kuralları ve gerekli modelleri içerir. Basit özelliklerde boş yere oluşturulması gerekmez.
- `data/` veri kaynağı erişimi, repository ve veri eşleme işlemlerini içerir.
- Ekran widget'larının içinde büyük Supabase sorguları ve iş kuralları bulunmamalıdır.
- Her özellik için zorunlu olarak üç katman ve çok sayıda soyutlama yaratılmamalıdır.
- Bir dosyanın nerede olması gerektiği, teknik etiketten önce sorumluluğuna göre belirlenmelidir.
- Ortak bileşenler ancak gerçekten ortak olduklarında `core/widgets` alanına taşınmalıdır.

### 3.5 Durum yönetimi

Riverpod güçlü bir adaydır. Claude şunlarla karşılaştırmalıdır:
- Riverpod
- Flutter'ın yerleşik `setState`/`ChangeNotifier` yaklaşımı
- Gerekçeli olarak gerekiyorsa BLoC

Önerilen yaklaşım:
- Küçük ve yalnızca tek widget'a ait durumlar için `setState` kullanılabilir.
- Oturum, gebelik verisi, sağlık kayıtları ve birden çok ekranın paylaştığı asenkron veri akışları için tek, tutarlı bir yaklaşım seçilmelidir.
- Riverpod seçilirse sağlayıcılar (providers) gelişigüzel her dosyaya yayılmamalı; özellik sınırlarına göre organize edilmelidir.
- Yükleniyor, boş veri, başarılı sonuç ve hata durumları açıkça yönetilmelidir.
- State management paketi bir iş kuralı katmanının yerine geçmez.

### 3.6 Navigasyon

`go_router` aday olarak değerlendirilsin. Mevcut `NavigationBar` yapısının kalıcı alt sekme kabuğuna dönüşmesi gerekebilir.

Kararlaştırılacaklar:
- Giriş/kayıt ekranları ve oturum durumuna bağlı yönlendirme
- Alt sekmeler
- Form ve detay sayfaları
- Geri gezinme davranışı
- Kullanıcı oturumu değiştiğinde yönlendirme
- İleride derin bağlantı gerçekten gerekirse nasıl destekleneceği

Navigasyon kontrolü yetkilendirme yerine geçmez.

### 3.7 Modelleme ve kod üretimi

İlk aşamada `freezed`, `json_serializable`, `build_runner` gibi kod üretim araçları zorunlu tutulmamalıdır. Basit Dart modelleri ve kontrollü JSON eşlemesi yeterli olabilir.

Claude, otomatik model üretiminin proje boyutunda gerçek fayda sağlayıp sağlamadığını değerlendirmelidir. Seçim yapılırsa tüm ekip aynı kuralları kullanmalı ve üretilen dosyaları elle düzenlememelidir.

---

## 4. Veri modeli için başlangıç önerisi

Bu bölüm, mevcut Supabase tablolarını görmeden hazırlanmıştır. Dolayısıyla yeni tablo oluşturma talimatı değildir. Önce mevcut şema ile karşılaştırılmalı, eksikler ve riskler raporlanmalıdır.

### 4.1 Tasarım ilkeleri

- Kullanıcı profili ile gebelik süreci ayrı kavramlardır.
- Bir kullanıcı ileride birden fazla gebelik geçmişine sahip olabilir. İlk arayüz yalnızca bir aktif gebelik gösterebilir; veri modeli mümkünse geçmiş kayıtları gereksiz veri kaybı olmadan desteklemelidir.
- Kullanıcıya özel her kayıt, sahibiyle açıkça ilişkilendirilmelidir.
- Türetilmiş değerleri gereksiz yere tekrar tekrar saklamayın. Örneğin gebelik haftası, referans tarihten hesaplanabiliyorsa ana veri olarak tarihi saklamak ve haftayı hesaplamak genellikle daha tutarlıdır.
- Kullanıcı tarafından kaydedilen tarih/saat ile sunucunun kayıt zamanı farklı kavramlardır.
- Ölçüm değerleri birimiyle birlikte ve veri tipi doğru seçilerek saklanmalıdır.
- Silme, hesap kapatma ve veri saklama davranışları belirlenmelidir.
- Gereksiz kişisel veri toplanmamalıdır.
- İlişkiler ve indeksler gerçek sorgu desenlerine göre seçilmelidir.
- Tablolarda varsayılanlar, `NOT NULL`, `CHECK`, foreign key ve benzersizlik kısıtları gerektiğinde kullanılmalıdır. Yalnızca Flutter doğrulamasına güvenilmemelidir.

### 4.2 Aday varlıklar

Claude mevcut tablolarla karşılaştırarak aşağıdaki varlıkların gerçekten gerekip gerekmediğini değerlendirsin:

#### `profiles`
Kullanıcıya ait temel uygulama profili.
- `id`: Supabase Auth kullanıcısıyla ilişki; çoğu tasarımda Auth kullanıcı kimliğiyle aynı UUID.
- `display_name` gibi uygulama için gerekli alanlar.
- `created_at`, `updated_at`.
- Doğum tarihi, telefon veya başka hassas alanlar yalnızca gerçek gereksinim varsa tutulmalı.
- Profil kaydının Auth kullanıcısı silindiğinde nasıl ele alınacağı belirlenmeli.

#### `pregnancies`
Gebelik süreci kaydı.
- UUID birincil anahtar.
- `user_id` sahiplik alanı.
- Gebelik hesaplaması için seçilmiş referans tarih (örneğin son adet tarihi veya doktor tarafından belirlenmiş tahmini doğum tarihi); hangi bilginin esas alınacağı ürün akışında açıkça seçilmeli.
- Gerekliyse tahmini doğum tarihi ve bunun kaynağı.
- Aktif/geçmiş durumunu ifade eden alan veya eşdeğer bir tasarım.
- `created_at`, `updated_at`.
- Kullanıcı başına aynı anda yalnızca bir aktif gebelik isteniyorsa bu kural veritabanında nasıl güvence altına alınacağı araştırılmalı.
- Hassas gebelik geçmişi gereksiz yere silinmemeli veya süresiz tutulacağı varsayılmamalı; ürün ve veri saklama kararı belgelenmeli.

Gebelik haftası hesaplama mantığı `domain` katmanında saf ve test edilebilir bir fonksiyon olmalıdır. Son adet tarihi ile tahmini doğum tarihi gibi girdiler birbirine karıştırılmamalı. Tarih ve hafta hesaplarında saat dilimi, gün sınırları, artık yıl ve sınır değerleri test edilmelidir. Uygulama bunu tıbbi değerlendirme olarak sunmamalıdır.

#### `health_records` veya ölçüm türüne göre tablolar
Kilo, tansiyon, nabız ve kan şekeri gibi kayıtlar için iki yaklaşım karşılaştırılmalı:
1. Ortak ölçüm tablosu ve tür/birim alanları.
2. Ölçüm tipine göre ayrı tablolar.

Karar yalnızca tablo sayısını azaltmak için verilmemeli. Ölçümlerin farklı alanları, doğrulama kuralları ve rapor ihtiyaçları dikkate alınmalı. Örneğin tansiyonun sistolik/diastolik değerleri tek bir sayı değildir. Her ölçümde mümkünse:
- UUID
- `user_id`
- gerekiyorsa `pregnancy_id`
- ölçüm türü
- uygun değer alanları
- birim
- ölçümün gerçekleştiği zaman (`measured_at`)
- kayıt oluşturulma zamanı
- isteğe bağlı kullanıcı notu

Sınırsız metin veya geçersiz sayısal değerler kabul edilmemeli. Tıbbi eşiklere göre otomatik tanı veya tedavi tavsiyesi verilmemeli.

#### `appointments`
- UUID
- `user_id`
- gerekiyorsa `pregnancy_id`
- başlık veya randevu türü
- tarih/saat
- isteğe bağlı not ve konum
- tamamlandı/iptal edildi gibi durum
- `created_at`, `updated_at`

Hatırlatma zamanı randevu zamanından ayrı bir kavramdır. İlk sürümde yalnızca cihaz üzerinde çalışan yerel hatırlatma yapılacaksa bunun veri modeline ve cihaz izinlerine etkisi araştırılmalı.

#### `appointment_questions` veya randevu hazırlık notları
Doktora sorulacak sorular, görüşme notları ve randevuyla ilişkili hazırlık maddeleri için basit bir yapı.
- Soru/notun sahibi
- İlgili randevu
- Metin
- Tamamlandı işareti gerekiyorsa
- Oluşturulma/güncellenme zamanı

İlk sürümde ayrı bir tablo yerine JSON veya randevuya gömülü bir alan önerilecekse, sorgulanabilirlik, doğrulama ve veri güncelleme etkileri açıklanmalı.

#### `content_articles` / haftalık içerik
İki seçeneği karşılaştır:
1. İçerikleri uygulama içindeki sürümlenmiş yerel JSON/asset dosyalarında tutmak.
2. İçerikleri Supabase veritabanında tutmak.

İçeriklerin ilk sürümde sık değişip değişmeyeceği, içerik yönetim paneli bulunup bulunmayacağı, internet olmadan erişim gereksinimi ve kaynak takibi karar üzerinde etkili olmalı. İçerik veritabanında tutulacaksa haftası, başlığı, gövdesi, kaynak URL'si, kaynak erişim/gözden geçirme tarihi ve yayın durumu gibi alanlar değerlendirilmeli. Bir içerik için uygun kaynak ve uzman incelemesi süreci belirlenmeli.

#### `checklist_items`
Hastane çantası veya hazırlık listesi gerçekten MVP kapsamına girerse:
- Genel şablon maddeleri ile kullanıcıya özel işaretlenmiş durumların ayrımı yapılmalı.
- Her kullanıcıya özel tamamlandı durumu başka kullanıcılara sızmamalı.
- İçerik maddelerini her kullanıcı için tekrar tekrar çoğaltmanın gerekip gerekmediği değerlendirilmelidir.

#### `water_logs`, `sleep_logs`, `activity_logs`, `symptom_logs`
Bunlar README'de anılmış olsa da hepsinin MVP'ye girmesi gerekmiyor. Her biri için ayrı tablo açmadan önce kullanıcı değeri, test yükü ve yedi haftalık kapsam değerlendirilmelidir. Özellikle sağlık günlüğü ile sıradan alışkanlık takibini aynı kapsamda ele almak zorunlu değildir.

#### `emergency_contacts`, `partner_links`, konum paylaşımı
Varsayılan olarak MVP dışında tutulsun. Konum ve acil durum özellikleri güvenlik, izinler, erişim, gerçek zamanlılık ve kullanıcı beklentileri açısından daha yüksek risk taşır. Dahil edilmesi öneriliyorsa somut kullanım senaryosu ve güvenlik modeli yazılmalıdır.

### 4.3 İlişkiler ve sahiplik

Örnek olası ilişkiler:
- Auth user → profile
- User → pregnancies
- Pregnancy → health records
- User → appointments
- Appointment → appointment questions/notes
- Content → genel, kullanıcıya özel olmayan içerik

Bunlar mevcut şema ile karşılaştırılmalı ve gerçek kullanım akışlarıyla doğrulanmalıdır. Her ilişki için silme davranışı (`CASCADE`, `RESTRICT`, `SET NULL` vb.) bilinçli seçilmelidir. Otomatik `CASCADE` kullanımı hassas kullanıcı verilerinde dikkatle incelenmelidir.

### 4.4 Veri bütünlüğü ve migration

- Şema değişiklikleri elle yalnızca canlı Supabase panelinde yapılmamalı; mümkünse migration dosyalarıyla sürümlenmelidir.
- Ekip üyelerinin aynı tabloyu eşzamanlı ve habersiz biçimde değiştirmesi önlenmelidir.
- Her migration gözden geçirilebilir ve mümkünse geri alınabilir/ileri düzeltilebilir olmalıdır.
- Geliştirme ve test ortamlarıyla gerçek kullanıcı verileri ayrılmalıdır.
- Seed/test verileri gerçek kişisel veri içermemelidir.
- Tarih, sayı, enum/status alanları ve nullable alanlar için net sözleşmeler oluşturulmalıdır.
- İndeksler yalnızca tahminle değil, filtreleme ve ilişki desenlerine göre belirlenmelidir.

---

## 5. Sağlık içeriği, hesaplamalar ve güven sınırları

### 5.1 Gebelik hesaplaması

- Gebelik haftası hesaplaması UI widget'ının içinde olmamalıdır.
- Kullanılan referans tarih ve hesaplama yöntemi açıkça belgelenmelidir.
- Tarih hesabında yerel saat ve UTC dönüşümlerinin yanlış gün kaymasına neden olmaması test edilmelidir.
- Hesaplama için örnekler ve sınır durumları yazılmalıdır.
- Kullanıcıya tahmini bir hesaplama sunulduğu, bunun klinik değerlendirme yerine geçmediği açıkça belirtilmelidir.
- Doktor tarafından belirlenen tarihle kullanıcının girdiği tarihin aynı kavram olmadığı unutulmamalıdır.

### 5.2 İçerik güvenilirliği

- İçerikler güvenilir ve izlenebilir kaynaklara dayanmalıdır.
- Kaynak URL'si ve gözden geçirme tarihi mümkün olduğunca saklanmalıdır.
- Kaynağı olmayan sağlık iddiaları yayımlanmamalıdır.
- Kaynak metinler doğrudan kopyalanmamalı; lisans/telif koşulları gözetilerek özgün ve doğru özetler hazırlanmalıdır.
- Kullanıcıya kişisel tıbbi tanı veya tedavi önerisi verilmemelidir.
- Acil belirti veya risk durumları için içerik tasarlanacaksa güvenli yönlendirme uzman incelemesinden geçmelidir.
- “Uzman önerileri” veya “soru-cevap” özelliği ilk sürüme girecekse içeriklerin kim tarafından denetleneceği ve yanlış cevap riskinin nasıl azaltılacağı belirlenmelidir.
- AI destekli sağlık önerisi MVP kapsamına otomatik olarak eklenmemelidir.

### 5.3 Kullanıcı tarafından girilen sağlık verileri

- Uygulama ölçüm kaydı tutabilir; fakat ölçümlerden tanı çıkarmamalıdır.
- Kullanıcıya değerlerin klinik anlamı hakkında kesin ve bağlamsız hükümler verilmemelidir.
- Kayıt düzeltme ve silme akışları olmalıdır.
- Veri dışa aktarımı yapılacaksa kullanıcı onayı ve dosyanın cihazda paylaşılmasının doğurduğu gizlilik riskleri açıklanmalıdır.

---

## 6. Güvenlik, gizlilik ve KVKK değerlendirmesi

Bu bölüm teknik kontrol listesi sağlar; hukuki görüş yerine geçmez. Sağlıkla ilişkili veriler özel dikkat gerektirir. Proje kapsamında gerçek kullanıcı verisi kullanılacaksa veri işleme amacı, hukuki dayanak, bilgilendirme/izin ihtiyacı, saklama süresi ve silme davranışı yetkin bir kişi tarafından ayrıca değerlendirilmelidir.

### 6.1 Kimlik doğrulama ve oturum

- Supabase Auth akışları araştırılmalı: kayıt, giriş, çıkış, oturumun yeniden açılması, token yenileme ve hata durumları.
- Kullanıcı oturumu değiştiğinde önceki kullanıcının ekranda kalan verilerinin görünmesi önlenmelidir.
- Çıkış yapıldığında kullanıcıya özel önbellek/state temizlenmelidir.
- Parola sıfırlama ve e-posta doğrulama MVP için gerekli mi, değerlendirilmelidir.
- Ekran yönlendirmesi RLS'nin yerine geçmez.

### 6.2 RLS test matrisi

Her kullanıcıya özel tablo için en azından aşağıdaki senaryolar değerlendirilmelidir:

| Senaryo | Beklenen davranış |
|---|---|
| Kullanıcı A kendi kaydını okur | İzin verilir |
| Kullanıcı B, A'nın kaydını okumaya çalışır | Reddedilir veya satır görünmez |
| B, A'nın kaydını güncellemeye çalışır | Engellenir |
| B, A'nın kaydını silmeye çalışır | Engellenir |
| A, sahiplik alanını B olarak değiştirmeye çalışır | Engellenir |
| Oturumsuz kullanıcı özel kayda erişir | Engellenir |
| Yeni kayıt başka kullanıcı kimliğiyle gönderilir | Engellenir |
| Listeleme/filtreleme sorgusu başka kullanıcı verisi döndürür | Dönmemelidir |

Testler yalnızca uygulamanın arayüzünden yapılmamalı; veritabanı/API güvenlik sınırını sınamalıdır. Kullanılan test altyapısı ve komutları Supabase'in güncel resmî dokümantasyonuna göre seçilmelidir.

### 6.3 Gizli anahtarlar ve yapılandırma

- Publishable key istemci uygulamasında bulunabilir; erişim güvenliğini RLS sağlamalıdır.
- Secret/service-role anahtarı mobil uygulamaya, repoya veya istemciye dağıtılan yapılandırmaya konmamalıdır.
- `.env` veya `--dart-define` kullanılması tek başına istemci içine gömülen bir değeri gizli tutmaz.
- Gerçek kullanıcı şifreleri, tokenlar, kişisel veriler veya canlı anahtarlar GitHub'a eklenmemelidir.
- Yanlışlıkla sızan anahtarın yalnızca dosyayı silmekle güvenli hâle gelmediği, gerekirse döndürülmesi gerektiği belgelenmelidir.

### 6.4 Dosyalar ve raporlar

PDF raporu veya bebek fotoğrafları kapsam içine alınırsa:
- Dosyalar varsayılan olarak herkese açık URL ile sunulmamalıdır.
- Supabase Storage kullanılırsa Storage RLS/policy yapısı ayrıca tasarlanmalıdır.
- İmzalı URL'lerin geçerlilik süresi ve erişim kapsamı değerlendirilmelidir.
- Raporun cihazda saklanması veya başka uygulamalarla paylaşılması kullanıcı onayına dayanmalıdır.
- PDF içeriğinde gereksiz kişisel veri bulunmamalıdır.
- Dosya adları hassas bilgileri açığa çıkarmamalıdır.

### 6.5 Veri saklama ve hesap silme

Karara bağlanması gerekenler:
- Kullanıcı hesabı silindiğinde profil, gebelikler, sağlık kayıtları, randevular ve dosyalar ne olacak?
- Silme işlemi tek bir işlemde tamamlanabiliyor mu, yoksa güvenilir sunucu tarafı akışı gerekiyor mu?
- Yedekler ve loglar ne kadar süre tutuluyor?
- Gerçek kullanıcı verisi yerine demo/test verisi kullanmak mümkün mü?
- Kullanıcı verisini dışa aktarma kapsamda mı?

Bu sorular belirsiz bırakılmamalı; MVP'de uygulanmayacak özellikler için bile kapsam dışı kararı kaydedilmelidir.

---

## 7. Test stratejisi ve kalite kapıları

### 7.1 Test katmanları

**Birim testleri**
- Gebelik haftası ve tarih hesaplama
- Tarih aralığı/sınır durumları
- Sağlık kaydı doğrulama
- Veri dönüştürme ve filtreleme
- Formdan gelen değerlerin iş kuralına uygunluğu

**Widget testleri**
- Form doğrulama
- Yükleniyor, boş, başarılı ve hata durumları
- Navigasyonun önemli bölümleri
- Kullanıcı girdisi ve etkileşimler
- Sabit örnek verilerin gerçek veriymiş gibi gösterilmediği akışlar

**Entegrasyon testleri**
- Kayıt/giriş
- Gebelik bilgisi oluşturma ve tekrar görüntüleme
- Sağlık kaydı ekleme, düzenleme, silme
- Randevu oluşturma
- Oturum değişiminde önceki kullanıcının verisinin temizlenmesi

**Veritabanı/RLS testleri**
- Bölüm 6.2'deki kullanıcılar arası izolasyon senaryoları
- Yetkisiz insert/update/delete
- Sahiplik alanı değiştirme
- İlişkili kayıtların erişim kontrolü
- Storage kullanılıyorsa dosya erişim testleri

**Manuel cihaz kontrolleri**
- Android'de ana kullanıcı akışları
- Klavye, ekran boyutu ve geri tuşu
- İzin reddedildiğinde davranış
- Bildirim izinleri ve saat/tarih davranışı, yalnızca bildirimler eklenirse

### 7.2 Test yaklaşımının kapsamı

- Her modülün ana geliştiricisi o modülün birim/widget testlerinden sorumludur.
- RLS ve kullanıcılar arası izolasyon ayrıca bir gözden geçirmeye tabi tutulmalıdır.
- Testlerin geçmesi, tüm uygulamanın güvenli veya tıbben doğru olduğu anlamına gelmez.
- Başarısız testler görmezden gelinmemeli; testler sırf yeşil görünsün diye zayıflatılmamalıdır.
- Zaman kısıtı nedeniyle her satıra test yazmak hedef değildir. Önce yüksek riskli iş kuralları ve kullanıcı verisi sınırları test edilir.
- Her haftalık teslimde uygulamanın en az bir uçtan uca akışı çalışır durumda olmalıdır.

### 7.3 CI ve GitHub

Claude, yedi haftalık süreye uygun en küçük CI düzenini değerlendirsin:
- `flutter analyze`
- `flutter test`
- Varsa format kontrolü
- Migration/RLS testleri için uygun ayrı iş akışı

CI, kurulum yükü çok yüksekse MVP'yi geciktirmemelidir. Ancak kod birleştirilmeden önce en azından analiz ve temel testlerin çalıştırılması için ekip kuralı oluşturulmalıdır.

---

## 8. İçerik ve MVP kapsamı

### 8.1 MVP adayları

İlk çalışan sürüm için şu akışlar değerlendirilsin:

1. Kullanıcı kayıt/giriş ve profil
2. Gebelik referans bilgisini kaydetme
3. Gebelik haftası ve tahmini doğum tarihini görüntüleme
4. Kaynaklı haftalık gelişim içeriği
5. Seçilmiş sağlık ölçümünü ekleme, görüntüleme, düzenleme ve silme
6. Doktor randevusu ekleme
7. Randevu için soru/not hazırlama
8. Basit bir hazırlık/hastane çantası listesi
9. Güvenli kullanıcı verisi izolasyonu
10. Uçtan uca test edilmiş bir temel akış

Bu liste kesin MVP kararı değildir. Takvim, ekip becerileri ve mevcut Supabase şemasıyla doğrulanmalı. Her özelliğin yarım bir arayüz olarak değil, veri kaydetme ve tekrar görüntüleme dahil çalışan bir akış olarak tanımlanması gerekir.

### 8.2 İlk sürümde varsayılan olarak kapsam dışı adaylar

- Gerçek zamanlı konum paylaşımı
- Tek tuşla acil durum/otomatik acil servis bağlantısı
- Partner hesapları ve iki kullanıcı arasında veri paylaşımı
- AI tabanlı tıbbi soru-cevap veya kişisel sağlık önerileri
- Geniş uzman danışmanlığı sistemi
- Adım/uyku verilerini sağlık platformlarından otomatik alma
- Büyük ve sürekli güncellenen tarif/veri kütüphanesi
- Karmaşık bildirim orkestrasyonu
- Birden fazla platformda tam uyumluluk testleri (öncelik Android ise iOS/macOS/web aynı anda bitmiş sayılmamalıdır)

Bu özellikler daha sonra değerlendirilebilir. Kapsam dışı kalmaları başarısızlık değil, yedi haftalık projenin tamamlanabilir tutulmasıdır.

### 8.3 İçerik yönetimi kararı

Claude şu seçenekleri karşılaştırmalı:
- Yerel JSON/assets
- Supabase'de içerik tabloları
- Daha sonra geliştirilebilecek yönetim paneli

İlk sürümde ayrı bir yönetim paneli varsayılmamalıdır. İçeriklerin nasıl ekleneceği ve doğrulanacağı ekip içinde belirlenmelidir. İçerik kaynağı, gözden geçirme tarihi ve yayın durumu takip edilmelidir.

---

## 9. Bildirimler, haritalar ve diğer entegrasyonlar

### 9.1 Bildirim ayrımı

- **Yerel bildirim:** Belirli bir randevu zamanını aynı cihazda hatırlatmak için yeterli olabilir.
- **Push bildirimi:** Uzak bir sunucudan cihaza bildirim göndermek gerektiğinde FCM gibi bir servis gerekir.
- İkisi aynı problem değildir.

Önce gerçek kullanım senaryosu tanımlansın. Kullanıcı kendi telefonunda randevu hatırlatması istiyorsa ilk aşamada yerel bildirim daha basit olabilir. Uygulama kapalıyken veya başka cihazdan gelen sunucu olayına göre bildirim gerekiyorsa push değerlendirilir. İşletim sistemi izinleri, zamanlama kısıtları ve cihaz testleri araştırılmalıdır.

### 9.2 Google Maps ve konum

Yakındaki hastaneleri göstermek için Google Maps otomatik olarak zorunlu kabul edilmemelidir. Gereksinim, veri kaynağı, API maliyeti/anahtar kısıtlamaları, izinler ve kullanıcı konumu işlenmesi araştırılmalıdır. Harita olmadan hastane adresi/telefonu gösterme seçeneği de karşılaştırılabilir.

### 9.3 Grafikler, PDF ve Storage

Bu paketler ancak özellik MVP kapsamına alındığında seçilsin. Önce gereksinim yazılsın:
- Grafik hangi veriyi gösterecek ve hangi aralığı destekleyecek?
- PDF hangi alanları içerecek ve nasıl paylaşılacak?
- Dosya depolanacak mı, yoksa yalnızca cihazda mı üretilecek?
- Dosyaya erişim kimde olacak?

Paket seçimi bu sorulardan sonra yapılmalıdır.

---

## 10. Git, kod inceleme ve beş kişilik ekipte paralel çalışma

Görev dağılımı ayrıca proje kökünde bulunacaktır. Claude bu dosyayı okuyarak mimariyi ve modül sınırlarını görev sahipleriyle uyumlu hâle getirmelidir. Görev dağılımı bu belgede yeniden uydurulmamalıdır.

Önerilen ekip kuralları:
- Her özellik/modül için bir ana sorumlu belirlenir.
- Modülün ana sorumlusu, yalnızca UI değil, ilgili akışın tamamlanmasından sorumludur. Gerekirse ekip üyeleri katmanlarda destek verir.
- Herkes kendi değişikliklerini ayrı branch üzerinde geliştirir.
- Ana dala doğrudan ve gözden geçirilmemiş değişiklikler gönderilmez.
- Pull Request açıklamasında ne değiştiği, nasıl test edildiği ve bilinen eksikler yazılır.
- Aynı migration veya ortak dosyayı birden fazla kişi eşzamanlı değiştirmemelidir.
- Ortak modeller ve API sözleşmeleri erken belirlenmeli, değişiklikler ekipçe duyurulmalıdır.
- Haftalık demo için gerçek bir akış main branch üzerinde çalışmalıdır.
- “Bitti” tanımı: kod yazıldı değil; kod birleştirildi, analiz/testlerden geçti, ana akışta denendi ve bilinen sınırlamaları belgelendi.

Claude görev dağılımı belgesini görmeden kişilere yeni rol atamamalı. Mimari, sorumlulukların bir kişide yığılmasını veya diğer üyelerin yalnızca dar bir teknik alanda kalmasını önlemeye yardımcı olmalıdır.

---

## 11. Önerilen karar kayıtları (ADR)

Her ADR şu yapıyı kullanabilir:

- Başlık ve numara
- Durum: Öneri / Kabul edildi / Reddedildi / Geçersiz
- Tarih
- Bağlam ve sorun
- Karar
- Değerlendirilen alternatifler
- Kararın gerekçesi
- Sonuçlar ve riskler
- Test/uygulama etkisi
- Kaynaklar
- Hangi koşulda yeniden değerlendirileceği

İlk turda şu kararlar ele alınmalı:

1. Backend yaklaşımı: Flutter + Supabase mi, Node.js API mi?
2. Flutter mimarisi ve özellik sınırları
3. Durum yönetimi ve navigasyon
4. Veri erişimi ve modelleme yaklaşımı
5. Veri modeli ve sahiplik
6. RLS ve güvenlik testi yaklaşımı
7. Sağlık içeriğinin kaynağı ve saklanması
8. Yerel/push bildirim ayrımı
9. Test katmanları ve CI
10. MVP kapsamı ve kapsam dışı özellikler

Her konu için ayrı ADR yazmak zorunlu değil. Yakından ilişkili kararlar birleştirilebilir; fakat kararlar aranabilir ve anlaşılır olmalıdır.

---

## 12. Claude'un cevaplaması gereken açık sorular

Claude bunları mevcut kod ve kaynak araştırmasıyla mümkün olduğunca cevaplamalı; cevaplanamayanları açık soru olarak bırakmalıdır.

### Teknik
- Projede kurulu gerçek Flutter ve Dart sürümleri nedir?
- Mevcut paketlerin sürümleri uyumlu mu?
- Riverpod ve `go_router` gerçekten en uygun seçimler mi?
- Yerel yapılandırma ve testlerde Supabase başlatma nasıl yönetilmeli?
- Supabase istemcisinin kullanımı hangi katmanda sınırlandırılmalı?
- Supabase migration'ları GitHub'da nasıl sürümlenecek?
- Yerel geliştirme/test ortamı kurulmalı mı, en basit uygulanabilir yol nedir?

### Veri
- Mevcut Supabase tabloları neyi temsil ediyor?
- Hangi alanlar gereksiz veya eksik?
- Gebelik geçmişi ve tek aktif gebelik kuralı nasıl modellenmeli?
- Sağlık ölçümleri tek tablo mu ayrı tablolar mı olmalı?
- Tarih ve saat alanlarında hangi tipler ve zaman dilimi yaklaşımı kullanılmalı?
- Silme ve ilişkisel kayıt davranışları nedir?

### Güvenlik ve gizlilik
- Her tabloda RLS ve policy kapsamı nedir?
- Kullanıcılar arası erişim testleri nasıl otomatikleştirilecek?
- Gerçek sağlık verisi kullanılacak mı, yoksa demo verisi mi?
- Hesap silme, veri dışa aktarma ve dosya erişimi nasıl ele alınmalı?
- KVKK bakımından hangi konular teknik karar, hangileri hukuki değerlendirme gerektiriyor?

### Ürün ve içerik
- Yedi haftada gerçekçi MVP nedir?
- İçerikler yerel dosyada mı Supabase'de mi tutulmalı?
- Haftalık gebelik içeriği için hangi güvenilir kaynaklar kullanılabilir?
- Sağlık içerikleri kim tarafından gözden geçirilecek?
- Bildirim ve harita gerçekten MVP'ye gerekli mi?

### Ekip ve teslim
- Modüller ekip üyelerinin mevcut görev dağılımına uygun mu?
- Ortak dosya ve migration çakışmaları nasıl önlenecek?
- Her hafta hangi uçtan uca akış gösterilebilir?
- Minimum kabul kriterleri neler?

---

## 13. Nihai çıktı için kalite beklentisi

Claude'un araştırma sonucunda oluşturduğu dokümanlar:

- Mevcut gerçeklerle varsayımları açıkça ayırmalı.
- Her önemli karar için gerekçe sunmalı.
- Alternatifleri ve ödünleşimleri göstermeli.
- Güncel kaynakları bağlantılarıyla belirtmeli.
- Birbiriyle çelişen kararlar içermemeli.
- Yedi haftalık süreye uygun olmalı.
- Uygulanmayacak özellikleri açıkça kapsam dışı bırakmalı.
- Mevcut Supabase tablolarını görmeden değiştirmemeli.
- Kullanılmayan paketleri eklememeli.
- Henüz onaylanmamış kararları kesin karar gibi göstermemeli.
- Bu aşamada bütün uygulamayı kodlamaya başlamamalı.
- Görev dağılımı belgesini okuyup mimarinin paralel çalışmayı nasıl desteklediğini değerlendirmeli.
- En sonda kısa bir “karar özeti” ve “açık kalan sorular” bölümü sunmalı.

**Bu araştırmanın başarı ölçütü doküman sayısı değil:** Ekip üyelerinin hangi yaklaşımı neden kullanacağını anlayabilmesi, kritik risklerin önceden görünür olması ve uygulamaya geçerken birbirini bozan kararlar verilmemesidir.

---

## 14. Önerilen başlangıç kararı özeti

Aşağıdakiler Claude tarafından doğrulanacak başlangıç varsayımlarıdır:

| Konu | Başlangıç önerisi | Durum |
|---|---|---|
| Mobil | Flutter + Dart | Mevcut seçim, koru |
| Auth | Supabase Auth | Mevcut tasarım, doğrula |
| Veri tabanı | Supabase PostgreSQL | Mevcut seçim, koru |
| API | Şimdilik ayrı Node.js API yok | Araştır ve gerekçelendir |
| Erişim güvenliği | RLS + testler | Zorunlu tasarım konusu |
| Mimari | Özellik bazlı, hafif katmanlı | Öneri |
| State management | Riverpod adayı | Araştır ve doğrula |
| Navigation | `go_router` adayı | Araştır ve doğrula |
| Test | Unit + widget + kritik entegrasyon + RLS | Öneri |
| İçerik | Kaynaklı, gözden geçirme tarihi olan içerik | Ürün/güven gereksinimi |
| Bildirim | Önce yerel bildirim ihtiyacını değerlendir | Açık karar |
| Harita | Gereksinim doğrulanırsa ekle | Açık karar |
| PDF raporu | MVP kapsamına göre değerlendir | Açık karar |
| AI sağlık önerileri | MVP dışında | Varsayılan kapsam dışı |
| Çoklu gebelik geçmişi | Veri modelinde desteklemeyi değerlendir | Açık karar |
| CI | `flutter analyze` + `flutter test` ile başlayıp genişlet | Öneri |

Bu tablo, kararların tamamlandığı anlamına gelmez. Claude araştırma ve mevcut proje incelemesinden sonra her satırı gerekçesiyle **kabul**, **değiştir** veya **açık bırak** olarak işaretlemelidir.

## 15. Mevcut Projeyi İnceleme Zorunluluğu

Araştırmaya başlamadan önce mevcut projeyi incele. Henüz kod yazma, paket ekleme, veritabanı değiştirme veya mimariyi yeniden düzenleme.

Bu proje sıfırdan oluşturulacak boş bir proje değildir. Flutter başlangıç uygulaması hazırlanmış, Supabase bağlantısı yapılmış ve veritabanında tablolar oluşturulmuştur. Bu nedenle önce mevcut durum anlaşılmalı, sonra eksikler belirlenmelidir.

### 15.1. İncelenecek dosyalar

En az aşağıdaki dosya ve dizinleri kontrol et. Bir dosya mevcut değilse bunu açıkça belirt.

- `README.md`
- `pubspec.yaml`
- `pubspec.lock`
- `analysis_options.yaml`
- `lib/main.dart`
- `lib/` altındaki bütün mevcut dosyalar
- `test/` ve varsa `integration_test/`
- `.github/workflows/` altındaki CI yapılandırmaları
- `.gitignore`
- Android yapılandırmaları ve uygulama izinleri
- Supabase yapılandırma dosyaları, migrations, seed dosyaları ve veritabanı şeması
- Mevcut RLS politikaları ve varsa veritabanı fonksiyonları, trigger'lar, indeksler
- Proje kökünde bulunan görev dağılımı belgesi
- Proje kökünde bulunan diğer teknik dokümanlar

Dosyaların bulunmaması durumunda varmış gibi davranma. Mevcut olmayan dosyalara ilişkin önerileri mevcut yapıdan ayrı şekilde sun.

### 15.2. Mevcut Flutter uygulaması

Başlangıç uygulamasında `main.dart` içerisinde Supabase başlatılıyor ve temel alt navigasyon yapısı bulunuyor. Ekranlarda örnek kullanıcı adı, hamilelik haftası ve su tüketimi gibi sabit değerler yer alabiliyor.

Şunları belirle:

1. Hangi kodlar gerçek işlev, hangileri geçici örnek veridir?
2. Supabase bağlantısı hangi yöntemle başlatılıyor?
3. Eksik ortam değişkenleri uygulama açılışında nasıl ele alınıyor?
4. Uygulamanın mevcut başlangıç akışı nedir?
5. Hangi kodlar korunmalı, hangileri ayrıştırılmalı veya yeniden düzenlenmeli?
6. Mevcut SDK ve paket sürümleri, önerilen mimariyle uyumlu mu?
7. Mevcut kodda test edilebilirliği veya güvenliği etkileyen sorunlar var mı?

Özellikle `main.dart` dosyasının büyüyerek tüm ekranları, veri erişimini ve iş kurallarını barındırmasını önleyecek bir yapı öner. Bununla birlikte, her küçük widget için gereksiz soyutlama veya aşırı katman oluşturma.

### 15.3. Supabase mevcut durumunun korunması

Supabase tabloları daha önce oluşturulmuştur. Mevcut şemayı incelemeden yeni tablolar oluşturmaya, mevcut tabloları silmeye veya alan adlarını değiştirmeye karar verme.

Her mevcut tablo için şunları değerlendir:

- Amacı ve ilgili uygulama özelliği
- Birincil anahtarı ve yabancı anahtarları
- Alan türleri, `NULL` kuralları ve varsayılan değerler
- Benzersizlik ve kontrol kısıtları
- İndeksler
- İlişkiler ve silme davranışları
- RLS etkinliği ve mevcut politikalar
- Uygulamanın gereksinimleriyle uyumu
- Eksik veya gereksiz alanlar
- Veri tutarlılığı ve güvenlik riskleri

Mevcut şema ile önerilen şema arasındaki farkları ayrı bir tabloda göster. Her değişiklik için gerekçe ve olası geçiş riski belirt.

**Önemli:** Mevcut veritabanına uygulanacak SQL değişikliklerini araştırma aşamasında çalıştırma. Önce önerileri ve migration taslağını belgele.

---

## 16. Veri Modelinin Ayrıntılı Araştırılması

Veri modelini yalnızca ekranlarda görünen alanlara göre tasarlama. İlişkileri, veri sahipliğini, geçmiş kayıtları, silme davranışını ve gelecekteki özelliklerin mevcut modeli nasıl etkileyeceğini de değerlendir.

Aşağıdaki yapılar başlangıçta değerlendirilecek adaylardır. Mevcut Supabase şeması incelenmeden bunların aynen oluşturulması gerektiği varsayılmamalıdır.

### 16.1. Kullanıcı profili

Aday tablo: `profiles`

Değerlendirilecek alanlar:

- `id`: Supabase Auth kullanıcısıyla ilişkili kimlik
- Kullanıcıya ait gerekli profil bilgileri
- Oluşturulma ve güncellenme zamanları
- İsteğe bağlı profil alanlarının `NULL` davranışı

Karar verilmesi gerekenler:

- Profil kaydı kayıt olma sırasında mı, ilk girişte mi oluşturulacak?
- Profil oluşturma işlemi başarısız olursa ne olacak?
- Auth kullanıcısı silindiğinde profil kaydı nasıl ele alınacak?
- Kullanıcı adı, görünen ad ve e-posta hangi kaynaktan alınacak?
- Auth verisi ile profil tablosundaki veriler arasında tutarsızlık nasıl önlenecek?

Parola, erişim token'ı veya gereksiz hassas Auth verilerini profil tablosunda tekrar saklama.

### 16.2. Hamilelik kaydı

Aday tablo: `pregnancies`

Değerlendirilecek kavramlar:

- Kaydı oluşturan kullanıcı
- Son adet tarihi biliniyorsa bu tarih
- Doktor tarafından belirlenmiş tahmini doğum tarihi
- Hamilelik kaydının durumu
- Gerekli oluşturulma ve güncellenme bilgileri

Tarih alanlarının anlamlarını birbirinden ayır. Son adet tarihinden hesaplanan tahmini doğum tarihi ile doktor tarafından belirlenen tarih her zaman aynı kabul edilmemelidir.

Araştırılacak sorular:

1. Uygulama gebelik haftasını hangi referans tarihinden hesaplayacak?
2. Son adet tarihi bilinmiyorsa kullanıcı hangi yöntemi kullanabilecek?
3. Doktor tarafından belirlenen doğum tarihi varsa hesaplama nasıl davranacak?
4. Haftalar ve günler nasıl gösterilecek?
5. Tarih hesaplamalarında saat dilimi ve gün değişimi sorunları nasıl önlenecek?
6. Kullanıcının birden fazla hamilelik kaydı olmasına izin verilecek mi?
7. Aynı anda yalnızca bir aktif hamilelik kaydı olması gerekiyorsa bu kural nerede uygulanacak?
8. Hamilelik tamamlandığında eski kayıtlar korunacak mı?
9. Bir hamilelik kaydı silinirse sağlık ölçümleri ve randevularına ne olacak?

Gebelik haftasını her yerde bağımsız bir veri alanı olarak saklamak yerine, mümkün olduğunca belirlenmiş referans tarihlerinden hesaplama seçeneğini değerlendir. Hesaplanan değerin farklı ekranlarda tutarlı kalmasını sağla.

Hamilelik hesaplamalarının tıbbi doğruluğu ve istisnaları için güvenilir kaynakları incele. Uygulamanın hesaplamalarını doktor değerlendirmesinin yerine geçen bir tıbbi karar mekanizması olarak sunma.

### 16.3. Sağlık ölçümleri

Aday yapı: `health_measurements` veya ihtiyaca göre ayrı tablolar.

Değerlendirilecek ölçümler:

- Kilo
- Tansiyon
- Nabız
- Kan şekeri
- Gerekiyorsa diğer basit kullanıcı kayıtları

Tek bir genel tablo ile ayrı ölçüm tablolarının artılarını ve eksilerini karşılaştır.

Tek bir tabloda birden fazla ölçüm türü tutulacaksa bir kaydın hangi türe ait olduğu, hangi değerlerin geçerli olduğu ve hangi birimlerin kullanılacağı açık olmalıdır. Farklı ölçüm türlerini anlamsız biçimde aynı sayısal alana koyma.

Örneğin:

- Tansiyon sistolik ve diyastolik değerler içerir.
- Nabız için ölçüm birimi ve değer aralığı tanımlanmalıdır.
- Kilo için birim tutarlılığı korunmalıdır.
- Kan şekeri için ölçüm birimi ve ölçüm bağlamı açık olmalıdır.

Her kayıt için kullanıcı sahipliği, ölçüm zamanı ve oluşturulma zamanı değerlendirilsin. Kullanıcının daha önce girdiği ölçümleri sonradan düzenlemesine izin verilecekse güncelleme davranışı tanımlansın.

Ölçüm değerlerine ilişkin doğrulamalar belirlenirken klinik karar kuralları uydurma. Veri girişini doğrulamak ile kullanıcının sağlık durumunu yorumlamak birbirinden ayrılmalıdır.

### 16.4. Doktor randevuları ve görüşmeye hazırlık

Aday yapılar:

- `appointments`
- `appointment_notes` veya randevuyla ilişkili not alanları
- `appointment_questions` veya randevuya bağlı soru kayıtları

Önce ayrı tablolara gerçekten ihtiyaç olup olmadığını değerlendir. Küçük bir MVP için bir randevuya ait notları ve soruları tek bir ilişkili kayıtta tutmak yeterliyse gereksiz tablo oluşturma.

Şu davranışları tanımla:

- Randevu tarihi ve saati
- İsteğe bağlı doktor veya kurum adı
- Kullanıcının hazırladığı sorular
- Randevu öncesi notlar
- Randevunun tamamlanma veya iptal durumu
- Geçmiş randevuların korunması
- Hatırlatmaların hangi katmanda yönetileceği

Randevu soruları ve notları sağlıkla ilgili hassas bilgiler içerebilir. Bu nedenle diğer kullanıcıların bu verilere erişememesi zorunludur.

### 16.5. Haftalık içerik

Aday yapı: `content_articles` veya yerel JSON dosyaları.

İçerik için aşağıdaki iki yaklaşımı karşılaştır:

**Yerel içerik:**
- İçerikler uygulama paketine dahil edilir.
- İnternet bağlantısı olmadan gösterilebilir.
- İçerik güncellemek için yeni uygulama sürümü gerekebilir.

**Supabase üzerinden içerik:**
- İçerik uzaktan güncellenebilir.
- Yayınlama ve sürüm yönetimi yapılabilir.
- Ağ hataları, erişim politikaları ve içerik yönetimi ek iş oluşturur.

İçeriklerin sayısı, güncellenme sıklığı, ekipte içerik yönetimi yapacak kişi bulunup bulunmadığı ve yedi haftalık süre üzerinden karar ver.

İçerik kayıtlarında ihtiyaç duyulabilecek bilgiler:

- Başlık ve metin
- İlgili gebelik haftası veya haftalık aralık
- Kaynak adı ve kaynak bağlantısı
- İçeriğin gözden geçirildiği tarih
- Yayın durumu
- Gerekiyorsa dil bilgisi ve içerik sürümü

Kaynağı belirtilmeyen sağlık içeriğini doğrulanmış bilgi olarak yayımlama. İçerik kaynağı ile uygulamanın kendi açıklamalarını birbirinden ayır.

### 16.6. Kontrol listeleri

Hastane çantası, doğum hazırlığı veya genel görev listeleri için iki yaklaşımı karşılaştır:

- Sabit listeyi yerel olarak tutmak ve kullanıcının işaretlemelerini ayrıca saklamak
- Liste maddelerini ve kullanıcıya özel tamamlanma durumlarını veritabanında tutmak

Kullanıcıya özel tamamlanma durumlarının başka kullanıcılar tarafından görülmemesi gerekir. Liste şablonları ile kullanıcıların tamamladığı maddeleri birbirinden ayırmanın gerekli olup olmadığını değerlendir.

### 16.7. İsteğe bağlı kayıtlar

Aşağıdaki özellikler README'de yer alsa bile hepsini otomatik olarak MVP veri modeline ekleme:

- Su tüketimi
- Uyku
- Adım veya yürüyüş kaydı
- Belirti ve ağrı günlüğü
- Kasılma günlüğü
- Fotoğraf ve anı arşivi
- Bebek isimleri
- Partnerle görev paylaşımı
- Acil durum kişileri
- Bildirim tercihleri

Her biri için şu kararı ver:

1. MVP'de gerekli mi?
2. Mevcut tablolarla karşılanabilir mi?
3. Yeni tablo veya entegrasyon gerektiriyor mu?
4. Hassas veri veya ek izin gerektiriyor mu?
5. Yedi haftalık sürede test edilmesi gerçekçi mi?

Bir özelliğin README'de yazıyor olması, ilk sürümde uygulanmasının zorunlu olduğu anlamına gelmez.

---

## 17. Veri Bütünlüğü ve İş Kuralları

Her veri modeli kararı için yalnızca tablo ve alan adlarını değil, kuralları da belgele.

İncelenecek konular:

- Birincil ve yabancı anahtarlar
- `NOT NULL`, `UNIQUE`, `CHECK` gibi kısıtlar
- Uygun indeksler
- İlişkili kayıtların silinme davranışları
- Tekrarlanan kayıtların engellenmesi
- Tarih ve saat alanlarının tutarlı kullanılması
- Eş zamanlı güncellemelerde veri kaybının önlenmesi
- Veritabanı ile Flutter tarafındaki doğrulamanın sorumlulukları
- İşlem başarısız olduğunda kısmi kayıt oluşması ihtimali
- Kullanıcı hesabının kapatılması ve verilerin ele alınması

Bir kuralın yalnızca Flutter arayüzünde kontrol edilmesinin yeterli olup olmadığını değerlendir. Veri bütünlüğü ve güvenlik açısından kritik kuralların sunucu tarafında da korunması gerekebilir.

Gereksiz yere karmaşık trigger veya veritabanı fonksiyonları oluşturma. Ancak uygulama tarafından atlanması durumunda veri bütünlüğünü bozacak kuralların yalnızca istemciye bırakılmasını da kabul etme.

---

## 18. Güvenlik ve RLS Araştırması

Yanıbaşı, hamilelik bilgileri ve kişisel sağlık kayıtları işleyebileceği için güvenlik mimarisi temel bir gereksinimdir. RLS yalnızca proje sonunda kontrol edilecek bir ayrıntı değil, veri modelinin başlangıçtan itibaren parçasıdır.

### 18.1. Kimlik doğrulama

Şunları araştır:

- Supabase Auth ile kayıt ve giriş akışları
- E-posta doğrulamasının gerekip gerekmediği
- Oturumun güvenli biçimde saklanması
- Oturum süresinin dolması ve yeniden giriş
- Çıkış yapıldığında kullanıcıya ait geçici verilerin temizlenmesi
- Şifre sıfırlama akışı
- Kimlik doğrulama hatalarının kullanıcıya gösterilmesi
- Auth kullanıcısı ile `profiles` kaydının tutarlılığı

### 18.2. RLS politikaları

Kullanıcıya özel her tablo için aşağıdaki işlemleri ayrı ayrı değerlendir:

- `SELECT`
- `INSERT`
- `UPDATE`
- `DELETE`

Sadece kayıtları görüntülemeyi değil, kayıt ekleme, düzenleme ve silme işlemlerini de test et.

Özellikle `UPDATE` işlemlerinde kullanıcının bir kaydı başka kullanıcıya ait hale getirmesini önleyecek kontrolleri değerlendir. Yeni kayıt eklerken `user_id` değerinin doğruluğu da güvenlik politikasının parçası olmalıdır.

Her tablo için aşağıdaki soruların yanıtını belgele:

1. Verinin sahibi kim?
2. Kullanıcı hangi kayıtları okuyabilir?
3. Hangi kayıtları ekleyebilir?
4. Hangi kayıtları güncelleyebilir?
5. Hangi kayıtları silebilir?
6. İlişkili tablolarda yetkisiz erişim nasıl önlenir?
7. Anonim veya kimliği doğrulanmamış istekler nasıl ele alınır?

RLS'nin etkin olması tek başına yeterli değildir. Politikaların gerçek kullanıcı rolleri ve gerçek sorgularla test edilmesi gerekir.

### 18.3. İki kullanıcıyla izolasyon testi

En az iki ayrı test kullanıcısı oluşturulduğunu varsayarak test senaryoları hazırla.

- Kullanıcı A kendi profilini görebilir.
- Kullanıcı B, A'nın özel sağlık kayıtlarını göremez.
- Kullanıcı B, A'nın randevularını veya notlarını okuyamaz.
- Kullanıcı B, A'nın kayıtlarını güncelleyemez veya silemez.
- B, A'ya ait bir kaydın kimliğini bilse bile kayda erişemez.
- B, kendi kaydını oluştururken başka bir kullanıcının kimliğini sahip olarak atayamaz.
- Yetkisiz kullanıcının veri erişimi reddedilir.
- İlişkili tablolar üzerinden dolaylı erişim de engellenir.

Testlerin sonucu yalnızca arayüzde hata görülmesine göre değerlendirilmemelidir. Veritabanının gerçekten erişimi engellediği doğrulanmalıdır.

### 18.4. Anahtarlar ve yapılandırma

Supabase publishable key'in istemci uygulamasında kullanılabilen bir anahtar türü olduğunu, ancak bunun veritabanı güvenliğini tek başına sağlamadığını belgele.

`service_role` veya ayrıcalıklı gizli anahtarlar Flutter uygulamasına gömülmemelidir.

`--dart-define` ile verilen değerlerin istemci uygulamasında gizli kalacağı varsayılmamalıdır. İstemcide kullanılacak yapılandırma ile sunucu tarafında saklanması gereken sırları ayır.

### 18.5. Supabase Storage

Fotoğraf veya belge yükleme özelliği MVP'ye alınırsa Storage erişim politikaları ayrıca incelenmelidir.

- Dosyalar herkese açık mı, özel mi?
- Dosya yolu kullanıcı kimliğini güvenli biçimde ayırıyor mu?
- Yükleme, okuma ve silme izinleri nasıl kontrol ediliyor?
- Dosya boyutu ve türü için hangi sınırlar gerekiyor?
- Kullanıcı hesabı silinince dosyalar ne olacak?
- PDF raporları veya fotoğraflar yanlışlıkla herkese açık hale gelebilir mi?

Dosya yükleme MVP'de yoksa sırf ileride kullanılabilir diye Storage mimarisini şimdi gereksiz yere genişletme.

### 18.6. Kişisel veriler ve KVKK

Kişisel verilerin işlenmesiyle ilgili Türkiye'deki güncel mevzuatı ve resmi kaynakları araştır. Sağlık verilerinin hassas niteliğini özellikle değerlendir.

Hukuki bir uygunluk garantisi verme. Teknik önlemler ile hukuki yükümlülükleri birbirinden ayır. Gerektiğinde uzman değerlendirmesi gerektiren konuları açıkça belirt.

Araştırılacak başlıklar:

- Veri minimizasyonu
- Kullanıcıya hangi verilerin neden toplandığının açıklanması
- Gerekli aydınlatma ve hukuki dayanakların değerlendirilmesi
- Veri saklama ve silme yaklaşımı
- Hesap kapatma akışı
- Verilerin dışa aktarılması gereksinimi
- Test ortamında gerçek kişisel sağlık verisi kullanılmaması
- Üçüncü taraf servislerle veri paylaşımı
- Analitik ve hata izleme araçlarının kişisel veri riski

---

## 19. Flutter Uygulama Mimarisi ve Paket Seçimleri

Paketleri popüler oldukları için değil, projeye gerçekten katkı sağladıkları için seç.

### 19.1. Katmanlar ve sorumluluklar

Aşağıdaki sorumlulukların nerede bulunacağını belirle:

- Ekranlar ve widget'lar
- UI durum yönetimi
- İş kuralları
- Supabase sorguları ve veri erişimi
- Veri modelleri
- Form doğrulama
- Tarih ve gebelik hesaplamaları
- Hata yönetimi
- Yapılandırma
- Bildirimler ve diğer platform entegrasyonları

Basit özellikler için her katmanı ayrı sınıfa bölmek zorunlu değildir. Ancak ekranların doğrudan her türlü Supabase sorgusunu ve iş kuralını üstlenmesi de sürdürülebilir olmayabilir.

Önerilen dizin yapısını gerçek MVP kapsamına göre hazırla. Örnek bir yaklaşım:

- `lib/app/`
- `lib/core/`
- `lib/features/auth/`
- `lib/features/pregnancy/`
- `lib/features/health_tracking/`
- `lib/features/appointments/`
- `lib/features/content/`
- `lib/features/profile/`

Bu yalnızca başlangıç önerisidir. Gerçek özellikler ve ekip kapasitesi üzerinden düzenle.

### 19.2. Durum yönetimi

Riverpod, BLoC ve daha basit Flutter çözümlerini karşılaştır.

Karşılaştırma ölçütleri:

- Ekip üyelerinin öğrenme maliyeti
- Asenkron Supabase işlemlerinin yönetimi
- Test edilebilirlik
- Hata, yüklenme ve boş durumların ele alınması
- Ekranlar arasında paylaşılan durum
- Yedi haftalık geliştirme süresine uygunluk
- Gereksiz soyutlama riski

Sonuçta tek bir varsayılan öneri sun. Seçilen yaklaşımın neden diğer seçeneklerden daha uygun olduğunu açıkla.

### 19.3. Yönlendirme

Flutter'ın temel navigasyon yapısı ile `go_router` gibi çözümleri karşılaştır.

Aşağıdakileri dikkate al:

- Giriş ve kayıt ekranları
- Giriş yapmış kullanıcının ana ekranı
- Oturum süresi dolduğunda davranış
- Alt navigasyon
- Geri tuşu
- Derin bağlantılar gerekiyorsa bunların maliyeti
- Test edilebilirlik

MVP için gerekli olmayan karmaşık yönlendirme özelliklerini ekleme.

### 19.4. Veri modelleri ve JSON

Supabase yanıtlarının Flutter tarafında nasıl temsil edileceğini belirle.

Şunları karşılaştır:

- Elle yazılmış modeller
- `fromJson` / `toJson` yöntemleri
- Gerekirse kod üretimi kullanan modeller

Bir yaklaşım seçerken bakım maliyetini, tip güvenliğini, hata ihtimalini ve mevcut proje boyutunu değerlendir.

Tüm projeye otomatik kod üretimi eklemek zorunlu değildir. Ancak aynı dönüşüm kodunun tekrar tekrar yazılmasından kaynaklanabilecek sorunları incele.

### 19.5. Formlar ve doğrulama

Kayıt, giriş, hamilelik bilgileri, ölçüm ve randevu formları için ortak yaklaşım belirle.

- Zorunlu alanlar
- Geçersiz tarih veya sayı
- Uygun olmayan veri türü
- Sunucudan dönen hata
- Çift tıklama ve tekrarlanan kayıt
- Kaydetme sırasında yüklenme durumu
- Başarılı kayıt sonrasında ekranın davranışı

İstemci doğrulaması ile veritabanı kısıtlarının görevlerini ayır.

### 19.6. Hata yönetimi

Ağ hatası, yetkisiz erişim, doğrulama hatası ve beklenmeyen uygulama hataları için ortak yaklaşım belirle.

Kullanıcıya teknik ayrıntılar veya hassas veriler gösterme. Hataları tamamen yutmak da kabul edilmemelidir.

Geliştirme sırasında hata ayıklamaya yardımcı olacak, üretim ortamında hassas veri sızdırmayacak bir yöntem öner.

---

## 20. Bildirimler, Haritalar ve Diğer Entegrasyonlar

README'de belirtilen her entegrasyonu ilk sürüme eklemek zorunlu değildir.

### 20.1. Yerel bildirimler ve push bildirimleri

Bu iki yaklaşımın farkını araştır:

- Yerel bildirimler: belirli bir cihazda planlanan bildirimler
- Push bildirimleri: sunucu veya harici bir servis tarafından cihaza iletilen bildirimler

Randevu hatırlatması gibi bir ihtiyaç için hangisinin yeterli olacağını değerlendir. Kullanıcı izinleri, cihaz kısıtlamaları, zamanlama, internet bağlantısı ve test maliyetini dikkate al.

Firebase Cloud Messaging yalnızca gerçekten sunucu kaynaklı push bildirimi gerekiyorsa ve MVP kapsamı bunu karşılıyorsa seçilsin.

### 20.2. Google Maps ve konum

Yakındaki hastaneler, canlı konum paylaşımı ve acil yardım özelliklerinin maliyetini ayrı ayrı değerlendir.

- Konum izni gereksinimleri
- API anahtarı ve servis yapılandırması
- Konumun hassas veri niteliği
- Arka planda konum takibinin ek zorlukları
- Harita servislerinin maliyeti ve kısıtları
- Gerçek zamanlı paylaşımın güvenlik riski
- Kullanıcı izni ve açık kullanıcı kontrolü

Yalnızca yakın hastaneleri listelemek ile partnerle canlı konum paylaşmak aynı kapsamda değerlendirilmemelidir.

Yedi haftalık bir öğrenci projesinde canlı konum paylaşımını varsayılan olarak MVP'ye dahil etme. Gerekçeli bir gereksinim ortaya çıkarsa ayrı karar olarak incele.

### 20.3. PDF raporu

Kullanıcının seçtiği sağlık kayıtlarını PDF olarak dışa aktarma özelliğinin değerini ve maliyetini değerlendir.

Şunları araştır:

- PDF oluşturmanın cihazda mı, sunucuda mı yapılacağı
- Türkçe karakter desteği
- Tarih ve ölçüm birimlerinin doğru gösterilmesi
- Dosyanın güvenli saklanması ve paylaşılması
- PDF içeriğinde hangi verilerin yer alacağı
- Veri bulunmadığında raporun davranışı

Bu özelliği ancak çekirdek akışlar çalıştıktan sonra ele alınabilecek bir aday olarak değerlendir.

---

## 21. Test Stratejisi

Test stratejisini kodlama başladıktan sonra düşünme. Hangi özelliklerin nasıl doğrulanacağı mimari kararlarla birlikte belirlenmelidir.

### 21.1. Birim testleri

Özellikle aşağıdaki mantıklar için birim testleri öner:

- Gebelik haftası ve gün hesabı
- Tahmini doğum tarihi hesaplamaları
- Tarih sınırları ve eksik tarih bilgisi
- Ölçüm formu doğrulamaları
- Randevu tarihi doğrulamaları
- Kullanıcıya özel iş kuralları
- Veri modeli dönüşümleri

Hesaplamaları widget'ların içine gömerek test edilmelerini zorlaştırma.

### 21.2. Widget testleri

Öncelikli ekranlarda aşağıdakileri test et:

- İlk açılış
- Yüklenme durumu
- Veri yok durumu
- Başarılı veri yükleme
- Ağ veya sunucu hatası
- Form doğrulaması
- Kaydetme sırasında tekrarlanan işlem
- Navigasyon ve geri dönüş
- Oturumun sona ermesi

Her görsel ayrıntı için test yazmak zorunlu değildir. Öncelik, kullanıcı akışını ve veri doğruluğunu etkileyen davranışlardadır.

### 21.3. Entegrasyon testleri

Gerçekçi bir kullanıcı akışını baştan sona test et:

1. Kullanıcı kayıt olur veya giriş yapar.
2. Hamilelik bilgilerini kaydeder.
3. Uygulama ilgili hafta ve tarih bilgilerini gösterir.
4. Kullanıcı bir sağlık ölçümü ekler.
5. Kullanıcı randevu ve randevu sorusu kaydeder.
6. Uygulama kapatılıp yeniden açıldığında kayıtlar korunur.
7. Kullanıcı çıkış yapar.
8. Başka bir kullanıcıyla giriş yapıldığında önceki kullanıcıya ait özel kayıtlar gösterilmez.

Test altyapısının gerçek Supabase projesine yanlışlıkla veri yazmaması için test ortamını ayrı tut.

### 21.4. Veritabanı ve RLS testleri

RLS testleri yalnızca Flutter arayüzü üzerinden yürütülmemelidir. Uygun test kullanıcıları ve kontrollü isteklerle doğrudan veritabanı erişim kuralları da doğrulanmalıdır.

En azından:

- Yetkili okuma
- Yetkisiz okuma
- Yetkili ekleme
- Yetkisiz ekleme
- Yetkili güncelleme
- Sahipliği değiştirme girişimi
- Yetkisiz silme
- İlişkili tablo erişimi

senaryoları kapsanmalıdır.

### 21.5. Statik analiz ve otomatik kontroller

Proje için uygulanabilir bir kalite kontrol süreci öner:

- `flutter analyze`
- `flutter test`
- Gerekiyorsa entegrasyon testleri
- GitHub Actions ile temel otomatik kontroller
- Hata veren kontrollerin merge öncesinde ele alınması

CI kurulumu çok zaman alacaksa önce temel analiz ve birim testleri otomatikleştir. Süreçte başarısız testlerin nedenini gizlemek veya testleri atlamak kabul edilmemelidir.

### 21.6. Test verileri

Gerçek kişilerin sağlık bilgilerini test verisi olarak kullanma.

Sentetik test kullanıcıları ve örnek kayıtlar kullan. Test verilerinin temizlenmesi, tekrar oluşturulması ve geliştirme ortamından ayrılması için bir yöntem belirle.

---

## 22. İçerik ve Sağlık Bilgilerinin Güvenilirliği

Yanıbaşı bir sağlık kuruluşu veya doktor yerine geçmeyecek bir destek uygulamasıdır. Kullanıcıya bilgilendirme, takip ve hazırlık araçları sunması hedeflenmelidir.

### 22.1. İçerik kaynakları

Hamilelik haftaları, beslenme, fiziksel aktivite, belirtiler ve doğum hazırlığı gibi içerikler için güvenilir ve güncel kaynakları araştır.

Öncelik verilebilecek kaynak türleri:

- Resmî sağlık kurumları
- Uluslararası sağlık kuruluşları
- Alanında güvenilir klinik rehberler
- Güncel ve açıkça kaynak gösterilmiş sağlık yayınları

Her içeriğin hangi kaynağa dayandığı, ne zaman gözden geçirildiği ve kim tarafından kontrol edildiği belirlenmelidir.

### 22.2. İçerik sınırları

Aşağıdaki özellikleri birbirinden ayır:

- Genel bilgilendirme
- Kullanıcının kendi kayıtlarını tutması
- Hatırlatmalar
- Doktora sorulacak soruların hazırlanması
- Tanı koyma veya tedavi önerme

İlk dört başlık uygun sınırlar içinde değerlendirilebilir. Otomatik tanı koyan, tıbbi risk hesaplayan veya doktor önerisinin yerine geçen bir AI özelliği varsayılan olarak MVP dışında kalmalıdır.

### 22.3. Acil durum metinleri

Acil durumla ilgili içerikler geliştirilecekse metinler güncel ve güvenilir kaynaklara dayanmalı, kullanıcıyı uygun profesyonel yardıma yönlendirmelidir.

Uygulamanın kendisini acil sağlık hizmeti gibi göstermesine veya gerçek zamanlı yardımın kesin olarak ulaşacağını ima etmesine izin verme.

---

## 23. MVP Kapsamını Sabitleme

README'deki tüm özellikleri yedi haftada bitirmeye çalışmak yerine, çalışan ve test edilebilen bir çekirdek ürün oluştur.

Başlangıçta değerlendirilecek MVP adayı:

1. Kullanıcı kayıt ve giriş akışı
2. Kullanıcı profilinin temel alanları
3. Hamilelik bilgilerinin kaydedilmesi
4. Gebelik haftası ve tarih bilgilerinin tutarlı hesaplanması
5. Kaynağı belli haftalık hamilelik içerikleri
6. Seçilen sağlık ölçümlerinin eklenmesi, görüntülenmesi ve düzenlenmesi
7. Doktor randevusu oluşturma
8. Randevuya hazırlanmak için soru ve not ekleme
9. Basit bir kontrol listesi
10. Kullanıcı verilerinin RLS ile korunması
11. Temel hata, yüklenme ve boş durumları
12. Çekirdek kullanıcı akışının test edilmesi

Bu liste kesin görev listesi değildir. Claude, mevcut şema ve arayüzü inceledikten sonra özellikleri `MVP`, `sonraki sürüm` ve `kapsam dışı` olarak sınıflandırmalıdır.

### 23.1. İlk sürüm için varsayılan olarak ertelenecekler

Aşağıdaki özelliklerin maliyetini ve gerekliliğini ayrıca değerlendir:

- Canlı konum paylaşımı
- Partner hesabı ve ortak veri yönetimi
- Karmaşık push bildirim sistemi
- AI tabanlı sağlık danışmanlığı
- Uzmanlarla soru-cevap sistemi
- Büyük tarif ve beslenme kütüphanesi
- Sağlık platformlarıyla entegrasyon
- Gelişmiş analiz ve grafikler
- Fotoğraf arşivi ve kapsamlı medya yönetimi
- PDF raporu

Bu özelliklerin tamamı kalıcı olarak reddedilmiş değildir. Yalnızca çekirdek akışların tamamlanması önceliklidir.

### 23.2. Önceliklendirme yöntemi

Her özellik için şu ölçütleri kullan:

- Kullanıcıya sağladığı değer
- Projenin ana amacına katkısı
- Uygulama ve test maliyeti
- Güvenlik ve gizlilik etkisi
- Harici servislere bağımlılık
- Yedi haftalık süreye etkisi
- Diğer özelliklere bağımlılığı

Önceliklendirmede yalnızca geliştirme süresini değil, test etme ve hata düzeltme süresini de hesaba kat.

---

## 24. Yedi Haftalık Geliştirme Gerçekliği

Mimari, ekip üyelerinin aynı anda çalışabilmesini sağlamalıdır. Bununla birlikte, bu belge henüz görev dağılımını değiştirmek için kullanılmamalıdır. Ekip rolleri proje kökündeki ayrı görev dağılımı belgesinden okunmalıdır.

Araştırma sırasında şu konuları değerlendir:

- Ortak modellerin ve veri sözleşmelerinin ne zaman kesinleşmesi gerektiği
- Aynı dosyalarda çakışan değişikliklerin nasıl azaltılacağı
- Her özelliğin uçtan uca tamamlanmasının nasıl tanımlanacağı
- Entegrasyonun hangi aşamalarda yapılacağı
- Test verilerinin ve Supabase ortamlarının nasıl ayrılacağı
- UI tasarımı henüz kesinleşmemiş özelliklerin nasıl geliştirileceği
- Son haftanın hata düzeltme ve demo hazırlığına ayrılması

Tüm mimari kararların baştan kusursuz biçimde tahmin edilemeyeceğini kabul et. Ancak veri sahipliği, güvenlik, tarih hesaplamaları ve temel veri modeli gibi sonradan değişmesi pahalı olan konular öncelikle araştırılmalıdır.

---

## 25. Teknik Karar Kayıtları (ADR)

Önemli mimari kararlar yalnızca sohbet içinde kalmamalıdır. Nihai kararlar `docs/` altında kısa, bulunabilir ve gerekçeli belgeler halinde tutulmalıdır.

Önerilen yapı:

- `docs/architecture.md`
- `docs/data-model.md`
- `docs/security-and-privacy.md`
- `docs/testing-strategy.md`
- `docs/content-strategy.md`
- `docs/mvp-scope.md`
- `docs/open-questions.md`
- `docs/adr/`

ADR, önemli bir kararın neden alındığını ve alternatiflerin neden seçilmediğini kaydeder.

İlk aşamada şu ADR'leri değerlendirebilirsin:

- `ADR-001`: Genel mimari ve backend yaklaşımı
- `ADR-002`: Durum yönetimi ve navigasyon
- `ADR-003`: Veri erişimi ve veri modelleri
- `ADR-004`: Güvenlik ve RLS yaklaşımı
- `ADR-005`: Test stratejisi
- `ADR-006`: İçerik saklama ve kaynak yönetimi
- `ADR-007`: Bildirim ve harici servis kapsamı

Her ADR şu alanları içermelidir:

1. Başlık
2. Durum: `Proposed`, `Accepted`, `Rejected` veya `Superseded`
3. Tarih
4. Bağlam ve problem
5. Karar
6. Değerlendirilen alternatifler
7. Seçim gerekçesi
8. Avantajlar ve dezavantajlar
9. Güvenlik ve test etkileri
10. İlgili kaynaklar
11. Hangi durumda kararın yeniden değerlendirilmesi gerektiği

Her küçük teknik tercih için ADR oluşturma. Projeyi önemli ölçüde etkileyen kararları kaydet.

---

## 26. Araştırma Kalitesi ve Kaynak Kullanımı

Araştırma sırasında güncel kaynak kullan. Özellikle paketlerin API'leri, Flutter ve Dart sürümleri, Supabase özellikleri ve mevzuat zamanla değişebilir.

### 26.1. Kaynak önceliği

Öncelik sırası:

1. Resmî dokümantasyon
2. Resmî GitHub depoları ve sürüm notları
3. Güvenilir teknik rehberler
4. Konuyu açıklamak için gerektiğinde topluluk kaynakları

Resmî dokümantasyon yeterli olduğu durumlarda rastgele blog yazılarına dayanarak karar verme.

### 26.2. Her kaynak için

- Kaynak başlığı
- URL
- Erişim veya kontrol tarihi
- Hangi kararı desteklediği
- İlgili sınırlama veya uyarı

bilgilerini belirt.

Kaynakta yazmayan bir şeyi kaynağa atfetme. Araştırma sırasında erişilemeyen kaynakları incelenmiş gibi gösterme.

### 26.3. Araştırma ile görüşü ayır

Her önemli öneride aşağıdaki ayrımı koru:

- **Doğrulanmış bilgi:** Resmî dokümantasyon veya somut proje bulgusuyla desteklenen bilgi.
- **Öneri:** Projenin gereksinimlerine göre yapılan teknik değerlendirme.
- **Açık soru:** Ek bilgi olmadan kesinleştirilemeyen konu.
- **Risk:** Karar alınırsa ortaya çıkabilecek maliyet veya sorun.

Böylece güçlü bir teknik gerekçesi olmayan tercihler kesin karar gibi görünmez.

---

## 27. Karar Matrisi ve Karşılaştırma

Önemli alternatifleri karşılaştırırken yalnızca artı ve eksi listesi hazırlama. Projenin ihtiyaçlarına göre değerlendirme yap.

Örneğin mimari ve paket kararları için aşağıdaki ölçütler kullanılabilir:

| Ölçüt | Değerlendirme sorusu |
|---|---|
| Öğrenme maliyeti | Beş kişilik öğrenci ekibi ne kadar hızlı kullanabilir? |
| Uygulama süresi | Yedi haftalık takvimi nasıl etkiler? |
| Test edilebilirlik | Birim, widget ve entegrasyon testleri kolaylaşır mı? |
| Güvenlik | Veri erişimi ve kullanıcı izolasyonu nasıl etkilenir? |
| Bakım | Kod değiştiğinde kaç alanın güncellenmesi gerekir? |
| Karmaşıklık | Gereksiz paket, katman veya servis ekliyor mu? |
| Bağımlılık | Harici servis, lisans, internet veya platform bağımlılığı var mı? |
| Geri dönüş maliyeti | Yanlış karar verilirse değiştirmek ne kadar zor olur? |

İstenirse her ölçüt için 1-5 puan kullanılabilir. Ancak puanların nedenlerini yazmadan sayısal bir sıralama yapma.

Her karşılaştırmanın sonunda şu üç sonuçtan birini belirt:

- Önerilen seçenek
- Şimdilik karar verilemeyen konu
- MVP dışında bırakılması önerilen özellik

---

## 28. Araştırma Sonunda Beklenen Çıktılar

Araştırma tamamlandığında kod yazmak yerine aşağıdaki sonuçları üret.

### 28.1. Mevcut durum raporu

Mevcut Flutter yapısı, bağımlılıklar, testler, Supabase şeması, RLS politikaları ve mevcut eksikler belgelenmeli.

### 28.2. Nihai mimari önerisi

Şu konular açıkça belirlenmeli:

- Flutter uygulama yapısı
- Backend ve veri erişimi
- Supabase kullanım sınırları
- Durum yönetimi
- Navigasyon
- Veri modelleri
- Hata yönetimi
- Test yaklaşımı
- Ortam yapılandırması

### 28.3. Veri modeli

Mevcut ve önerilen şema karşılaştırılmalı. Her tablo için alanlar, ilişkiler, kısıtlar, sahiplik ve erişim kuralları açıklanmalı.

### 28.4. Güvenlik planı

Auth, RLS, kullanıcı izolasyonu, istemci anahtarları, veri silme ve hassas veri işleme yaklaşımı açıklanmalı.

### 28.5. MVP kapsamı

Özellikler `MVP`, `sonraki sürüm` ve `kapsam dışı` olarak sınıflandırılmalı. Sınıflandırma gerekçeleri yazılmalı.

### 28.6. Test planı

Hangi testlerin yazılacağı, hangi araçların kullanılacağı ve kritik kabul koşulları belirtilmeli.

### 28.7. Karar kayıtları

Önemli kararlar ADR biçiminde kaydedilmeli. Henüz kesinleşmeyen kararlar `Proposed` veya `Open` olarak kalmalı.

### 28.8. Açık sorular ve riskler

Araştırma sonucunda yanıtlanamayan sorular ve sonradan sorun çıkarabilecek noktalar listelenmeli. Her birine önem derecesi ve önerilen çözüm eklenmeli.

### 28.9. Son kontrol listesi

Araştırma sonunda şu soruların tamamı cevaplanabilmeli:

- Mevcut yapı anlaşıldı mı?
- Mevcut Supabase şeması gerçekten incelendi mi?
- Var olan tablolarla önerilen model karşılaştırıldı mı?
- Her özel veri tablosunun sahipliği ve RLS kuralları belirlendi mi?
- Gebelik tarihi hesaplamalarının kuralları tanımlandı mı?
- Sağlık içeriklerinin kaynak yaklaşımı belirlendi mi?
- Test edilecek kritik kullanıcı akışları seçildi mi?
- Yedi haftalık MVP kapsamı gerçekçi mi?
- Harici servislerin zorunlu olup olmadığı değerlendirildi mi?
- Henüz karar verilemeyen konular açıkça işaretlendi mi?
- Önemli kararlar kaynaklarla gerekçelendirildi mi?
- Görev dağılımı belgesi okundu mu ve mevcut sorumluluklar değiştirilmeden dikkate alındı mı?

Bu aşamanın tamamlanması, uygulamanın geliştirmeye hazır olduğu anlamına tek başına gelmez. Ancak geliştirme sırasında pahalıya mal olabilecek temel mimari belirsizlikleri azaltmış olmalıdır.