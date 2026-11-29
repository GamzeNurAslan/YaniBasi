# ATDD: YT3 — Beşinci sekme: Araçlar

Plan: [plan.md §6 YT3](../plan.md), tuzaklar §5.4.

## Kabul ölçütleri

- Given oturum açık, When kabuk açılır, Then 5 sekme: Ana sayfa, Takip, Araçlar, Randevular, Profil (etiketler her zaman görünür).
- When "Araçlar" sekmesine dokunulur, Then `ToolsScreen` açılır; alt ekranlar `/araclar/...` yolundadır.
- Randevular (3) ve Profil (4) doğru dalı açar.
- Given oturum yok, When `/araclar` veya `/araclar/kasilma`, Then `/giris` (redirect testi).
- `git grep "ana-sayfa/araclar"` boş.

## Davranış sözleşmesi

| Durum | Sonuç |
|---|---|
| Yazı ölçeği ≤ 1.3 | 5 etiketin hepsi görünür |
| Yazı ölçeği > 1.3 | yalnızca seçili sekmenin etiketi |
| Aktif sekmeye yeniden dokunma | sekme köküne döner |
| Eski yol `/ana-sayfa/araclar` | yok |

## Tehdit modeli
`/araclar` oturumsuz erişilemez: `redirectFor` genel kuralı (korunan yol listesi yok) ve test.

## Karar notu
Redirect'te korunan yol listesi yok; oturumsuz her konum `/giris`'e gider, bu yüzden `redirect.dart` değişmedi, yalnızca test listesine `/araclar` eklendi. Seçili sekme ikonu dolgulu değil, aynı outlined (plan §5.3).
