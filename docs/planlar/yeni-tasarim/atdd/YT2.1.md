# ATDD: YT2.1 — Temel ortak bileşenler

Plan: [plan.md §6 YT2.1](../plan.md). Yalnızca görünüm; veri ve metinler değişmez.

## Kabul ölçütleri

- Given `AppCard(tone)`, Then zemin ton rengi; `plain` hariç kenarlıksız; `dark`'ta metin beyaz; eski `color:` tonu ezer.
- Given `AppButton`, Then `primary/secondary/text/tonal/danger`, `icon`, `size: small` çizilir ve basılır.
- Given `InfoBanner(tone)`, Then `info` gök, `warning` ten, `note` bal, `outline` saydam + kenarlık.
- `IconBadge` 40×40, `large` 48×48; eski `color:` çalışır.
- `Eyebrow` büyük harfle çizer (`trUpper`), ekran okuyucu özgün metni okur.
- `AppSegmented` seçim ve geri çağrı; `AppTextField` etiketi alanın üstünde; `EmptyState` başlık/eylem; `ErrorState` ikon + mesaj + "Tekrar dene".
- `AsyncValueView` yükleniyor durumu iskelet (`Semantics: Yükleniyor`), hareketi azalt açıkken animasyonsuz.

## Davranış sözleşmesi

| Durum | Sonuç |
|---|---|
| Yükleniyor | İskelet, `Semantics(label: 'Yükleniyor')`; `CircularProgressIndicator` yalnızca düğme içinde |
| Boş | `EmptyState` (başlık isteğe bağlı) |
| Hata | `ErrorState`: mesaj + "Tekrar dene" |
| Veri | İçerik |
| Yazı ölçeği 1.3, 360×640 | Taşma yok |

## Tehdit modeli
Veri, auth, log yok: güvenlik ölçütü yok.

## Karar notları
- Test bulucusu: `AppTextField` etiketi artık alanın dışında, bu yüzden `test/helpers/finders.dart` içinde `labeledField(etiket)` eklendi; `find.widgetWithText(TextFormField, …)` çağrıları buna çevrildi.
- Yükleniyor testleri `find.bySemanticsLabel('Yükleniyor')` kullanıyor (`AsyncValueView` iskeleti). Düğme, açılış ve rapor önizlemenin kendi göstergeleri aynı kaldı.
- Galeri akışı değişmedi; bileşen örnekleri ayrı `lib/showcase/bilesen_ornekleri.dart` dosyasında.
