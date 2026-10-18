# Test Stratejisi

- **Durum:** Accepted (2026-10-18; ekip ilk toplantıda itiraz ederse güncellenir)
- **Tarih:** 2026-10-17
- **İlgili:** [ADR-005](adr/ADR-005-testing-strategy.md), [security-and-privacy.md §13](security-and-privacy.md#13-iki-kullanıcılı-rls-test-senaryoları)

## 1. İlkeler

1. Önce yüksek riskli noktalar test edilir: gebelik tarihi hesabı, kullanıcılar arası veri izolasyonu, veri doğrulama. Satır kapsamı hedeflenmez.
2. Güvenlik testleri **veritabanında** yapılır. Arayüzde hata görmek RLS'nin çalıştığını kanıtlamaz.
3. Testler gerçek kullanıcı verisi ve bulut projesi kullanmaz (§7).
4. Başarısız testler devre dışı bırakılmaz, beklenen sonuç zayıflatılmaz. Bilinen hata varsa test `skip` ile değil, açık bir issue bağlantısıyla işaretlenir.
5. Test edilebilirlik için gereken tasarım kararları: tarih fonksiyonları `today` değerini parametre olarak alır, controller'lar `clockProvider` üzerinden zamanı okur, repository'ler Riverpod `overrides` ile fake sürümlerle değiştirilir ([ADR-002](adr/ADR-002-state-management-and-routing.md)).

## 2. Mevcut durum

| Bulgu | Etki | İlk iş |
|---|---|---|
| ✅ `test/widget_test.dart` düzeltildi (2026-10-18) | `YanibasiApp` duman testi; G1.1'de `test/widget/app/app_smoke_test.dart` ile değiştirilir | — |
| ✅ CI kuruldu (2026-10-18) | `.github/workflows/ci.yml`: `flutter` işi (format, analyze, test) her push ve PR'da çalışır | `database` işi M2.2'de eklenir |
| `integration_test/`, `supabase/tests/` henüz yok | — | M1.1 (pgTAP altyapısı), G6.1 (E1–E8) |
| Ekip sürümü | Herkes Flutter 3.47.7 (Q3 kararı) | — |

## 3. Birim testleri (`test/unit/`)

| ID | Konu | Senaryolar |
|---|---|---|
| U1 | `gestational_age.dart` | [data-model.md §4.5](data-model.md#45-zorunlu-birim-test-örnekleri) tablosunun tamamı: yalnızca SAT, doktor TDT önceliği, artık yıl, trimester sınırları (97/98/195/196. gün), TDT günü, TDT sonrası, 42 hafta, gelecek tarih, yaz saati geçişi |
| U2 | `calendar_date.dart` | `'YYYY-MM-DD'` ↔ tarih dönüşümü yerel saatten bağımsız; gece yarısına yakın saatlerde gün kaymaz |
| U3 | `measurement_validators.dart` | Her ölçüm türü için sınır değerleri (alt-1, alt, üst, üst+1); `systolic <= diastolic` reddi; ondalık ayırıcı olarak virgül (`65,5`) kabulü; boş alan |
| U4 | Randevu doğrulama | Boş başlık; geçmiş tarihe yeni randevu (uyarı); hatırlatma süresi aralığı |
| U5 | Model dönüşümleri | Her modelin `fromJson`/`toJson` gidiş-dönüşü; `null` alanlar; bilinmeyen `status` değeri açık bir hata verir (sessizce varsayılana düşmez) |
| U6 | Hata eşleme | `PostgrestException` kodları (`42501` RLS, `23505` unique, `23503` FK, `23514` check) doğru `AppFailure` türüne dönüşür; mesaj teknik ayrıntı içermez |
| U7 | Hazırlık listesi birleştirme | Şablon + DB ilerlemesi → doğru tamamlanma oranı; şablonda olmayan `item_key` yok sayılır |

## 4. Veritabanı ve RLS testleri (pgTAP)

**Araç:** Supabase CLI + yerel yığın (Docker), `supabase test db` (pgTAP), [basejump `supabase_test_helpers`](https://supabase.com/docs/guides/local-development/testing/pgtap-extended) (`tests.create_supabase_user`, `tests.authenticate_as`, `tests.clear_authentication`, `tests.rls_enabled`). Docker Desktop bu makinede kurulu.

**Yerleşim:** `supabase/tests/database/000-setup-tests-hooks.sql`, `010-rls-enabled.test.sql`, `020-pregnancies.test.sql`, `030-measurements.test.sql`, …

**Kapsam:** [security-and-privacy.md §13](security-and-privacy.md#13-iki-kullanıcılı-rls-test-senaryoları) içindeki R1–R15. Ek olarak her tablonun `CHECK`/`UNIQUE` kısıtları için en az bir olumsuz test yazılır.

```sql
-- Örnek iskelet (açıklama amaçlı, henüz uygulanmadı)
begin;
select plan(3);
select tests.create_supabase_user('a@test.local');
select tests.create_supabase_user('b@test.local');

select tests.authenticate_as('a@test.local');
insert into public.pregnancies (lmp_date) values ('2026-05-01');

select tests.authenticate_as('b@test.local');
select is_empty($$ select * from public.pregnancies $$, 'B, A''nın gebeliğini göremez');
select throws_ok(
  $$ insert into public.pregnancies (user_id, lmp_date)
     values (tests.get_supabase_uid('a@test.local'), '2026-05-01') $$,
  '42501', null, 'B, A adına kayıt ekleyemez');

select tests.clear_authentication();
select throws_ok($$ select * from public.pregnancies $$, '42501', null, 'anon erişemez');

select * from finish();
rollback;
```

Her test `begin … rollback` içinde çalışır ve veritabanında iz bırakmaz. Yardımcı fonksiyon adları kullanılacak sürümün README'sinden doğrulanmalıdır (`get_supabase_uid` gibi).

## 5. Widget testleri (`test/widget/`)

Repository'ler fake sürümlerle değiştirilir; Supabase başlatılmaz.

| ID | Ekran | Senaryolar |
|---|---|---|
| W1 | Uygulama kökü | Yapılandırma eksikse hata ekranı; oturum yoksa giriş ekranı; oturum var ama gebelik yoksa gebelik formu; ikisi de varsa ana sayfa |
| W2 | Giriş/kayıt | Boş ve geçersiz e-posta, kısa şifre; sunucu hatası mesajı; gönderim sırasında buton devre dışı (çift tıklama tek istek üretir) |
| W3 | Gebelik formu | İki tarih de boşken kaydetme engeli; gelecek SAT hatası; kaydetme sonrası ana sayfaya geçiş |
| W4 | Ana sayfa | Yükleniyor / hata (tekrar dene) / veri; hafta kartı fake repository'deki tarihten hesaplanan değeri gösterir (sabit "24. hafta" yok) |
| W5 | Ölçüm listesi ve formu | Boş durum metni; tür seçimine göre doğru alanların görünmesi; aralık dışı değer hatası; kaydet → listede görünür |
| W6 | Randevu detayı | Soru ekleme, işaretleme, sıralama; iptal edilmiş randevunun görünümü |
| W7 | Hazırlık listesi | İşaretle / işareti kaldır; ağ hatasında işaret geri alınır ve mesaj gösterilir |
| W8 | Kullanıcı değişimi | Fake auth ile A → çıkış → B: B'nin ekranlarında A'nın verisi yok |
| W9 | Alt navigasyon | Sekme değişince sekme içi yığın korunur; Android geri tuşu önce sekme içi yığını boşaltır |

## 6. Entegrasyon (uçtan uca) testi (`integration_test/`)

**Hedef:** Yerel Supabase + Android emülatörü. Akış, görevde istenen 8 adımdır:

| Adım | İşlem | Doğrulama |
|---|---|---|
| E1 | A kayıt olur (yerelde e-posta doğrulaması kapalı) ve giriş yapar | Gebelik formu açılır |
| E2 | A gebelik bilgisini kaydeder (SAT sabit bir tarih) | — |
| E3 | Ana sayfa hafta ve TDT bilgisini gösterir | Değer, U1'deki saf fonksiyonun aynı girdiyle ürettiği değerle aynı. Test cihaz saatine bağımlı olmamalı: `clockProvider` override edilir. |
| E4 | A bir kilo ve bir tansiyon ölçümü ekler | Listede iki kayıt |
| E5 | A bir randevu ve iki soru ekler | Randevu detayında iki soru |
| E6 | Uygulama yeniden başlatılır | Oturum ve bütün kayıtlar korunur |
| E7 | A çıkış yapar | Giriş ekranı açılır, bildirimler iptal edilir |
| E8 | B kayıt olur ve giriş yapar | B'de gebelik formu açılır; ölçüm, randevu ve ana sayfada A'nın hiçbir verisi yoktur. Ek olarak B'nin istemcisiyle A'nın kayıt `id` değerlerine doğrudan `select` atılır ve 0 satır döner. |

Emülatörlü CI kurulumu zaman alırsa bu test **yerelde** çalıştırılır ve sonucu her haftalık demo öncesi PR'a eklenir. Aynı adımlar §6.1'deki manuel kontrol listesinde de bulunur.

### 6.1 Manuel cihaz kontrolleri (gerçek Android cihaz)

- [ ] **Release APK** ile Supabase'e bağlanılabiliyor (INTERNET izni, [architecture.md](architecture.md) B4)
- [ ] E1–E8 akışı
- [ ] Ağ yokken açılış: anlamlı hata, çökme yok
- [ ] Geri tuşu: alt sekmeler, form ekranları, kaydedilmemiş değişiklik uyarısı
- [ ] Klavye form alanlarını kapatmıyor; küçük ekran (≤ 360 dp genişlik) ve büyük yazı tipi
- [ ] Bildirim izni **reddedildiğinde** randevu akışı çalışıyor (görev dağılımı hafta 4 ölçütü)
- [ ] Bildirim izni verildiğinde hatırlatma doğru saatte geliyor; cihaz yeniden başlatıldıktan sonra da geliyor
- [ ] Çıkış sonrası bildirim gelmiyor
- [ ] Cihaz saat dilimi değiştirildiğinde gebelik haftası ve randevu saati doğru

## 7. Test verisi ve ortam ayrımı

| Ortam | Kullanım | Veri |
|---|---|---|
| Yerel Supabase (`supabase start`) | pgTAP, entegrasyon testi, günlük geliştirme | `seed.sql`: sentetik; testler kendi kullanıcılarını oluşturur |
| Bulut demo projesi | Haftalık demo, APK | Ekip tarafından oluşturulan demo hesapları; gerçek kişi verisi yok |

**Koruma önlemleri**

1. Entegrasyon testi yardımcısı, `SUPABASE_URL` `http://127.0.0.1`, `http://localhost` veya `http://10.0.2.2` ile başlamıyorsa testi **başlatmadan** durdurur.
2. CI'da bulut projesinin anahtarları **bulunmaz**. CI yalnızca yerel yığını kullanır.
3. Demo projesinin secret key'i hiçbir test yapılandırmasında yer almaz.
4. Ücretsiz plandaki bulut projesi bir hafta hareketsiz kalırsa duraklatılır. Demodan önce projenin aktif olduğu kontrol edilmeli. Otomatik yedek olmadığı için demo verisi `seed.sql` ile yeniden üretilebilir olmalıdır.

## 8. Statik analiz ve CI

**Birleştirme öncesi zorunlu yerel komutlar:** `dart format lib test`, `flutter analyze`, `flutter test`. Migration değiştiyse ek olarak `supabase test db`.

**GitHub Actions (`.github/workflows/ci.yml`, `flutter` işi 2026-10-18'de kuruldu):**

| İş | Adımlar | Ne zaman |
|---|---|---|
| `flutter` | Flutter **3.47.x** (ekipçe sabitlenen sürüm) kur → `flutter pub get` → format kontrolü → `flutter analyze` → `flutter test` | Her PR |
| `database` | Supabase CLI kur → `supabase db start` → `supabase test db` | `supabase/**` değiştiğinde (M2.2'de eklenir) |

`main` dalı için "status check zorunlu + en az bir onay" kuralı açılmalıdır (görev dağılımı §4: *"Birleştirmeden önce en az bir ekip üyesi kodu inceleyecektir"*). Emülatörlü entegrasyon testi CI'a ancak çekirdek akış tamamlandıktan sonra, zaman kalırsa eklenir.

## 9. "Bitti" tanımıyla ilişki

Görev dağılımındaki tamamlanma koşulları (§4: birleştirildi, gerçek veriyle çalışıyor, başarılı ve başarısız senaryolar test edildi, erişim politikaları kontrol edildi, demo yapılabiliyor) şu somut kontrollere karşılık gelir:

- Özelliğin domain kuralları için U testleri,
- Ekranları için en az yükleniyor/boş/hata W testleri,
- Yeni tablo varsa R senaryolarını kapsayan pgTAP dosyası,
- CI yeşil,
- E1–E8 akışı bozulmamış.

## 10. Kaynaklar

| Başlık | URL | Kontrol | Desteklediği karar | Sınırlama |
|---|---|---|---|---|
| Supabase: Testing your database | https://supabase.com/docs/guides/database/testing | 2026-10-17 | `supabase test db`, pgTAP, `begin/rollback` | RLS kullanıcı simülasyonu bu sayfada yok |
| Supabase: Advanced pgTAP testing | https://supabase.com/docs/guides/local-development/testing/pgtap-extended | 2026-10-17 | İki kullanıcılı izolasyon testi, test yardımcıları | Yardımcı fonksiyon imzaları sürüme göre doğrulanmalı |
| Supabase: Local development | https://supabase.com/docs/guides/local-development | 2026-10-17 | Docker tabanlı yerel yığın | — |
| Supabase: Pricing | https://supabase.com/pricing | 2026-10-17 | 2 aktif proje, 1 hafta hareketsizlikte duraklatma, otomatik yedek yok | Fiyatlandırma değişebilir |
| Flutter architecture recommendations: Testing | https://docs.flutter.dev/app-architecture/recommendations | 2026-10-17 | Bileşenleri ayrı ve birlikte test etme, fake kullanımı | — |
