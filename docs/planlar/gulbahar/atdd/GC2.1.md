---
gorev: GC2.1
sahip: gulbahar
dal: feature/gc2-gebelik-karti
oncelik: yuksek
threat_model: not-applicable
test_katmanlari: [W]
etkilenen_dosyalar:
  - lib/features/pregnancy/presentation/pregnancy_progress_card.dart
  - lib/features/home/presentation/home_screen.dart
  - test/widget/pregnancy/pregnancy_progress_card_test.dart
  - test/widget/home/home_screen_test.dart
---

# ATDD — GC2.1: Gebelik ilerleme kartı

Not: Gülbahar'ın işi Meyrem'in isteğiyle Claude Code tarafından yapıldı.

threat_model: not-applicable — veri almayan, yalnızca `GestationalAge` gösteren görünüm; ağ, yazma ve log yok.

## Kabul ölçütleri
1. [Kritik] AC-1: Değerler `GestationalAge`'den okunur, kartta hesap yok (hafta/gün/trimester/TDT/kalan gün).
2. [Kritik] AC-2: 24+3 → "24 hafta 3 gün", "2. trimester", "Tahmini doğuma N gün", "Tahmini doğum tarihi: 18 Şubat 2027" + kaynak metni.
3. [Yüksek] AC-3: TDT günü → "Tahmini doğum tarihi bugün" ("0 gün" yok).
4. [Yüksek] AC-4: TDT geçmiş (≤ 42 hafta) → "Tahmini tarih 3 gün önceydi."; negatif sayaç görünmez.
5. [Yüksek] AC-5: 42 hafta sonrası → ana satırda hafta sayısı yerine durum metni, `InfoBanner` uyarısı.
6. [Orta] AC-6: İlerleme çubuğu `gaDays/280` (0–1 arası), `Semantics` etiketi; `Disclaimers.estimate` görünür.
7. [Orta] AC-7: 1,3 yazı ölçeğinde taşma yok; renkler yalnızca tema rollerinden.

## Davranış sözleşmesi
| # | Durum | Görünen | AC |
|---|---|---|---|
| 1 | Normal (0+0 … 41+x) | hafta/gün, trimester, kalan gün, TDT + kaynak | AC-2 |
| 2 | TDT günü | "Tahmini doğum tarihi bugün" | AC-3 |
| 3 | TDT geçti | "Tahmini tarih {n} gün önceydi." | AC-4 |
| 4 | > 42 hafta | durum metni + uyarı kutusu | AC-5 |
| 5 | Gebelik başlamadı (gaDays < 0) | 0 hafta 0 gün, çubuk 0 | AC-6 |

Ağ/yetki/çakışma/kısmi başarı satırları uygulanmaz: görünüm veri çekmez. Yükleniyor/hata durumunu `HomeScreen`'de `AsyncValueView` karşılar (G2.2).

## Test eşlemesi
| AC | Dosya | Tür |
|---|---|---|
| AC-1…7 | test/widget/pregnancy/pregnancy_progress_card_test.dart | W |
| entegrasyon | test/widget/home/home_screen_test.dart | W4 |

## Kapsam dışı
Takvim ekranı (GC2.2; rota yok → `onOpenCalendar` null), haftalık içerik kartı (GC2.3).

## Varsayımlar
- 42 hafta sonrası ana satır: "42 haftayı geçti" (plan "durum metni" diyor, metin belirtmiyor).
- `onOpenWeek` → `/ana-sayfa/hafta/<weeks>` (rota BY2.2'de var); 42'den büyükse 42'ye sabitlenir.
