# ADR-007: Bildirimler ve harici entegrasyonlar

- **Durum:** Proposed (PDF kararı Open: Q7)
- **Tarih:** 2026-10-17
- **Brif karşılaştırması:** Yerel bildirim **Modify**: brif "açık karar" demişti, görev dağılımına uygun olarak sınırlı biçimde MVP'ye alındı. FCM **Agree** (MVP dışı). Harita ve konum **Agree** (MVP dışı). PDF **Open** (brif erteliyor, görev dağılımı MVP'ye alıyor). Fotoğraf **Agree** (MVP dışı).

## Bağlam

README Firebase Cloud Messaging ve Google Maps'i teknoloji listesinde sayıyor. Görev dağılımı yerel bildirimleri (hafta 4), grafikleri (hafta 3) ve PDF raporu (hafta 5) MVP'ye almış; haritayı "zaman kalırsa" kısmına koymuş.

## Karar

| Entegrasyon | Kullanıcı değeri | Teknik maliyet | İzinler | Güvenlik etkisi | Karar |
|---|---|---|---|---|---|
| **Yerel bildirim** (randevu hatırlatma) | Yüksek | Orta: `flutter_local_notifications` + saat dilimi kurulumu, Android kanalları, açılışta ve girişte yeniden zamanlama | Android 13+ bildirim izni (çalışma zamanında); kesin zamanlı alarm izni **istenmez**, yaklaşık zamanlama kullanılır | Kilit ekranında hassas metin riski → nötr metin; çıkışta iptal | **MVP (sınırlı):** randevu başına tek hatırlatma; izin reddedilirse uygulama çalışmaya devam eder |
| **Firebase Cloud Messaging** | Bu senaryoda yok: hatırlatma yerelde yapılabiliyor | Yüksek: Firebase projesi, `google-services.json`, sunucu tarafı gönderici (Edge Function + secret), token saklama | Bildirim izni | Cihaz token'ı üçüncü tarafa gider; sunucuda secret gerekir | **Kapsam dışı** |
| **Google Maps** (yakın hastaneler) | Orta | Yüksek: API anahtarı, faturalandırma hesabı, anahtar kısıtlama, hastane veri kaynağı | Konum izni | Konum hassas veri | **Sonraki sürüm.** Alternatif: kaynaklı statik liste ve harita uygulamasına bağlantı |
| **Canlı konum paylaşımı** | Belirsiz | Çok yüksek: arka plan konumu, gerçek zamanlılık, paylaşım modeli | Arka plan konumu | Çok yüksek | **Kapsam dışı** |
| **PDF raporu** | Orta–yüksek (doktora götürme) | Orta: `pdf` + paylaşım paketi, Türkçe karakter için TTF font gömme, kayıt seçimi, önizleme | Yok (paylaşım sistem menüsüyle) | Dosya cihaz dışına çıkar; içerik minimum tutulmalı; dosya adında kişisel veri olmamalı | **Open:** kapı koşulu sağlanırsa hafta 5 ([mvp-scope.md](../mvp-scope.md)). Seçilirse cihazda üretilir, sunucuya ve Storage'a **yüklenmez**. |
| **Fotoğraf/belge yükleme** | Düşük (MVP için) | Yüksek: Storage bucket, politikalar, boyut ve tür sınırları, silme | Kamera/galeri | Yüksek ([security-and-privacy.md §7](../security-and-privacy.md#7-storage-mvp-dışı)) | **Kapsam dışı** |
| **Grafik** (`fl_chart`) | Yüksek (görsel takip) | Düşük–orta | Yok | Yok | **MVP:** yalnızca kilo grafiği; diğerleri sonraki sürümde |

### Bildirim davranışı (MVP)

1. Randevu kaydedilirken `reminder_offset_minutes` doluysa bildirim cihazda zamanlanır. Bildirim kimliği randevu `id` değerinden türetilir. Randevu güncellenince bildirim yeniden zamanlanır, silinince veya iptal edilince kaldırılır.
2. Uygulama açılışında ve girişte gelecekteki randevular için bildirimler yeniden zamanlanır. Bu, yeniden kurulum ve başka cihaz senaryolarını kapsar.
3. Çıkışta bütün bildirimler iptal edilir.
4. Metin şu biçimdedir: "Yaklaşan randevunuz var: {saat}". Başlık, doktor adı ve not içermez.
5. Bildirimin dakikası dakikasına gelmesi garanti edilmez; arayüzde "yaklaşık" ifadesi kullanılır.

## Alternatifler

- **FCM ile hatırlatma:** Sunucu, secret key ve token yönetimi gerektirir; yerel bildirimin çözdüğü bir sorun için fazla maliyetli.
- **Kesin zamanlı alarm (`exact alarm`):** Yeni Android sürümlerinde ek izin ve politika kısıtları var; randevu hatırlatması için gerekmiyor.
- **Grafik için `CustomPaint`:** Paket eklemez ama eksen, ölçek ve dokunma işlemleri elle yazılır. Tek bir grafik için bile `fl_chart` daha ucuz.
- **PDF'i sunucuda üretme:** Sağlık verisi sunucuda işlenir ve Edge Function gerekir; cihazda üretim daha basit ve daha gizli.

## Gerekçe

- Kullanıcı kendi telefonunda hatırlatma istiyor; sunucu kaynaklı bir olay yok (brif §9.1). Bu durumda yerel bildirim yeterli.
- Harici servisler (Firebase, Google Cloud) ücretsiz veya risksiz varsayılmamalı: faturalandırma, anahtar yönetimi ve veri aktarımı (KVKK md. 9) yükü getiriyorlar.

## Sonuçlar ve ödünleşimler

- (+) MVP'de Supabase dışında üçüncü taraf servis yok.
- (−) Bildirimler cihaz üreticisinin pil optimizasyonundan etkilenebilir. Gerçek cihazda test edilmeli (görev dağılımı, Gülbahar hafta 4 ve 6).
- (−) PDF kararı açık kaldığı için hafta 5 planı belirsiz (Q7).

## Güvenlik ve test etkileri

- Manuel test: izin reddi, yeniden başlatma sonrası bildirim, çıkış sonrası bildirim gelmemesi.
- PDF seçilirse test: başka kullanıcının verisi rapora giremez (veri zaten RLS ile filtreli); boş rapor durumu; Türkçe karakterler; paylaşımı kullanıcı başlatır.

## Paket notları (yalnızca ilgili özellik onaylanırsa eklenir)

| Paket | Sürüm (2026-10-17) | SDK | Not |
|---|---|---|---|
| `flutter_local_notifications` | 22.3.2 (5 gün önce) | Dart ≥3.10 | 23.0.0-dev ön sürümlerine geçilmemeli. Zamanlama için saat dilimi paketleri ve Android kurulum adımları paket README'sinden doğrulanmalı (bu çalışmada okunmadı). |
| `fl_chart` | 1.2.0 (7 ay önce) | Dart ≥3.6 | Yalnızca kilo grafiği için |
| `pdf`, `printing`/`share_plus` | **Araştırılmadı** | — | PDF onaylanırsa sürüm ve bakım durumu kontrol edilmeli |
| `intl` / `flutter_localizations` | **Sürüm kontrol edilmedi** | — | Türkçe tarih biçimi ve tarih seçici için gerekli. `flutter_localizations` SDK ile gelir; `intl` sürümünü o belirler. |

Form doğrulama için paket gerekmez (Flutter `Form`). Tarih hesapları için paket gerekmez (`DateTime` + yardımcılar).

## Kaynaklar

| Başlık | URL | Kontrol | Desteklediği karar | Sınırlama |
|---|---|---|---|---|
| `flutter_local_notifications` sürümleri | https://pub.dev/packages/flutter_local_notifications/versions | 2026-10-17 | Güncel sürüm ve SDK | Kurulum belgesi okunmadı; Android izin ayrıntıları genel bilgiye dayanıyor ve doğrulanmalı |
| `fl_chart` sürümleri | https://pub.dev/packages/fl_chart/versions | 2026-10-17 | Güncel sürüm ve SDK | — |
| Supabase: Storage access control | https://supabase.com/docs/guides/storage/security/access-control | 2026-10-17 | Fotoğrafın maliyeti | — |

## Yeniden değerlendirme koşulları

- Sunucu kaynaklı bir bildirim senaryosu ortaya çıkarsa (ör. partner bildirimi) → FCM.
- Kapı koşulu 4. hafta sonunda sağlanırsa → PDF hafta 5'te.
- Hastane listesi için güvenilir bir veri kaynağı bulunursa → harita yerine liste ve harita bağlantısı.
