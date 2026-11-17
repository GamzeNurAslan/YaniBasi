---
gorev: BT5.1
sahip: busra-tiras
dal: feature/bt5-rapor-saglayicisi
oncelik: yuksek
threat_model: done
test_katmanlari: [U, R]
etkilenen_dosyalar:
  - lib/features/report/presentation/report_provider.dart
  - lib/features/appointments/data/appointment_repository.dart
  - test/fake/fake_appointment_repository.dart
  - test/unit/report/report_provider_test.dart
---

# ATDD — BT5.1 (P): Rapor veri sağlayıcısı

## Persona ve hedef
Gebe kullanıcı doktoruna götürmek için seçtiği tarih aralığındaki ölçümlerinden, randevularından ve sorularından bir rapor hazırlar. Bu görev, seçenekleri (`ReportOptions`) repository çağrılarına çeviren ve G5.1'in saf `buildReportData` fonksiyonunu çağıran sağlayıcıyı yazar. Ekranlar BT5.2'de, PDF GC5.2'de gelir.

## Kabul ölçütleri (Given/When/Then)
1. [Kritik] AC-1: `reportDataProvider(options)` `currentUserIdProvider`'ı izler; kullanıcı değişince yeniden kurulur, önceki kullanıcının verisi kalmaz. Bütün sorgular oturumdaki kullanıcının istemcisiyle yapılır (RLS); kullanıcı kimliği sorguya elle eklenmez. (plan ölçütü 1)
2. [Kritik] AC-2: Ölçümler tek sorguyla, `from`/`to` aralığı ve `limit: 500` ile alınır. Tek tür seçiliyse tür de sorguya gider; birden çok türde tür süzmesi `buildReportData`'da yapılır. Hiç tür seçilmediyse ölçüm sorgusu yapılmaz.
3. [Kritik] AC-3: `includeAppointments` açıksa randevular aralıkla tek sorguda alınır (`listInRange`: `scheduled_at` `from`–`to` arası, artan, limit 100). Kapalıysa randevu ve soru sorgusu yapılmaz.
4. [Kritik] AC-4: `includeQuestions` açıksa soru sorgusu randevu başına en fazla 1'dir; iptal edilmiş randevular için soru sorgusu yapılmaz (raporda zaten yer almazlar). Kapalıysa soru sorgusu yapılmaz. (plan ölçütü 2)
5. [Yüksek] AC-5: `displayName` profilden, gebelik özeti (`GestationalAge`) aktif gebelikten ve `clockProvider` bugününden hesaplanır. Aktif gebelik yoksa `pregnancy == null`; rapor yine oluşur.
6. [Yüksek] AC-6: `generatedAt` `clockProvider.now()`'dır; `DateTime.now()` kullanılmaz.
7. [Yüksek] AC-7: Herhangi bir sorgu hata verirse sağlayıcı `AsyncError` olur (ör. `NetworkFailure`); kullanıcıya `userMessage` (BT5.2 `AsyncValueView` ile gösterir).
8. [Orta] AC-8: Aynı seçeneklerle (`==`) aynı sağlayıcı örneği kullanılır; farklı seçenek yeni sorgu yapar.
- AC-S1: Rapor verisinde e-posta, kullanıcı kimliği ve randevu notu yok (G5.1 kuralı; sağlayıcı bunları eklemez). Hiçbir değer loglanmaz.
- AC-S2: `select('*')` yok; yeni `listInRange` de açık kolonlar, `order` ve `limit` kullanır.

## Davranış sözleşmesi
| # | Durum | Repository çağrıları | Sonuç | AC |
|---|---|---|---|---|
| 1 | Bütün türler, randevu + soru açık, 2 randevu (1 iptal) | ölçüm 1 (türsüz), randevu 1, soru 1 (iptal için yok) | `ReportData` | AC-2–AC-4 |
| 2 | Tek tür (kilo) | ölçüm 1 (`type: weight`) | yalnızca kilo | AC-2 |
| 3 | Hiç tür yok | ölçüm 0 | ölçüm listesi boş | AC-2 |
| 4 | Randevular kapalı | randevu 0, soru 0 | randevu listesi boş | AC-3 |
| 5 | Sorular kapalı | soru 0 | sorular boş | AC-4 |
| 6 | Aktif gebelik yok | — | `pregnancy == null` | AC-5 |
| 7 | Ölçüm sorgusu `NetworkFailure` | — | `AsyncError(NetworkFailure)` | AC-7 |
| 8 | Kullanıcı A → B | yeniden okur | A verisi kalmaz | AC-1 |

## Test eşlemesi
| AC | Test | Tür |
|---|---|---|
| AC-1…AC-8 | `test/unit/report/report_provider_test.dart` (fake repository'lerle) | U |
| AC-1 (RLS), AC-3 (`listInRange` gerçek sorgu) | geçici gerçek istek denemesi (yerel Supabase, iki kullanıcı; günlükte sonuç, dosya silinir) | R |

## Kararlar
- Randevular için `AppointmentRepository.listInRange({from, to, limit = 100})` eklendi: plan "aralıktaki randevular" diyor, mevcut `listUpcoming`/`listPast` "şimdi"ye göre bölüyor.
- Profil ve gebelik `profileControllerProvider` / `activePregnancyProvider` üzerinden okunur: uygulamada zaten yüklüdürler, ek sorgu yapılmaz.
- Sorular randevular arasında paralel (`Future.wait`) alınır; toplam sorgu randevu başına 1'i geçmez. Tek sorguda `in` filtresi için soru repository'sine yeni metot gerekirdi; plan ölçütü buna gerek bırakmıyor.
- `from`/`to` olduğu gibi kullanılır; günün sonunu (`to` = 23:59:59) BT5.2 seçim ekranı belirler.
