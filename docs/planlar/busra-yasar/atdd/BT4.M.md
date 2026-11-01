---
gorev: BT4.M
sahip: busra-yasar
dal: feature/bt4-randevu-modeli
oncelik: yuksek
threat_model: not-applicable
test_katmanlari: [U]
etkilenen_dosyalar:
  - lib/features/appointments/domain/appointment.dart
  - lib/features/appointments/domain/appointment_question.dart
  - test/unit/appointments/appointment_test.dart
  - test/unit/appointments/appointment_question_test.dart
---

# ATDD — BT4.M: Randevu ve soru modelleri

threat_model: not-applicable — yalnızca saf Dart modelleri; Supabase, log, ağ ve rıza yok. Veri erişimi ve RLS BT4.1 / BT4.2 / BT4.3'tedir.

## Persona ve hedef
Randevu ve soru ekranlarını yazan ekip (BY4.1, GC4.1, BT4.2). Modeller RLS beklemeden birleşir (plan.md BT4.M).

## Kullanıcı hikâyesi
Geliştirici olarak sabit modeller istiyorum; böylece görünümler ve repository aynı tiplerle çalışsın.

## Kabul ölçütleri
1. [Kritik] AC-1: Given `scheduled_at` UTC olarak gelen satır, When `Appointment.fromJson`, Then `scheduledAt` yerel saattir (`isUtc == false`).
2. [Kritik] AC-2: Given `DateTime(2026,11,12,14)` yerel, When `AppointmentInput.toWriteJson` → `fromJson`, Then aynı yerel saat (14:00).
3. [Yüksek] AC-3: Bilinmeyen `status` `ArgumentError` fırlatır; sessizce varsayılana düşmez.
4. [Yüksek] AC-4: İsteğe bağlı alanlar (`doctor_name`, `location`, `notes`, `reminder_offset_minutes`) `null` gelebilir.
5. [Yüksek] AC-5: `AppointmentQuestion.fromJson` tüm kolonları okur (`answer_note` null olabilir); `position` int.
6. [Orta] AC-6: `toWriteJson` `id`, `user_id`, `created_at`, `updated_at` göndermez; `status` yazılır.
7. [Orta] AC-7: Modeller Supabase/Riverpod import etmez.

## Davranış sözleşmesi
| # | Durum | Dönen | Yan etki | Kullanıcı | AC |
|---|---|---|---|---|---|
| 1 | Geçerli satır | model | — | — | AC-1,4,5 |
| 2 | Bilinmeyen `status` | `ArgumentError` | — | — | AC-3 |
| 3 | Zorunlu alan eksik/yanlış tip | `TypeError` (cast) | — | — | AC-3 |
Kayıt yok, yetki, ağ, çakışma, kısmi başarı ve "hiçbir şey olmadı" satırları uygulanmaz: modeller G/Ç yapmaz (repository BT4.2'dedir).

## Test eşlemesi
| AC | Kimlik | Dosya | Tür |
|---|---|---|---|
| AC-1..4, 6 | U5 | test/unit/appointments/appointment_test.dart | birim |
| AC-5 | U5 | test/unit/appointments/appointment_question_test.dart | birim |

## Kapsam dışı
Repository, controller, görünümler, `AppointmentQuestionInput`.

## Varsayımlar
- `AppointmentInput.toWriteJson` eklendi (plan "yazma için" diyor; BT4.2 JSON'u yeniden yazmasın). Alan adları migration kolonlarıyla birebir.
- `AppointmentStatus` adları DB değerleriyle aynı olduğundan `byName` kullanılır (kalıp §3).
