---
gorev: BT3.1
sahip: busra-tiras
dal: feature/bt3-olcum-tablosu
oncelik: yuksek
threat_model: done
test_katmanlari: [U, R]
etkilenen_dosyalar:
  - supabase/migrations/<zaman>_create_health_measurements.sql
  - test/unit/measurements/measurement_limits_sync_test.dart
---

# ATDD — BT3.1: `health_measurements` tablosu

## Kabul ölçütleri
1. [Kritik] AC-1: Given temiz veritabanı, When `supabase db reset`, Then migration hatasız uygulanır ve mevcut pgTAP testleri (42) yeşil kalır.
2. [Yüksek] AC-2: Kolonlar, türler, kısıtlar ve indeksler [data-model §5.3](../../../data-model.md#53-health_measurements-tek-tablo-türe-özgü-kolonlar) ile birebir aynıdır; tansiyonda `pulse_bpm` isteğe bağlıdır.
3. [Yüksek] AC-3: Migration'daki beş aralık ve not sınırı `MeasurementLimits` (G3.1) ile aynıdır; eşleşme testi bunu doğrular, biri değişirse test kırılır.
- AC-S1 [Kritik]: Tablo kilitli: RLS açık, `anon` ve `authenticated` için hiçbir GRANT yok (yetki ve politika `rls_health_measurements` migration'ında, M3.1).
- AC-S2 [Kritik]: `user_id` istemciden gelmez (`default auth.uid()`); ölçüm başka kullanıcının gebeliğine bağlanamaz: bileşik FK `(pregnancy_id, user_id) → pregnancies(id, user_id)`, `on delete cascade`.
- AC-S3: Not en fazla 500 karakter (`char_length`); sağlık değerleri veritabanında yorumlanmaz, aralıklar yalnızca giriş makullüğü içindir.

## Davranış sözleşmesi
| # | Durum | Dönen / hata | AC |
|---|---|---|---|
| 1 | Migration uygulanır | tablo oluşur, RLS açık, `updated_at` trigger'ı bağlı | AC-1 |
| 2 | `anon`/`authenticated` erişimi | `42501` (GRANT yok; M3.1 testlerinde) | AC-S1 |
| 3 | Aralık dışı değer / tür-şekil uyumsuz / `systolic <= diastolic` / 500+ karakter not | `23514` | AC-2, AC-S3 |
| 4 | Başkasının `pregnancy_id`'si / olmayan gebelik | `23503` | AC-S2 |
| 5 | Gebelik silinir | ölçümler de silinir (cascade) | AC-S2 |
| 6 | `MeasurementLimits` ile SQL ayrışır | eşleşme testi kırılır | AC-3 |

Davranış testleri (R1–R16, satır 2–5) Meyrem'in M3.1 görevindedir; bu PR tabloyu ve eşleşme testini getirir. Satır 1 ve 3 yerelde elle de denendi (günlük).

## Test eşlemesi
| AC | Test kimliği | Dosya | Tür |
|---|---|---|---|
| AC-1 | — | `supabase db reset && supabase test db` | veritabanı |
| AC-3 | U3 | test/unit/measurements/measurement_limits_sync_test.dart | birim |
| AC-2, AC-S1–S3 | R | M3.1: `supabase/tests/database/040-health-measurements.test.sql` | pgTAP |

## Kapsam dışı
- GRANT, politikalar ve yetkilendirme testleri (M3.1).
- Model, repository (BT3.2).
