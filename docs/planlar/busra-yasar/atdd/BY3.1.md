---
gorev: BY3.1
sahip: busra-yasar
dal: feature/by3-olcum-formu
oncelik: yuksek
threat_model: done
test_katmanlari: [U, W]
etkilenen_dosyalar:
  - lib/features/measurements/domain/measurement_input.dart
  - lib/features/measurements/domain/measurement_validators.dart
  - lib/features/measurements/presentation/measurement_form_view.dart
  - test/unit/measurements/measurement_validators_test.dart
  - test/widget/measurements/measurement_form_view_test.dart
---

# ATDD — BY3.1: Ölçüm doğrulamaları ve formu

## Persona ve hedef
Gebeliği aktif, kilo/tansiyon/nabız/kan şekeri değerini kişisel takip için kaydeden kullanıcı (`/takip/yeni`, `/takip/:id`). Hatalı değer kaydedilmeden yakalanmalı; uygulama değeri yorumlamaz (plan.md BY3.1, content-strategy §5).

## Kullanıcı hikâyesi
Kullanıcı olarak ölçümümü (örn. 65,5 kg) tarih ve saatiyle girmek istiyorum; böylece kayıtlarım takip listemde dursun.

## Kabul ölçütleri (öncelikli, Given/When/Then)
1. [Kritik] AC-1: Given kilo türü ve "65,5", When "Kaydet", Then `onSubmit(MeasurementInput(type: weight, weightKg: 65.5, …))` bir kez çağrılır (`65.5` de kabul).
2. [Kritik] AC-2: Given her tür için sınırın bir altı/üstü (alt−1, üst+1), Then alan hatası "Bu değer geçerli bir ölçüm aralığında değil, kontrol et." ve `onSubmit` çağrılmaz; alt ve üst sınır kabul. Sınırlar yalnızca `MeasurementLimits`'ten gelir.
3. [Yüksek] AC-3: Boş alan → "Bu alanı doldur."; sayı olmayan → "Geçerli bir sayı gir."; tam sayı alanlarında ondalık (`72,5`) → "Geçerli bir sayı gir.".
4. [Yüksek] AC-4: Tansiyonda `systolic <= diastolic` → "Büyük tansiyon küçük tansiyondan büyük olmalı."; tansiyonda nabız isteğe bağlı (boş geçerli, dolu ise aralık denetlenir).
5. [Yüksek] AC-5: Tür seçimine göre alanlar: kilo / büyük-küçük tansiyon + nabız / nabız / kan şekeri + bağlam (Açlık, Tokluk, Rastgele). Kan şekerinde bağlam seçilmeden gönderilmez ("Bir seçenek seç.") — DB `health_measurements_shape` bağlamı zorunlu kılar.
6. [Yüksek] AC-6: Tarih/saat varsayılan `now`; gelecek zaman seçilemez (seçici `lastDate = bugün`, gelecekteki saat için "Gelecekteki bir zaman seçilemez.").
7. [Orta] AC-7: Not 500 karakterden uzunsa "Not en fazla 500 karakter olabilir."; boş not `null` gönderilir, dolu not kırpılır.
8. [Orta] AC-8: `initial` verilirse alanlar dolu, tür kilitli (değişmez); `isSubmitting` iken buton devre dışı; `errorMessage` formun üstünde ikonla görünür.
9. [Yüksek] AC-9: `Disclaimers.measurements` görünür; "yüksek/düşük/normal" gibi yorum ve değer renklendirme yok.
10. [Yüksek] AC-10: Görünüm `flutter_riverpod` ve `supabase_flutter` import etmez.
- AC-S1 (I — bilgi sızıntısı): Görünüm ve doğrulayıcılar hiçbir değeri/notu loglamaz (`print`/`debugPrint`/`log` yok) — `/verify` log kapısı.
- AC-S2 (T — kurcalama): Uygulama doğrulaması kolaylıktır; bütünlük DB `CHECK`'lerindedir (BT3.1). `MeasurementInput` `user_id`/`pregnancy_id` taşımaz.
- AC-S3 (D): Not alanı `maxLength: 500` ve `noteError` ile sınırlı; sayı alanları `1e9` gibi üstel/sonsuz girişleri reddeder.

