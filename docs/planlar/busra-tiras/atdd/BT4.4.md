---
gorev: BT4.4
sahip: busra-tiras
dal: feature/bt4-randevu-ekranlari
oncelik: yuksek
threat_model: done
test_katmanlari: [W, R]
etkilenen_dosyalar:
  - lib/features/appointments/presentation/appointment_actions_controller.dart
  - lib/features/appointments/presentation/appointment_questions_controller.dart
  - lib/features/appointments/presentation/appointments_screen.dart
  - lib/features/appointments/presentation/appointment_form_screen.dart
  - lib/features/appointments/presentation/appointment_detail_screen.dart
  - lib/app/router.dart
  - lib/app/placeholder_screen.dart
  - test/widget/appointments/appointments_screen_test.dart
  - test/widget/appointments/appointment_form_screen_test.dart
  - test/widget/appointments/appointment_detail_screen_test.dart
  - test/widget/app/app_smoke_test.dart
---

# ATDD — BT4.4: Randevu ve liste ekranlarını bağlama

## Persona ve hedef
Gebe kullanıcı randevusunu ekler, doktora soracağı soruları yazar, sorduklarını işaretler ve sıralar. Bu görev GC4.1 (liste, form, detay) ve BY4.1 (sorular) görünümlerini BT4.2 sağlayıcılarına bağlar ve `/randevular` rotalarını kurar. Hazırlık listesi ekranı GC4.3'e taşındı, kapsam dışı.

## Kabul ölçütleri (Given/When/Then)
1. [Kritik] AC-1: Given yaklaşan ve geçmiş randevular, When `/randevular` açılır, Then iki bölüm sırasıyla görünür. Yükleniyor, hata (tekrar dene) ve boş durumları vardır. Karta dokunmak `onOpen(id)`, "Randevu ekle" `onAdd` çağırır.
2. [Kritik] AC-2: Given aktif gebelik, When `/randevular/yeni` formunda başlık girilip kaydedilir, Then `create` aktif gebeliğin `pregnancyId`'siyle çağrılır ve `onSaved(yeniId)` gelir (router detaya gider).
3. [Kritik] AC-3: Given `/randevular/:id/duzenle`, When açılır, Then form kayıtlı değerlerle (durum korunarak) dolu gelir; kaydet → `update(id, …)` ve `onSaved(id)`. Kayıt yoksa (başkasının veya silinmiş) "Randevu bulunamadı." görünür, form görünmez.
4. [Kritik] AC-4: DB reddederse (`ValidationFailure`, `NetworkFailure`) form kalır, `userMessage` görünür, `onSaved` çağrılmaz.
5. [Kritik] AC-5: Detayda soru eklenir (`add`), "Soruldu" işaretlenir (`setAsked`), düzenlenir (`updateText`), silinir (`delete`), sıralanır (`reorder`). Her işlemden sonra liste repository'den yeniden okunur ve yeni durum görünür.
6. [Yüksek] AC-6: Sıralama hemen yeni sırada görünür (iyimser), sonra repository'den doğrulanır.
7. [Yüksek] AC-7: İptal edilmiş randevuda sorular salt okunurdur: ekleme alanı, düzenle/sil/sürükle yoktur, onay kutusu kapalıdır. Planlı ve tamamlanmış randevuda düzenlenebilir.
8. [Kritik] AC-8: Durum değiştirme (onaylı) `setStatus` çağırır. Liste, detay ve `nextAppointmentProvider` yenilenir. Silme (onaylı) `delete` çağırır, ardından `onDeleted` gelir (router listeye döner).
9. [Yüksek] AC-9: Soru veya randevu işlemi başarısız olursa `SnackBar` ile `userMessage` görünür ve ekran kapanmaz. Soru listesi yeniden okunur.
10. [Kritik] AC-10: Kaydet/sil/durum sonrası `upcomingAppointmentsProvider`, `pastAppointmentsProvider` ve `appointmentProvider` geçersiz kılınır. Liste ekranı yeniden açılınca yeni veri görünür.
11. [Yüksek] AC-11: Router: `/randevular` → liste, `/randevular/yeni` → ekleme formu, `/randevular/:id` → detay, `/randevular/:id/duzenle` → düzenleme formu. `yeni`, `:id`'den önce eşleşir.
- AC-S1: Başlık, doktor, yer, not ve soru metni loglanmaz. Hata metni yalnızca `userMessageOf` ile gösterilir.
- AC-S2: Ekranlar Supabase'i doğrudan çağırmaz (yalnızca repository/sağlayıcı). Başkasının randevu kimliği URL'ye yazılırsa `fetch` → `null` → "Randevu bulunamadı." görünür ve veri sızmaz (RLS).

