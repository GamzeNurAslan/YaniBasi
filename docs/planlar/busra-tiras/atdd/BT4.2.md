---
gorev: BT4.2
sahip: busra-tiras
dal: feature/bt4-randevu-verisi
oncelik: yuksek
threat_model: done
test_katmanlari: [U, R]
etkilenen_dosyalar:
  - lib/features/appointments/data/appointment_repository.dart
  - lib/features/appointments/data/appointment_question_repository.dart
  - lib/features/appointments/presentation/appointments_providers.dart
  - test/fake/fake_appointment_repository.dart
  - test/fake/fake_appointment_question_repository.dart
  - test/unit/appointments/appointments_providers_test.dart
  - test/unit/appointments/fake_appointment_repositories_test.dart
---

# ATDD — BT4.2: Randevu ve soru verisi

## Persona ve hedef
Gebe kullanıcı randevularını ve doktora soracağı soruları kaydeder. Bu görev veri katmanını ve sağlayıcıları kurar. Ekranlar BT4.3'te, hatırlatma senkronu M5.x'te, ana sayfa kartı G4.2'de bunları kullanır. Modeller BT4.M'den (main'de), yetkiler M4.1'den (main'de) gelir.

## Kabul ölçütleri (Given/When/Then)
1. [Kritik] AC-1: Given yerel `DateTime(2026,11,12,14)` ile kaydedilen randevu, When geri okunur, Then `scheduledAt` yerel saattir ve 14:00'tür; DB'ye UTC (`Z`) yazılmıştır. (plan ölçütleri 1–2)
2. [Kritik] AC-2: `listUpcoming(now)` yalnızca `scheduled_at >= now` olanları artan sırada döndürür; `listPast(now, limit)` `< now` olanları azalan sırada, en fazla `limit` (varsayılan 50) döndürür.
3. [Kritik] AC-3: `create(input)` yeni satırın `id`'sini döndürür; `user_id` gönderilmez.
4. [Kritik] AC-4: Başkasının randevusu: `fetch` → `null`; `update`/`setStatus`/`delete` → `UnauthorizedFailure` (RLS satırı gizler, sessiz başarı yok). Sorular için de aynısı.
5. [Yüksek] AC-5: `add` soruyu `position` = mevcut en büyük + 1 ile ekler (ilk soru 0). `list` `position` artan döner.
6. [Yüksek] AC-6: `reorder(ids)` her satırın `position`'ını listedeki indeksine çeker; sonra `list` bu sırayla gelir.
7. [Yüksek] AC-7: `updateText`, `updateAnswerNote` (`null` ile temizlenir), `setAsked` yalnızca ilgili kolonu değiştirir.
8. [Yüksek] AC-8: DB kısıtı (boş başlık, 501 karakter soru) → `ValidationFailure`; kullanıcıya `userMessage`.
9. [Kritik] AC-9: Sağlayıcılar `currentUserIdProvider`'ı izler; kullanıcı değişince yeniden kurulur, önceki kullanıcının verisi kalmaz.
10. [Yüksek] AC-10: `upcomingAppointmentsProvider` / `pastAppointmentsProvider` `now`'ı `clockProvider`'dan alır. `nextAppointmentProvider` yaklaşanlar içinden ilk `planned` olanı, yoksa `null` döndürür (iptal/tamamlanan atlanır).
11. [Orta] AC-11: `appointmentProvider(id)` ve `appointmentQuestionsProvider(appointmentId)` ilgili repository çağrısını parametreyle yapar; hata `AsyncError` olur.
- AC-S1: Randevu başlığı, doktor, yer, not ve soru metni loglanmaz (`print`/`log` yok).
- AC-S2: Kolonlar açık yazılır (`select('*')` yok); `user_id` istemciden gelmez.

## Davranış sözleşmesi
| # | Durum | Dönen | Yan etki | Kullanıcı | AC |
|---|---|---|---|---|---|
| 1 | Kendi randevusu, 14:00 yerel | `Appointment(scheduledAt: 14:00 yerel)` | DB'de UTC | — | AC-1 |
| 2 | Yaklaşan/geçmiş karışık | ayrık listeler, doğru sıra | — | — | AC-2 |
| 3 | `create` | yeni `id` | satır eklenir | — | AC-3 |
| 4 | Başkasının `fetch` | `null` | — | "bulunamadı" (BT4.3) | AC-4 |
| 5 | Başkasının `update`/`setStatus`/`delete` | `UnauthorizedFailure` | yok | `userMessage` | AC-4 |
| 6 | Boş başlık / uzun soru | `ValidationFailure` | yok | `userMessage` | AC-8 |
| 7 | İlk soru, sonraki soru | `position` 0, 1 | — | — | AC-5 |
| 8 | `reorder([c, a, b])` | `list` → c, a, b | `position` 0,1,2 | — | AC-6 |
| 9 | Ağ yok | `NetworkFailure` (`guardSupabase`) | yok | `userMessage` | AC-8 |
| 10 | Kullanıcı A → B | sağlayıcı yeniden okur | A verisi atılır | — | AC-9 |
| 11 | Yaklaşan ilk randevu iptal | `next` = sonraki `planned` | — | — | AC-10 |
| 12 | Hiç yaklaşan yok | `next` = `null` | — | "Yaklaşan randevun yok" (G4.2) | AC-10 |

## Test eşlemesi
| AC | Test | Tür |
|---|---|---|
| AC-1…AC-8 | geçici gerçek istek denemesi (yerel Supabase, iki kullanıcı; günlükte sonuç, dosya silinir) | R |
| AC-9…AC-11 | `test/unit/appointments/appointments_providers_test.dart` | U |
| AC-5, AC-6 (fake davranışı gerçekle aynı) | `test/unit/appointments/fake_appointment_repositories_test.dart` | U |
| RLS matrisi | M4.1 pgTAP (`supabase test db`) | pgTAP |

## Kararlar
- `create(AppointmentInput input)`: plan `create({pregnancyId, input})` diyordu, ama BT4.M'de `AppointmentInput` `pregnancyId`'yi zaten taşıyor ve `toWriteJson` yazıyor. İki ayrı kaynak çelişebilirdi; tek kaynak `input.pregnancyId`.
- Fake'ler `test/fake/` altında (plan `test/fakes/` yazıyor; repodaki mevcut klasör `test/fake/`).
- `reorder` tek tek `update`: plan böyle istiyor; soru sayısı az (≤ birkaç düzine). Bir satır güncellenemezse `UnauthorizedFailure`, önceki satırlar güncellenmiş kalabilir; ekran listeyi yeniden okur.
- Yaklaşan/geçmiş tüm gebelikleri kapsar (RLS kullanıcıya sınırlar); aktif gebeliğe filtre plan kapsamında değil.
