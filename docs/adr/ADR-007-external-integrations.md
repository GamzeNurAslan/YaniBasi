# ADR-007: Bildirimler ve harici entegrasyonlar

- **Durum:** Accepted (2026-10-18; ekip ilk toplantıda itiraz ederse güncellenir)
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
| **PDF raporu** | Orta–yüksek (doktora götürme) | Orta: `pdf` + paylaşım paketi, Türkçe karakter için TTF font gömme, kayıt seçimi, önizleme | Yok (paylaşım sistem menüsüyle) | Dosya cihaz dışına çıkar; içerik minimum tutulmalı; dosya adında kişisel veri olmamalı | **MVP, kapı koşullu (Q7 kararı):** G5.0 kontrolü geçerse hafta 5. Cihazda `pdf` ile üretilir, `share_plus` ile kullanıcı paylaşır; sunucuya ve Storage'a **yüklenmez**. |
| **Fotoğraf/belge yükleme** | Düşük (MVP için) | Yüksek: Storage bucket, politikalar, boyut ve tür sınırları, silme | Kamera/galeri | Yüksek ([security-and-privacy.md §7](../security-and-privacy.md#7-storage-mvp-dışı)) | **Kapsam dışı** |
| **Grafik** (`fl_chart`) | Yüksek (görsel takip) | Düşük–orta | Yok | Yok | **MVP:** yalnızca kilo grafiği; diğerleri sonraki sürümde |
| **Health Connect** (Android sağlık verisi deposu; 2026-11-28, ders hocası isteği) | Orta–yüksek: telefonda (tartı, tansiyon aleti, saat veya başka uygulamayla) kaydedilmiş kilo, tansiyon, kan şekeri ve nabzı elle yeniden girmeden aktarma | Orta–yüksek: `health` paketi, `minSdk` 26, `FlutterFragmentActivity`, izin gerekçesi ekranı, tekrar kaydı önleyen kısıt, tür başına eşleme (aşağıda) | Yalnızca okuma: `READ_WEIGHT`, `READ_BLOOD_PRESSURE`, `READ_BLOOD_GLUCOSE`, `READ_HEART_RATE`, `READ_RESTING_HEART_RATE`; çalışma zamanında, kullanıcı başlatınca. Yazma ve arka plan izni **istenmez** | Yeni veri kaynağı → rıza metni v2 ve gizlilik ekranı; okunan veri yalnızca kullanıcının seçtiği kayıtlar, mevcut RLS'li `health_measurements` tablosuna | **MVP (sınırlı, Q17):** yalnızca uygulamada elle girilebilen dört tür; adım, uyku ve diğer türler kapsam dışı |

### Health Connect davranışı (MVP)

Kaynak: `health` 13.3.2 Android kodu (`HealthDataConverter.kt`, `heath_data_types.dart`), 2026-11-28.

| Tür | Health Connect kaydı | Eşleme |
|---|---|---|
| Kilo | `WeightRecord` → `WEIGHT` (kg) | Tek değer. |
| Tansiyon | `BloodPressureRecord` → paket bunu `BLOOD_PRESSURE_SYSTOLIC` ve `BLOOD_PRESSURE_DIASTOLIC` diye iki ayrı noktaya böler | İki nokta aynı kayıt kimliğiyle (`uuid`) eşleştirilir; ikisi birden yoksa kayıt alınmaz. Kayıtta nabız yoktur, `pulse_bpm` boş kalır. |
| Kan şekeri | `BloodGlucoseRecord` → `BLOOD_GLUCOSE`; paket varsayılan birimde mg/dL'ye çevirir (`inMilligramsPerDeciliter`) | Tam sayıya yuvarlanır. Paket öğün ilişkisini (açlık/tokluk) vermez; ölçüm bağlamını kullanıcı seçer. |
| Nabız | `HeartRateRecord` (bir kayıtta çok örnek; paket her örneği ayrı nokta yapar, kimlik ortak) ve `RestingHeartRateRecord` (tek değer) | **Karar (2026-11-28, Büşra Tıraş):** dinlenme nabzı kayıtları ve **tek örnekli** `HeartRateRecord`'lar (ör. elle yapılan ölçüm) birer satır olarak aktarılır; çok örnekli seriler (saatin sürekli takibi) aktarılmaz. Ortalama, en düşük gibi uygulamanın ürettiği değer yok. Ekranda tek cümlelik not. |

Elle girişteki doğrulama aralıkları (`measurement_limits.dart`, veritabanı `CHECK`'leri) aynen uygulanır; aralık dışı kayıt listede gösterilir ama seçilemez. Tekrar, kayıt kimliğiyle veritabanında önlenir (BT7.H1).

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
- (−) Bildirimler cihaz üreticisinin pil optimizasyonundan etkilenebilir. Gerçek cihazda test edilmeli (GC4.2 ve GC6.2).
- (−) PDF, hafta 5 başındaki kapı kontrolüne bağlı (Q7); geçmezse paket P ertelenir.

## Güvenlik ve test etkileri

- Manuel test: izin reddi, yeniden başlatma sonrası bildirim, çıkış sonrası bildirim gelmemesi.
- PDF seçilirse test: başka kullanıcının verisi rapora giremez (veri zaten RLS ile filtreli); boş rapor durumu; Türkçe karakterler; paylaşımı kullanıcı başlatır.

## Paket notları (yalnızca ilgili özellik onaylanırsa eklenir)

| Paket | Sürüm (2026-10-17) | SDK | Not |
|---|---|---|---|
| `flutter_local_notifications` | 22.3.2 (5 gün önce) | Dart ≥3.10 | 23.0.0-dev ön sürümlerine geçilmemeli. Birlikte `timezone` ^0.11.2 ve `flutter_timezone` ^5.1.1; Android'de core library desugaring (`desugar_jdk_libs` 2.1.4), `RECEIVE_BOOT_COMPLETED` ve paket README'sindeki receiver'lar. Kurulum GC4.2'de README'ye göre doğrulanır. |
| `fl_chart` | 1.2.0 (7 ay önce) | Dart ≥3.6 | Yalnızca kilo grafiği için |
| `pdf`, `share_plus` | `pdf` 3.13.1, `share_plus` 13.3.1 (2026-10-18) | — | Paket P'de (GC5.2) eklenir. Türkçe karakter için Noto Sans TTF gömülür. `printing` paketi kullanılmaz. |
| `health` | 13.3.2 (2026-11-28) | — | Health Connect (BT7.H4). 14.0.0 `compileSdk 37` istiyor, Flutter 3.47.7'nin varsayılanı 36; bu yüzden 13.3.2. `minSdk` 26 ister. Paket kararı: Gamze, 2026-11-28. |
| `intl` / `flutter_localizations` | **Sürüm kontrol edilmedi** | — | Türkçe tarih biçimi ve tarih seçici için gerekli. `flutter_localizations` SDK ile gelir; `intl` sürümünü o belirler. |

Form doğrulama için paket gerekmez (Flutter `Form`). Tarih hesapları için paket gerekmez (`DateTime` + yardımcılar).

## Sonuç (2026-11-19)

Karar uygulandı. Randevu hatırlatmaları cihaz içinde zamanlanır ve çıkışta
iptal edilir; FCM veya başka bir sunucu bildirim servisi yoktur. Paket P ile
rapor PDF'i cihazda Noto Sans kullanılarak üretilir ve paylaşımı kullanıcı
başlatır. macOS eklenti kaydının son derleme doğrulaması macOS ortamında
ayrıca yapılmalıdır.

## Sonuç (2026-11-28): Health Connect

Ders hocası Health Connect'ten veri almayı projeye istedi. Önceki "sağlık
platformlarından otomatik veri alma kapsam dışı" kararı uygulamada elle girilebilen
dört tür için değişti: **kilo, tansiyon, kan şekeri ve nabız okuma**
([Q17](../open-questions.md)). Uygulama görevleri Büşra Tıraş'ın planında
(BT7.H0–BT7.HK). Adım, uyku ve diğer veri türleri kapsam dışı kalır.

## Sonuç (2026-11-30): Uyarı — "yakınına haber ver" (seçenek A)

Karar: [Q18](../open-questions.md) (Meyrem + Gamze, 2026-11-29), plan YT-S0. Seçenek **A**.

- **Okuma zamanı:** Nabız yalnızca **uygulama açıkken** okunur: ön plandayken 5 dakikada bir ve "Şimdi oku" sonrası. Arka plan okuması yok; Q17'deki "kullanıcı başlatınca" kuralına tek ek "uygulama açıkken periyodik okuma"dır. Uygulama arka plana geçince zamanlayıcı durur.
- **İzinler:** Yeni izin yok. Yalnızca mevcut `READ_HEART_RATE` / `READ_RESTING_HEART_RATE`. `READ_HEALTH_DATA_IN_BACKGROUND` ve `SEND_SMS` **istenmez**. SMS uygulamasını açmak için `AndroidManifest.xml`'e `<queries>` (smsto/sms) eklenir; bu izin değil, Android 11+ paket görünürlüğüdür.
- **Kural:** Eşik (nabız) ve süreyi (dakika) **kullanıcı yazar**; alanlar boş başlar, uygulama değer önermez. Kişi: mevcut acil durum kişisi.
- **Akış:** Kural sağlanınca önce kullanıcıya sorulur (60 sn geri sayım, "İptal"); süre dolunca **SMS uygulaması mesaj yazılı hâlde açılır**, mesajı kullanıcı (ya da yanındaki) gönderir. Uygulama kendiliğinden mesaj göndermez.
- **Mesaj içeriği:** Sabit metin; **nabız değeri ve konum yok**. Telefon numarası ve uyarı olayı yalnızca cihazda kalır; sunucuya gitmez. Rıza sürümü değişmez.
- **Tıbbi sınır:** Ekranda "Bu bir tıbbi uyarı sistemi değildir; uyarının gelmemesi her şeyin yolunda olduğu anlamına gelmez" notu. Kullanıcının kendi yazdığı sınır uygulamanın yorumu değildir ([content-strategy.md §5](../content-strategy.md)).
- **B (arka planda, otomatik SMS)** sunumda "sonraki adım" olarak anlatılır; bu projede yapılmaz.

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
- Bu dört tür dışında bir Health Connect veri türü istenirse → ayrı karar, yeni izin ve rıza sürümü.
