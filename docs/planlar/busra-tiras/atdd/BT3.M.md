---
gorev: BT3.M
sahip: busra-tiras
dal: feature/bt3-olcum-modeli
oncelik: yuksek
threat_model: not-applicable   # saf model; veritabanına, ağa, log'a dokunmaz
test_katmanlari: [U]
etkilenen_dosyalar:
  - lib/features/measurements/domain/measurement.dart
  - test/unit/measurements/measurement_test.dart
---

# ATDD — BT3.M: Ölçüm modeli

> BT3.2 ATDD taslağından (2026-10-29, `feature/bt3-olcum-verisi`) model ölçütleri buraya ayrıldı (plan BT3.M "Amaç"). Repository ve yazma gövdesi BT3.2'de kalır.

## Persona ve hedef
Gamze (G3.2 seriler, GC3.1 liste, GC3.2 grafik) ve Büşra Tıraş (BT3.2 repository) aynı `Measurement` sınıfını kullanır. Model, RLS'yi (M3.1) beklemeden `main`'e girer ki bu işler hemen başlayabilsin.

## Kullanıcı hikâyesi
Ekip üyesi olarak ölçüm satırını tek bir modele çevirmek istiyorum; böylece liste, grafik ve repository aynı alanları kullansın.

## Kabul ölçütleri (öncelikli, Given/When/Then)
1. [Kritik] AC-1: Given dört türden birine ait satır (`id, pregnancy_id, type, measured_at, weight_kg, systolic_mmhg, diastolic_mmhg, pulse_bpm, glucose_mg_dl, glucose_context, note`; data-model §5.3), When `Measurement.fromJson`, Then alanlar doğru türde gelir: `measured_at` → `DateTime.parse(s).toLocal()` (an korunur); `weight_kg` `int` veya `double` gelse de `double?`; `type` → `MeasurementType.fromDb`; `glucose_context` → `GlucoseContext.fromDb` (null ise null); tansiyonda `pulse_bpm` isteğe bağlı; boş alanlar `null`.
2. [Kritik] AC-2: Given bilinmeyen `type` veya `glucose_context`, When `fromJson`, Then `ArgumentError`; sessizce varsayılana düşmez (testing-strategy U5).
3. [Yüksek] AC-3: Model Supabase'i ve Riverpod'u import etmez (plan kabul ölçütü 1); okunan anahtarlar data-model §5.3 kolon adlarıyla birebir aynı (plan kabul ölçütü 2).

## Davranış sözleşmesi
| # | Durum | Dönen değer / hata türü | Yan etki | Kullanıcı ne görür | AC |
|---|---|---|---|---|---|
| 1 | Geçerli satır (dört tür) | `Measurement` | — | (liste/grafik, GC3.1/GC3.2) | AC-1 |
| 2 | `weight_kg` tam sayı (`72`) | `72.0` | — | — | AC-1 |
| 3 | Bilinmeyen `type` / `glucose_context` | `ArgumentError` | — | (veri sözleşmesi bozuk) | AC-2 |

Kayıt yok, yetkisiz, ağ, çakışma, kısmi başarı, "hiçbir şey olmadı": uygulanmaz; model veritabanına gitmez. Bu durumlar BT3.2 sözleşmesindedir.

## Test eşlemesi
| AC | Test kimliği | Dosya | Tür |
|---|---|---|---|
| AC-1, AC-2 | U5 | test/unit/measurements/measurement_test.dart (dört tür, `num` → `double`, `toLocal`, bilinmeyen tür/bağlam) | birim |
| AC-3 | — | `/verify` kapı 10 (`supabase_flutter` yalnızca `data/`); test satırı data-model kolonlarıyla kurulur | statik |

Gidiş-dönüş (yazma gövdesi → `fromJson`) BT3.2'nin `measurement_write_json_test.dart` dosyasındadır, çünkü yazma gövdesi repository'de üretilir.

## Kapsam dışı
- Repository, `toWriteJson`, fake (BT3.2); seriler (G3.2).