## Davranış sözleşmesi
| # | Durum | Dönen / görünen | Yan etki | AC |
|---|---|---|---|---|
| 1 | Liste yükleniyor | gösterge | — | AC-1 |
| 2 | Liste hatası | `ErrorState` + "Tekrar dene" | tekrar → yeniden okur | AC-1 |
| 3 | Hiç randevu yok | "Henüz randevu eklemedin." | — | AC-1 |
| 4 | Yeni randevu kaydedildi | `onSaved(id)` | `create`, sağlayıcılar geçersiz | AC-2, AC-10 |
| 5 | Düzenleme kaydedildi | `onSaved(id)` | `update` | AC-3 |
| 6 | Olmayan/başkasının id'si | "Randevu bulunamadı." | — | AC-3, AC-S2 |
| 7 | Kaydetme DB hatası | form + `userMessage` | `onSaved` yok | AC-4 |
| 8 | Soru ekle / işaretle / düzenle / sil | yeni liste | ilgili repository çağrısı | AC-5 |
| 9 | Sırala [c, a, b] | hemen c, a, b | `reorder` | AC-6 |
| 10 | İptal edilmiş randevu | sorular salt okunur | — | AC-7 |
| 11 | Tamamla/iptal onaylandı | yeni rozet | `setStatus`, sağlayıcılar geçersiz | AC-8, AC-10 |
| 12 | Sil onaylandı | `onDeleted` | `delete` | AC-8 |
| 13 | Soru/durum/sil hatası | `SnackBar(userMessage)` | sorular yeniden okunur | AC-9 |

## Test eşlemesi
| AC | Test | Tür |
|---|---|---|
| AC-1, AC-10 | `test/widget/appointments/appointments_screen_test.dart` | W |
| AC-2, AC-3, AC-4 | `test/widget/appointments/appointment_form_screen_test.dart` | W |
| AC-5…AC-9 | `test/widget/appointments/appointment_detail_screen_test.dart` (W6) | W |
| AC-11 | `test/widget/app/app_smoke_test.dart` (Randevular sekmesi gerçek ekran) | W |
| Kabul "uygulama yeniden açılınca hepsi yerinde" | yerel Supabase'de gerçek istekle: randevu + iki soru ekle, işaretle, sırala; yeni sağlayıcı kapsamıyla yeniden oku (günlükte sonuç, dosya silinir) | R |

## Kararlar
- Kaydetmeden sonra yeni randevu detayına gidilir (sorular orada eklenir); düzenlemeden sonra detaya dönülür.
- Soru işlemleri için `AppointmentQuestionsController` (`kod-kaliplari §5` parametreli Notifier kalıbı) kullanılır. Bu controller iyimser sıralama için listeyi kendi tutar ve her işlemden sonra repository'den yeniden okur. Hata yeniden fırlatılır, ekran `SnackBar` gösterir. BT4.2'deki `appointmentQuestionsProvider` da geçersiz kılınır (BT5.1 onu kullanabilir).
- `AppointmentDetailView` soru bölümünü sınırlı yükseklik ister: ekran `SizedBox` ile ekran yüksekliğinin %70'ini (en az 360) verir.
- Bildirim izni (`notificationsDenied`) M5.x'te bağlanır; burada `false` kalır.
- `PlaceholderScreen` artık hiçbir rotada kullanılmıyor, silinir.
