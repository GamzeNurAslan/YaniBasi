---
gorev: GC2.2
sahip: gulbahar
dal: feature/gc2-gebelik-takvimi
oncelik: yuksek
threat_model: not-applicable
test_katmanlari: [W]
etkilenen_dosyalar:
  - lib/features/pregnancy/presentation/pregnancy_calendar_view.dart
  - lib/features/pregnancy/presentation/pregnancy_calendar_screen.dart
  - lib/app/router.dart
  - test/widget/pregnancy/pregnancy_calendar_view_test.dart
  - test/widget/pregnancy/pregnancy_calendar_screen_test.dart
---

# ATDD — GC2.2: Gebelik takvimi

Not: Gülbahar'ın işi Meyrem'in isteğiyle Claude Code tarafından yapıldı.

threat_model: not-applicable — veri yazmayan, yalnızca hafta numarası gösteren ekran; log yok.

## Kabul ölçütleri
1. [Kritik] AC-1: 1–40. haftalar 5 sütunlu ızgarada, "1./2./3. trimester" başlıklarıyla (1–13, 14–27, 28–40; `GestationalAge.trimester` sınırlarıyla aynı) gösterilir.
2. [Kritik] AC-2: Vurgulu hafta ana sayfa kartıyla aynıdır (`age.weeks`); `currentWeek: 24` → 24 vurgulu, erişilebilirlik etiketi "Bu hafta".
3. [Kritik] AC-3: Bir haftaya dokunmak `onOpenWeek(hafta)` çağırır; ekranda `/ana-sayfa/hafta/<hafta>` açılır.
4. [Yüksek] AC-4: Geçmiş haftalar soluk (paper zemin), gelecek haftalar normal; renk tek başına anlam taşımaz (kalın yazı + etiket).
5. [Orta] AC-5: `currentWeek` 0 veya 40'tan büyükse hiçbir kare vurgulanmaz, takvim yine 40 hafta gösterir.
6. [Orta] AC-6: Gebelik özeti yüklenirken gösterge, hatada `ErrorState` + "Tekrar dene". 1,3 ölçekte taşma yok.

## Davranış sözleşmesi
| # | Durum | Görünen | AC |
|---|---|---|---|
| 1 | Veri | 40 kare, bu hafta vurgulu | AC-1, AC-2 |
| 2 | Dokunma | hafta detayına gider | AC-3 |
| 3 | Gebelik başlamadı / 40 hafta sonrası | vurgusuz takvim | AC-5 |
| 4 | Yükleniyor / hata | gösterge / tekrar dene | AC-6 |
| 5 | Gebelik yok (`null`) | takvim vurgusuz (yönlendirme zaten `/baslangic`'a götürür) | AC-5 |

Yazma, yetki, çakışma satırları uygulanmaz: salt okuma.

## Test eşlemesi
View testi: test/widget/pregnancy/pregnancy_calendar_view_test.dart. Screen testi: test/widget/pregnancy/pregnancy_calendar_screen_test.dart (fake repository).

## Kapsam dışı
Ana sayfa kartındaki "Takvim" düğmesinin bağlanması: GC2.1 `main`'e birleşince ayrı küçük adımda `HomeScreen`'e eklenir.

## Varsayımlar
- Vurgulanan hafta tamamlanan haftadır (`age.weeks`): "24 hafta 3 gün" → 24. kare, kart ve hafta detayıyla aynı.
