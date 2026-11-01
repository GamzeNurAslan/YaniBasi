---
gorev: BT3.2
sahip: busra-tiras
dal: feature/bt3-olcum-verisi
oncelik: yuksek
threat_model: done
test_katmanlari: [U, R]
etkilenen_dosyalar:
  - lib/features/measurements/domain/measurement.dart
  - lib/features/measurements/data/measurement_repository.dart
  - test/fake/fake_measurement_repository.dart
  - test/unit/measurements/measurement_test.dart
  - test/unit/measurements/measurement_write_json_test.dart
---

# ATDD — BT3.2: Ölçüm modeli ve repository

> Taslak 2026-10-29'da M3.1 ve BY3.1'den önce yazıldı.
> **Güncellendi: 2026-11-01** — BY3.1 birleşti; `MeasurementInput` alan adları bu dosyayla birebir aynı, değişiklik gerekmedi. M3.1 hâlâ açık: R satırları (gerçek istek) M3.1 birleşince denenir, PR ondan sonra birleşir.
> Not: tansiyonda `pulse_bpm` isteğe bağlı olduğu için yazma gövdesinde `blood_pressure` için de gönderilir (data-model §5.3).

## Persona ve hedef
Ayşe (gebe kullanıcı) kilo, tansiyon, nabız ve kan şekeri değerlerini kaydeder, düzeltir ve siler. Bu görev ekranların (BT3.3) ve grafiğin (G3.2, GC3.2) kullanacağı veri katmanını kurar; başkasının verisine erişim yoktur, sağlık değeri hiçbir yere loglanmaz.

## Kullanıcı hikâyesi
Gebe kullanıcı olarak ölçümlerimin güvenle kaydedilip doğru sırayla geri gelmesini istiyorum; böylece listede ve grafikte değişimi görebileyim.

## Kabul ölçütleri (öncelikli, Given/When/Then)
1. [Kritik] AC-1: Given dört türden birine ait `health_measurements` satırı (`id, pregnancy_id, type, measured_at, weight_kg, systolic_mmhg, diastolic_mmhg, pulse_bpm, glucose_mg_dl, glucose_context, note`), When `Measurement.fromJson`, Then bütün alanlar doğru türde gelir: `measured_at` → `DateTime.parse(s).toLocal()`; `weight_kg` `int` veya `double` gelse de `double?`; `type` → `MeasurementType.fromDb`; `glucose_context` → `GlucoseContext.fromDb` (null ise null); boş alanlar `null`. (plan BT3.2.1, kod-kaliplari §3)
2. [Kritik] AC-2: Given bilinmeyen `type` veya `glucose_context`, When `fromJson`, Then `ArgumentError` fırlar; sessizce varsayılana düşmez. (testing-strategy U5)
3. [Kritik] AC-3: Given `MeasurementInput`, When yazma gövdesi üretilir, Then yalnızca türe ait kolonlar dolu, diğer dört değer kolonu ve `glucose_context` **açıkça `null`** (anahtar var, değer `null`); `type` = `dbValue`; `measured_at` = `measuredAt.toUtc().toIso8601String()`; `note` girdideki gibi; `id`, `user_id`, `created_at`, `updated_at` **yok**. Tür değiştirilerek güncellenirse eski türün değeri `null`'a çekilir. (plan BT3.2.2)
4. [Yüksek] AC-4: Given kayıtlar, When `list()`, Then en fazla `limit` (varsayılan 100) satır, `measured_at` azalan sırada gelir; `type` verilirse `eq('type', type.dbValue)`; `from`/`to` verilirse `gte`/`lte('measured_at', x.toUtc().toIso8601String())`; sorguda `select('*')` yok, kolonlar açıkça yazılı. (plan BT3.2.2, kabul ölçütleri)
5. [Yüksek] AC-5: Given `create(pregnancyId:, input:)`, When çağrılır, Then gövde AC-3'teki yazma gövdesi + `pregnancy_id`'dir; `user_id` gönderilmez (DB varsayılanı `auth.uid()`).
6. [Yüksek] AC-6: Given `update(id:, input:)` veya `delete(id)`, When RLS yüzünden (başkasının veya olmayan kaydı) 0 satır etkilenir, Then `UnauthorizedFailure` fırlar; sessiz başarı yok. (`PregnancyRepository._update` kalıbı)
7. [Yüksek] AC-7: Bütün Supabase çağrıları `guardSupabase` içinde; DB hataları `AppFailure`'a dönüşür: `23514`/`23503` → `ValidationFailure`, `42501` → `UnauthorizedFailure`, ağ → `NetworkFailure`. (kod-kaliplari §4, §6)
8. [Orta] AC-8: `measurementRepositoryProvider` `supabaseClientProvider`'dan kurulur; `FakeMeasurementRepository` `implements MeasurementRepository` ile `test/fake/` altında, `errorToThrow` ve `gate` ile (diğer fake'lerle aynı kalıp).
- AC-S1 [Kritik] (tehdit modeli): Ölçüm değeri, not, tarih veya kullanıcı kimliği `print`/`debugPrint`/`log` ile yazılmaz; hata mesajı kullanıcıya `userMessageOf` ile gider, `e.toString()` ile değil. (CLAUDE.md kural 6)
- AC-S2 [Kritik]: İstemci `user_id` göndermez; başka kullanıcının gebeliğine ölçüm eklemek veya kendi ölçümünü oraya taşımak DB'de `23503` ile reddedilir (bileşik FK, BT3.1) ve `ValidationFailure` olur. Yetki matrisi M3.1'in pgTAP testlerindedir.
- AC-S3: Okuma başkasının satırını döndürmez (RLS, M3.1); boş liste "kayıt yok" ile aynı görünür, bu yüzden gerçek istek denemesinde sahibinin satırının var olduğu ayrıca doğrulanır.

