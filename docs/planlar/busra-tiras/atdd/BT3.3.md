---
gorev: BT3.3
sahip: busra-tiras
dal: feature/bt3-olcum-ekranlari
oncelik: yuksek
threat_model: done
test_katmanlari: [U, W, R]
etkilenen_dosyalar:
  - lib/features/measurements/data/measurement_repository.dart
  - lib/features/measurements/presentation/measurement_filter.dart
  - lib/features/measurements/presentation/measurements_controller.dart
  - lib/features/measurements/presentation/measurement_form_controller.dart
  - lib/features/measurements/presentation/measurement_list_screen.dart
  - lib/features/measurements/presentation/measurement_form_screen.dart
  - lib/app/router.dart
  - test/fake/fake_measurement_repository.dart
  - test/unit/measurements/measurements_controller_test.dart
  - test/widget/measurements/measurement_list_screen_test.dart
  - test/widget/measurements/measurement_form_screen_test.dart
  - test/widget/app/measurement_route_test.dart
---

# ATDD — BT3.3: Ölçüm ekranlarını bağlama

## Persona ve hedef
Gebe kullanıcı `/takip` sekmesinde ölçümlerini tür ve tarih aralığına göre görür, yeni ölçüm ekler, var olanı düzenler veya siler. Görünümler hazır (GC3.1 `MeasurementListView`, BY3.1 `MeasurementFormView`); bu görev onları BT3.2 repository'sine bağlar.

## Kabul ölçütleri (Given/When/Then)
1. [Kritik] AC-1: Given aktif gebelik, When `measurementsProvider(filter)` okunur, Then `repo.list(type: filter.type, from, to: now)` çağrılır; `from` = `rangeBounds(filter.range, now: clock.now(), pregnancyStart: TDT − 280 gün)`. (plan adım 2)
2. [Kritik] AC-2: Given aktif gebelik yok, Then liste boştur ve repository çağrılmaz.
3. [Kritik] AC-3: Given form, When yeni ölçüm kaydedilir, Then `repo.create(pregnancyId: aktif gebelik id, input)`; düzenlemede `repo.update(id, input)`; başarıda liste yenilenir ve `onSaved` çağrılır. (plan adım 3, 5)
4. [Kritik] AC-4: Given liste, When "Sil" onaylanır, Then `repo.delete(id)` çağrılır ve kayıt listeden kalkar.
5. [Yüksek] AC-5: Given DB kaydı reddeder (ör. `23514` → `ValidationFailure`) veya ağ hatası, Then formda `userMessageOf(error)` görünür, form kapanmaz, girilen değer kalır; silme hatasında SnackBar'da kullanıcı mesajı görünür. `e.toString()` gösterilmez.
6. [Yüksek] AC-6: Tür çipi ve aralık çipi değişince yeni filtreyle liste yüklenir (`MeasurementFilter` `==`/`hashCode` ile family anahtarı).
7. [Yüksek] AC-7: `/takip/yeni` boş form, `/takip/:id` o kaydı dolu form açar; kayıt yoksa (başkasının veya silinmiş) "Ölçüm bulunamadı" görünür. `fetch(id)` 0 satırda `null` döner.
8. [Orta] AC-8: Liste yüklenirken gösterge, hata durumunda "Tekrar dene".
- AC-S1: Kullanıcı değişince sağlayıcılar yeniden kurulur (`currentUserIdProvider` izlenir); önceki kullanıcının ölçümü görünmez.
- AC-S2: Ölçüm değeri, not, tarih loglanmaz; `user_id` gönderilmez (BT3.2).

## Davranış sözleşmesi
| # | Durum | Dönen / sonuç | AC |
|---|---|---|---|
| 1 | Aktif gebelik, filtre (tür, aralık) | `list(type, from, to)` sonucu, en yeni önce | AC-1, AC-6 |
| 2 | Aktif gebelik yok | `[]`, `list` çağrılmaz | AC-2 |
| 3 | Liste hata | `ErrorState` + "Tekrar dene" → yeniden `list` | AC-8 |
| 4 | Yeni kayıt başarılı | `create(pregnancyId, input)`, liste yenilenir, `onSaved` | AC-3 |
| 5 | Düzenleme başarılı | `update(id, input)`, liste yenilenir, `onSaved` | AC-3 |
| 6 | Kaydetme hatası | `AsyncError`; formda kullanıcı mesajı, `onSaved` çağrılmaz | AC-5 |
| 7 | Silme onaylandı | `delete(id)`, liste yenilenir | AC-4 |
| 8 | Silme hatası | SnackBar'da kullanıcı mesajı | AC-5 |
| 9 | `/takip/:id`, kayıt yok | "Ölçüm bulunamadı" | AC-7 |
| 10 | Silme diyaloğunda "Vazgeç" | `delete` çağrılmaz (GC3.1 testi) | AC-4 |

## Test eşlemesi
| AC | Test | Dosya | Tür |
|---|---|---|---|
| AC-1, AC-2, AC-6, AC-S1 | filtre sınırları, gebelik yok, filtre eşitliği, kullanıcı değişimi | test/unit/measurements/measurements_controller_test.dart | U |
| AC-3, AC-5 | kaydet → fake'e doğru girdi, hata mesajı | test/widget/measurements/measurement_form_screen_test.dart | W |
| AC-4, AC-5, AC-6, AC-8 | boş, veri, hata, filtre, silme | test/widget/measurements/measurement_list_screen_test.dart | W |
| AC-3, AC-7 | rota: ekle → listeye dönüş, `:id` dolu form, bulunamadı | test/widget/app/measurement_route_test.dart | W |
| AC-5, AC-7 | gerçek istek: aralık dışı → `23514`; `fetch` başkasının kaydında `null` | yerel Supabase (günlük) | R |

## Kapsam dışı
- Kilo grafiği (GC3.2): `MeasurementListView.chart` boş bırakılır.
- Belirti günlüğü (BT3.5, paket S).

## Varsayımlar / karar notları
- Düzenlemede kayıt her zaman `fetch(id)` ile getirilir (plan "listeden bulunur, yoksa fetch"). Tek yol daha basit ve derin bağlantıda da çalışır.
- Varsayılan aralık "Son 30 gün", tür "Tümü".
- Ekranlar yönlendirmeyi kendileri yapmaz; router callback geçirir (`PregnancyEditScreen` kalıbı), böylece ekran testleri router'sız yapılır.
