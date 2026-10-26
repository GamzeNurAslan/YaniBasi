---
gorev: BT2.2
sahip: busra-tiras
dal: feature/bt2-gebelik-verisi
oncelik: yuksek
threat_model: done
test_katmanlari: [U]
etkilenen_dosyalar:
  - lib/features/pregnancy/domain/pregnancy.dart
  - lib/features/pregnancy/data/pregnancy_repository.dart
  - lib/features/pregnancy/presentation/active_pregnancy_controller.dart
  - test/fake/fake_pregnancy_repository.dart
---

# ATDD — BT2.2: Gebelik modeli, repository ve controller

Not: Büşra Tıraş'ın yerine, Meyrem'in isteğiyle Meyrem'in oturumunda yapıldı.

## Kabul ölçütleri
1. [Yüksek] AC-1: `Pregnancy.fromJson` tarihleri `CalendarDate` ile yerel gece yarısı okur; `toWriteJson` `yyyy-MM-dd` yazar, `id`/`user_id` göndermez; bilinmeyen `status` hata verir (U5).
2. [Kritik] AC-2: Repository hiçbir yazmada `user_id` göndermez; `select('*')` yok.
3. [Yüksek] AC-3: `create` çakışmasında (`23505`) mesaj "Zaten aktif bir gebelik kaydın var."
4. [Yüksek] AC-4: `end` yalnızca `completed`/`ended` kabul eder (aksi `ArgumentError`); `ended_on` `CalendarDate.format` ile yazılır.
5. [Yüksek] AC-5: Controller her işlemden sonra `fetchActive()` ile yeniden okur; `currentUserIdProvider` değişince yeniden kurulur.
- AC-S1: RLS yüzünden 0 satır güncellenirse sessiz başarı yok: `UnauthorizedFailure`.
- AC-S2: Hata `userMessageOf` ile gösterilir; tarih/gebelik verisi loglanmaz.

## Davranış sözleşmesi
| # | Durum | Dönen / hata | Yan etki | AC |
|---|---|---|---|---|
| 1 | Aktif gebelik var | `Pregnancy` | — | AC-1 |
| 2 | Aktif gebelik yok | `null` | — | AC-5 |
| 3 | `create`, zaten aktif var | `ConflictFailure('Zaten aktif bir gebelik kaydın var.')` | yok | AC-3 |
| 4 | `updateDates`/`end`, satır güncellenmedi | `UnauthorizedFailure` | yok | AC-S1 |
| 5 | `end(status: active)` | `ArgumentError` | yok | AC-4 |
| 6 | Oturum yok | controller `null`, repository çağrılmaz | — | AC-5 |
| 7 | Ağ hatası | `NetworkFailure` | yok | — |
| 8 | Aktif gebelik yokken `updateDates`/`end` | hiçbir şey yapılmaz | yok | — |
