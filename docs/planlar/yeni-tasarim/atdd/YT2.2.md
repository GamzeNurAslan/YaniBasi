# ATDD: YT2.2 — Özel bileşenler

Plan: [plan.md §6 YT2.2](../plan.md). Yalnızca görünüm.

## Kabul ölçütleri

- `tickColors(weeks)`: 0 → hepsi silik; 1 → ilk çentik kil; 24 → 23 çam + 1 kil + 16 silik; 40 → son çentik kil; 45 → hepsi çam.
- `WeekRing`: ortada `child`, `Semantics('40 haftanın N. haftası')`, varsayılan 228.
- `ValueText`: değer + soluk birim, sağlık değeri renklendirilmez.
- `SeverityBars`: 5 çubuk, dolu sayısı = seviye (`deep`), boş `pebble`; `onDark` beyaz; renk ölçeği yok.
- `DateBox`: ay `trUpper` ("ARA"), gün, gün adı ("Per"); `dim` ay `muted`; `compact` gün adı yok; genişlik 56.
- `StepProgress`: `<= current` çam, diğerleri `stone`, geçerli etiket çam.
- `BigCircleButton`: dokunma, `running` koyu zemin + nabız; "hareketi azalt" açıkken sabit.

## Davranış sözleşmesi

| Durum | Sonuç |
|---|---|
| `weeks` 0 / >40 | hepsi silik / hepsi çam |
| Hareketi azalt | `BigCircleButton` nabız atmaz, `pumpAndSettle` biter |
| 360×640, ölçek 1.3 | taşma yok (halka içeriği 1.15'te sınırlı) |

## Tehdit modeli
Veri/auth/log yok.

## Karar notu
`SeverityBars` çekirdekte `severityLabel` (features) import etmez; ekran okuyucu etiketi `semanticLabel` parametresiyle gelir (varsayılan "Şiddet N / 5").