STRIDE: S, R, E bu görevde yok (yazma ve yetki BT3.2/RLS'te).

## Davranış sözleşmesi

| # | Fonksiyon / durum | Dönen değer / sonuç | AC |
|---|---|---|---|
| 1 | `parseDecimal('72,5')`, `' 72.5 '` | `72.5` | AC-1 |
| 2 | `parseDecimal('')`, `'abc'`, `'1e2'`, `'-5'`, `'7,2,1'` | `null` | AC-3 |
| 3 | `weightError` alt/üst sınır | `null` | AC-2 |
| 4 | `weightError` alt−0,1 / üst+0,1 | aralık hatası | AC-2 |
| 5 | her `…Error('')` | "Bu alanı doldur." | AC-3 |
| 6 | tam sayı alanında `'72,5'`, `'abc'` | "Geçerli bir sayı gir." | AC-3 |
| 7 | `optionalPulseError('')` | `null` (dolu ise `pulseError`) | AC-4 |
| 8 | `bloodPressurePairError(120, 120)` / `(110, 120)` | "Büyük tansiyon küçük tansiyondan büyük olmalı." | AC-4 |
| 9 | `bloodPressurePairError(120, 80)` / bir değer `null` | `null` | AC-4 |
| 10 | `noteError` 500 / 501 karakter / `null` | `null` / uzunluk hatası / `null` | AC-7 |
| 11 | `measuredAtError(now + 1 dk)` / `now` | "Gelecekteki bir zaman seçilemez." / `null` | AC-6 |
| 12 | Görünüm: geçerli giriş | `onSubmit` 1 kez, doğru `MeasurementInput` | AC-1 |
| 13 | Görünüm: geçersiz herhangi alan | `onSubmit` çağrılmaz, alan altında hata metni | AC-2–4 |
| 14 | Görünüm: kan şekeri bağlamsız | çağrılmaz, "Bir seçenek seç." | AC-5 |
| 15 | `initial` verili | alanlar dolu, tür seçici kilitli | AC-8 |
| 16 | `isSubmitting` / `errorMessage` | buton devre dışı / hata metni görünür | AC-8 |

Kısmi başarı: Uygulanmaz — görünüm yalnızca `onSubmit` çağırır; kaydetme ve yeniden okuma BT3.3 ekranının işidir.
Hiçbir şey olmadı ama hata yok: Doğrulama geçmezse `onSubmit` çağrılmaz **ve** her zaman görünür hata metni vardır (satır 13–14).
Boş sonuç ↔ yetkisizlik: Uygulanmaz (veri okunmuyor). Ağ/yetki/çakışma görünümde yok; ekran `errorMessage` verir.

## Test eşlemesi
| AC | Test kimliği | Dosya | Tür |
|---|---|---|---|
| AC-1–AC-4, AC-6 (satır 1–11), AC-7 | U3 | test/unit/measurements/measurement_validators_test.dart | birim |
| AC-1, AC-2, AC-4–AC-9 (satır 12–16) | W5 | test/widget/measurements/measurement_form_view_test.dart | widget |
| AC-10 | W5 | aynı dosya (kaynakta import yok) | widget |
| AC-S1 | — | `/verify` log kapısı | statik |

## Kapsam dışı
- Repository, controller, Screen, rota bağlama, liste/grafik (BT3.2, BT3.3, GC3.x).
- Değer yorumlama, risk göstergesi.

## Varsayımlar
- Tansiyondaki nabız isteğe bağlı (plan: "isteğe bağlı nabız"); DB'de de nullable.
- Kan şekeri bağlamı için varsayılan seçim yok, kullanıcı seçer: DB bağlamı zorunlu kılar ve sessiz varsayılan sağlık verisini yanlış etiketler.
- Gelecek zaman denetimi dakika düzeyindedir (`measuredAt > now`).
- Not boş/boşluk ise `null` gönderilir.
- Kaydet düğmesi etiketi "Kaydet" (ekran-akışları §/takip/yeni).

## Bilinmeyenler
- BT3.3 ekranının `now` değerini `clockProvider`'dan vereceği varsayılır; görünüm saati kendisi almaz.
