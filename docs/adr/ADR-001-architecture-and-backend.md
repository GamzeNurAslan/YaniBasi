# ADR-001: Genel mimari ve backend yaklaşımı

- **Durum:** Accepted (2026-10-18; ekip ilk toplantıda itiraz ederse güncellenir)
- **Tarih:** 2026-10-17
- **Brif karşılaştırması:** **Agree**. Brif §3.1–3.2 "somut gereksinim yoksa Flutter → Supabase" öneriyor. Sürüm sabitleme maddesi bu ADR'ye eklendi.

## Bağlam

- 5 kişilik bir ekip ve 7 hafta var. Backend teknolojisi zorunluluğu yok (brif §1.1; görev dağılımı §4: *"Node.js REST API, dersin gereksinimleri veya özel sunucu mantığı gerektiriyorsa kullanılacaktır"*).
- Mevcut kod `supabase_flutter` 2.18.3 ile Supabase'i doğrudan başlatıyor. Supabase projesi ve tabloları var, ancak incelenemedi (Q1).
- MVP özellikleri (profil, gebelik, ölçüm, randevu, soru, checklist) **kullanıcının kendi kayıtları** üzerinde CRUD işlemleridir. Kullanıcılar arası paylaşım, ödeme, harici API birleştirme veya zamanlanmış sunucu işi yoktur.

## Karar

1. **Flutter (Android öncelikli) → Supabase (Auth + PostgreSQL + RLS)**, istemciden doğrudan erişimle.
2. Ayrı bir **Node.js/REST API katmanı yok.**
3. Sunucu tarafı mantık gerektiğinde ilk seçenek **Supabase Edge Function** olur. Şu an yalnızca bir aday senaryo var: hesap silme (secret key gerektirir), o da sonraki sürümde.
4. İş kuralları iki yerde uygulanır: veri bütünlüğü ve güvenlik **PostgreSQL**'de (kısıt, FK, RLS); hesaplama ve gösterim kuralları **Dart domain** fonksiyonlarında.
5. Ekip tek bir Flutter sürümünde (**3.47.7 stable**, Q3 kararı) çalışır. `supabase_flutter` 2.x'te kalınır; 3.0.0-dev ön sürümlerine geçilmez.

## Alternatifler

| Seçenek | Artı | Eksi | Sonuç |
|---|---|---|---|
| **A. Flutter → Supabase** | Mevcut kod ve DB ile uyumlu; Auth hazır; RLS ile satır düzeyinde güvenlik; sunucu dağıtımı yok | Güvenlik tamamen RLS doğruluğuna bağlı; iş kuralı SQL ve Dart arasında bölünüyor | **Seçildi** |
| B. Flutter → Node.js REST API → Postgres | Merkezi iş kuralı; tanıdık REST | Ek dağıtım, barındırma, Auth/JWT doğrulama, API testleri, CORS, sürümleme; RLS yine önerilir; 7 haftada 1–2 kişilik iş yükü; MVP'de karşıladığı somut bir gereksinim yok | Reddedildi |
| C. Flutter → Supabase + her işlem için Edge Function | Mantık sunucuda | Basit CRUD için gereksiz gecikme ve kod; Deno/TypeScript öğrenme maliyeti | Yalnızca gerektiği yerde |
| D. Firebase (Firestore) | Olgun mobil SDK'lar | Mevcut Supabase çalışması kaybolur; ilişkisel model ve kısıtlar zayıf | Reddedildi |

## Gerekçe

- Supabase belgelerine göre publishable key istemcide bulunabilir; veri koruması Postgres RLS ile sağlanır. Bu, B seçeneğinin sağlayacağı yetkilendirmeyi veritabanında sağlar.
- B seçeneği ancak şu durumlarda gerekli olurdu: secret key gerektiren sık işlemler, birden çok veri kaynağını birleştirme, harici ücretli API anahtarlarını gizleme veya ders gereksinimi. MVP'de bunların hiçbiri yok.
- Flutter mimari rehberi, veri katmanında repository ve servis ayrımını öneriyor. Repository'ler doğrudan Supabase istemcisini kullandığında bu öneri karşılanmış olur ([ADR-003](ADR-003-data-access-and-data-models.md)).

## Sonuçlar ve ödünleşimler

- (+) Daha az hareketli parça; ekibin zamanı özelliklere ve testlere gider.
- (−) RLS hatası doğrudan veri sızıntısıdır. Bu yüzden pgTAP testleri zorunludur ([ADR-004](ADR-004-security-and-rls.md), [ADR-005](ADR-005-testing-strategy.md)).
- (−) Bazı kurallar hem SQL'de hem Dart'ta bulunur (ör. değer aralıkları). Tek kaynak SQL'dir; Dart doğrulaması yalnızca kullanıcı deneyimi içindir ve testlerle senkron tutulur.
- (−) Supabase ücretsiz planı: 2 aktif proje, 1 hafta hareketsizlikte duraklatma, otomatik yedek yok.

## Güvenlik ve test etkileri

- Secret/`service_role` anahtarı hiçbir istemci yapılandırmasında bulunmaz.
- Release APK için ana `AndroidManifest.xml` dosyasına INTERNET izni eklendi (2026-10-18, [architecture.md](../architecture.md) B4).
- Her tablonun RLS politikası ve pgTAP testi, tablo migration'ından hemen sonra ayrı bir PR ile gelir ([ADR-004](ADR-004-security-and-rls.md) karar 6).

## Sonuç (2026-11-19)

Karar uygulandı. Flutter istemcisi Supabase Auth ve PostgreSQL/RLS ile doğrudan
çalışıyor; ayrı Node.js/REST API veya Edge Function yok. Uygulama yapılandırmayı
`AppConfig` ile doğruluyor, özellik repository'leri Supabase erişimini taşıyor ve
saf hesaplama kuralları Dart domain dosyalarında tutuluyor.

## Kaynaklar

| Başlık | URL | Kontrol | Desteklediği karar | Sınırlama |
|---|---|---|---|---|
| Supabase: Understanding API keys | https://supabase.com/docs/guides/api/api-keys | 2026-10-17 | Publishable key istemcide, koruma RLS'de | — |
| Supabase: Row Level Security | https://supabase.com/docs/guides/database/postgres/row-level-security | 2026-10-17 | Satır düzeyinde yetkilendirme | — |
| Supabase: Pricing | https://supabase.com/pricing | 2026-10-17 | Ücretsiz plan sınırları | Değişebilir |
| Flutter: App architecture guide | https://docs.flutter.dev/app-architecture/guide | 2026-10-17 | Repository/servis ayrımı | — |
| `supabase_flutter` sürümleri | https://pub.dev/packages/supabase_flutter/versions | 2026-10-17 | 2.18.3 stable, 3.x dev | — |
| Flutter release archive | https://docs.flutter.dev/release/archive | 2026-10-17 | 3.47 güncel, 3.50 Kasım 2026 | Tablolar yüklenmedi |

## Yeniden değerlendirme koşulları

- Ders yürütücüsü ayrı bir API katmanı şartı koyarsa.
- Kullanıcılar arası paylaşım (partner) MVP'ye girerse: RLS karmaşıklığı artar, Edge Function veya RPC gerekebilir.
- Secret key gerektiren işlemler sıklaşırsa (bildirim gönderme, harici API).
- Q1 incelemesinde mevcut şemanın başka bir mimari varsaydığı görülürse.
