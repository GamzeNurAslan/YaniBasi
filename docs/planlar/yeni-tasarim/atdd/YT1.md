# ATDD: YT1 — Tema temeli

Plan: [plan.md §6 YT1](../plan.md). Yalnızca görünüm; veri katmanı ve metinler değişmez.

## Kabul ölçütleri

- Given uygulama açılır, When tema kurulur, Then zemin `canvas`, buton `primary`, başlık Fraunces, gövde DM Sans 16 sp (`theme_test.dart`).
- Given `ColorScheme`, Then `secondaryContainer == seafoam`, `surfaceTint` saydam.
- Given Türkçe karakterli metin, When iki yazı tipiyle çizilir, Then hata yok.
- `pubspec.lock` değişmez; kural belgeleri yeni paleti anlatır.

## Davranış sözleşmesi

| Durum | Sonuç |
|---|---|
| Yazı tipi dosyası testte yüklü değil | `test/flutter_test_config.dart` yükler; yoksa düzen gerçekte olduğundan geniş çıkar |
| Yazı ölçeği 1.3, 360×640 | Mevcut taşma testleri yeşil kalır |
| `bodySmall` rengi | `muted` (plan §4.3; eski test `ink` bekliyordu, güncellendi) |

## Tehdit modeli

Auth, veri, log yok: güvenlik ölçütü yok.

## Karar notları

- `bodySmall` rengi `ink` → `muted` (plan tablosu). Test güncellendi.
- Test yazı tipleri `test/flutter_test_config.dart` ile yüklenir; belirti formu testinde `ensureVisible` ikinci kez çağrılır (yeni satır yükseklikleri düzeni kaydırıyor).
