---
gorev: BT7.H1
sahip: busra-tiras
dal: feature/bt7-olcum-kaynagi
oncelik: yüksek
threat_model: done
test_katmanlari: [R, U]
---

# ATDD — BT7.H1: Ölçümlerde kaynak ve tekrar kısıtı

## Kabul ölçütleri
1. [Kritik] AC-1: Aynı Health Connect kaydı (`external_id`) aynı kullanıcıya ikinci kez eklenemez; veritabanı `23505` ile reddeder.
2. [Kritik] AC-2: Uygulama bu reddi hata saymaz: `importFromHealthConnect` `false` döner; eklenince `true`.
3. [Yüksek] AC-3: Var olan ve elle girilen ölçümler `source = 'manual'`, `external_id` boş.
4. [Yüksek] AC-4: Kaynak ile kimlik birlikte tutarlı: Health Connect kaydı kimliksiz, elle kayıt kimlikli olamaz; bilinmeyen kaynak, boş ya da 200 karakterden uzun kimlik reddedilir.
5. [Yüksek] AC-6: Kısıtlar dört türde (kilo, tansiyon, kan şekeri, nabız) aynı çalışır; tür-şekil kısıtı Health Connect kayıtlarında da geçerli (ör. bağlamsız kan şekeri reddedilir).
6. [Orta] AC-5: Düzenleme kaynağı değiştirmez (`update` gövdesinde `source`/`external_id` yok).
- AC-S1: Tekrar kısıtı kullanıcı başınadır: B'nin aynı kimlikli kaydı çakışma üretmez, A'nın kaydının varlığı B'ye sızmaz; B kimlikle arayınca yalnızca kendi satırını görür.
- AC-S2: `user_id` istemciden gönderilmez; başka hatalar (ör. yetki `42501`) yutulmaz.
- AC-S3: Yetki ve politikalar değişmez (tablo düzeyinde `grant`, R1–R16 `040-health-measurements.test.sql`).

## Davranış sözleşmesi
| Durum | Veritabanı | `importFromHealthConnect` | AC |
|---|---|---|---|
| Yeni kayıt | eklenir | `true` | AC-2 |
| Aynı kullanıcıda aynı `external_id` | `23505` | `false` | AC-1, AC-2 |
| Başka kullanıcıda aynı `external_id` | eklenir | `true` | AC-S1 |
| Yetki hatası | `42501` | `UnauthorizedFailure` | AC-S2 |
| Kaynak/kimlik tutarsız | `23514` | `ValidationFailure` | AC-4 |

## Test eşlemesi
AC-1, AC-3, AC-4, AC-6, AC-S1: `supabase/tests/database/045-health-measurements-source.test.sql`. AC-2, AC-5, AC-S2: `test/unit/measurements/measurement_import_test.dart`. AC-S3: `040-health-measurements.test.sql` (değişmedi, geçiyor). Gerçek yerel Supabase denemesi: günlükte.