## Davranış sözleşmesi
| # | Durum | Dönen değer / hata türü | Yan etki | Kullanıcı ne görür (BT3.3) | AC |
|---|---|---|---|---|---|
| 1 | `list()` happy path | `List<Measurement>`, `measured_at` azalan, ≤ 100 | — | liste | AC-1, AC-4 |
| 2 | `list()` kayıt yok | `[]` | — | boş durum | AC-4 |
| 3 | `create` / `update` happy path | `void` | satır eklenir/güncellenir | listeye dönülür | AC-3, AC-5 |
| 4 | Aralık dışı / şekil uyumsuz değer (form atlatılırsa) | `23514` → `ValidationFailure` | yazılmaz | kullanıcı dostu mesaj | AC-7 |
| 5 | Başkasının / olmayan `pregnancy_id` | `23503` → `ValidationFailure` | yazılmaz | kullanıcı dostu mesaj | AC-S2 |
| 6 | Oturum yok / GRANT yok | `42501` → `UnauthorizedFailure` | — | oturum mesajı | AC-7 |
| 7 | `update`/`delete` 0 satır (başkasının veya silinmiş kayıt) | `UnauthorizedFailure` | — | hata mesajı, "kaydedildi" denmez | AC-6 |
| 8 | Ağ / Supabase erişilemez | `NetworkFailure` | — | bağlantı mesajı | AC-7 |
| 9 | Bilinmeyen `type`/`glucose_context` satırı | `ArgumentError` | — | (veri sözleşmesi bozuk) | AC-2 |

Kısmi başarı: yok; her işlem tek istektir.
Hiçbir şey olmadı ama hata yok: `update`/`delete` sonucu `.select('id')` ile okunur, boşsa satır 7.
Boş sonuç ↔ yetkisizlik: `authenticated` için başkasının satırı 0 satır döner (satır 2 ile aynı görünür); `anon` için `42501` (satır 6). Gerçek istek denemesinde sahibinin satırının var olduğu doğrulanır.
Çakışma (`23505`): tabloda unique kısıt yok; uygulanmaz.

## Test eşlemesi
| AC | Test kimliği | Dosya | Tür |
|---|---|---|---|
| AC-1, AC-2 | U5 | test/unit/measurements/measurement_test.dart (dört türün `fromJson`'u, `num` → `double`, `toLocal`, bilinmeyen tür/bağlam → `ArgumentError`) | birim |
| AC-3, AC-5 | U5 | test/unit/measurements/measurement_write_json_test.dart (dört tür; tür değişince diğer kolonlar `null`; UTC ISO; yasaklı anahtarlar yok) | birim |
| AC-7 | U6 | test/unit/core/app_failure_test.dart (mevcut; kod eşlemesi değişmez) | birim |
| AC-4, AC-6, AC-S2, AC-S3 | R | `/supabase-check` gerçek istek: yerel Supabase'de M3.1 politikalarıyla list/sıra/limit/filtre, create, update 0 satır, B'nin gebeliği → `23503` | veritabanı |
| AC-S1 | — | `/verify` kapı 9 (log kuralı) | statik |
| AC-8 | — | fake'i kullanan BT3.3 testleri; `flutter analyze` (`implements` eksik metodu yakalar) | statik |

## Kapsam dışı
- `MeasurementInput` ve doğrulamalar (BY3.1); form ve liste ekranları, controller'lar (BT3.3); `fetch(String id)` (BT3.3 adım 5'te eklenir).
- RLS politikaları ve pgTAP testleri (M3.1); grafik serileri (G3.2).

## Varsayımlar
- Yazma gövdesi testten erişilebilsin diye `@visibleForTesting static Map<String, dynamic> toWriteJson(MeasurementInput)` olarak yazılır (plan `_toWriteJson` diyor; repository'ler `SupabaseClient` ile birim testlenmediği için gövde ayrı test edilir).
- `note` repository'de değiştirilmez (kırpma/boşu `null` yapma BY3.1 formunun işi).
- `limit` için üst sınır zorlanmaz; varsayılan 100 ve çağıranlar daha büyüğünü vermez (plan "liste sınırlı (100)").
- Plan `test/fakes/` diyor; projedeki klasör `test/fake/`, oraya yazılır.

## Bilinmeyenler
- BY3.1'in `MeasurementInput` alan adları planla aynı mı (birleşince kontrol edilir).
- M3.1'in GRANT'ı `update` için kolon kısıtlaması getiriyor mu (getirirse yazma gövdesi buna uyar).

## Sorular ve cevaplar (kaynaklı)
1. `measured_at` nasıl okunur/yazılır? → Okurken `DateTime.parse(s).toLocal()`, yazarken `toUtc().toIso8601String()` (kod-kaliplari §3, plan BT3.2).
2. `weight_kg` neden `num`? → `numeric(5,2)` JSON'da `72` veya `72.5` gelebilir; `(json['weight_kg'] as num?)?.toDouble()` (plan BT3.2.1).
3. Tür değişince ne olur? → Diğer kolonlar açıkça `null` gönderilir, aksi hâlde şekil kısıtı `23514` verir veya eski değer kalır (plan BT3.2.2, data-model §5.3).
4. Liste kaç kayıt? → Varsayılan 100, `measured_at` azalan (plan BT3.2 kabul ölçütü, kod-kaliplari §4).
