---
gorev: BT5.2
sahip: busra-tiras
dal: feature/bt5-rapor-ekranlari
oncelik: yuksek
threat_model: done
test_katmanlari: [W]
etkilenen_dosyalar:
  - lib/features/report/presentation/report_options_screen.dart
  - lib/features/report/presentation/report_preview_screen.dart
  - lib/features/report/presentation/report_preview_view.dart
  - lib/features/home/presentation/home_view.dart
  - lib/features/home/presentation/home_screen.dart
  - lib/app/router.dart
  - test/widget/report/report_options_screen_test.dart
  - test/widget/report/report_preview_screen_test.dart
  - test/widget/app/report_route_test.dart
---

# ATDD — BT5.2 (P): Rapor ekranlarını bağlama

## Persona ve hedef
Gebe kullanıcı doktoruna götürmek için ana sayfadan raporu açar, aralığı ve kapsamı seçer, önizlemeyi görür. Seçim görünümü BY5.3'ten, önizleme görünümü GC5.1'den, veri sağlayıcı BT5.1'den gelir (hepsi `main`'de). PDF ve paylaşım GC5.2'de (Meyrem) bağlanacak.

## Kabul ölçütleri (Given/When/Then)
1. [Kritik] AC-1: Ana sayfada "Doktor için rapor" kartı `/ana-sayfa/rapor`'u açar.
2. [Kritik] AC-2: `/ana-sayfa/rapor` seçim görünümünü bugünün tarihi (`clockProvider`) ve gebelik başlangıcıyla (TDT − 280 gün; gebelik yoksa `null`) açar. Varsayılan: son 30 gün, bütün türler, randevular ve sorular açık.
3. [Kritik] AC-3: "Önizle" seçilen `ReportOptions`'ı `extra` ile `/ana-sayfa/rapor/onizleme`'ye taşır; önizleme `reportDataProvider(options)`'ı bu seçeneklerle okur. Seçim değişirse önizleme farklı seçeneklerle açılır. (plan testi)
4. [Kritik] AC-4: Önizleme yüklenirken "Rapor hazırlanıyor." ve gösterge; hata olursa `ErrorState` + "Tekrar dene" (yeniden okur); veri varsa GC5.1 görünümü.
5. [Kritik] AC-5: Seçilen aralıkta veri yoksa "Bu aralıkta kayıt yok." görünür ve "Paylaş" devre dışıdır. (plan ölçütü 2)
6. [Yüksek] AC-6: `extra` olmadan `/ana-sayfa/rapor/onizleme` açılırsa (ör. uygulama yeniden başlatıldı) seçim ekranına yönlenir.
7. [Yüksek] AC-7: GC5.2 bağlanana kadar "Paylaş" devre dışıdır (`onShare == null`); sahte paylaşım yok.
- AC-S1: Önizlemede e-posta ve kullanıcı kimliği yok (G5.1/GC5.1); seçenekler URL'ye yazılmaz (`extra`).

## Davranış sözleşmesi
| # | Durum | Görünen | AC |
|---|---|---|---|
| 1 | Ana sayfa | "Doktor için rapor" kartı | AC-1 |
| 2 | Seçim ekranı | son 30 gün; gebelik varsa "Gebelik başından beri" | AC-2 |
| 3 | "Önizle" | önizleme, aynı seçenekler | AC-3 |
| 4 | Önizleme yükleniyor | "Rapor hazırlanıyor." | AC-4 |
| 5 | Önizleme hatası | `ErrorState` + "Tekrar dene" | AC-4 |
| 6 | Boş aralık | "Bu aralıkta kayıt yok.", "Paylaş" devre dışı | AC-5 |
| 7 | `extra` yok | `/ana-sayfa/rapor` | AC-6 |

## Test eşlemesi
| AC | Test | Tür |
|---|---|---|
| AC-2 | `test/widget/report/report_options_screen_test.dart` | W |
| AC-4, AC-5, AC-7 | `test/widget/report/report_preview_screen_test.dart` | W |
| AC-1, AC-3, AC-6 | `test/widget/app/report_route_test.dart` (router üzerinden) | W |

## Kararlar
- `ReportPreviewView.onShare` isteğe bağlı yapıldı (`null` → "Paylaş" devre dışı). GC5.2 PDF ve paylaşımı bağlayınca verilecek. Çalışmayan bir düğme ya da "yakında" mesajı göstermemek için.
- `HomeView`'a isteğe bağlı `reportSection` eklendi; diğer bölümler gibi ekran verir.
- Önizlemenin yükleniyor durumu `AsyncValueView` yerine ekranda yazıldı: belge §3.2 "Rapor hazırlanıyor." metnini istiyor.
