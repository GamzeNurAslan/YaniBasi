---
gorev: BT7.F1
sahip: busra-tiras
dal: fix/bt7-acilis-ag-hatasi
oncelik: orta
threat_model: done
test_katmanlari: [U, W]
---

# ATDD — BT7.F1: Ağ yokken açılışta sonsuz yükleme (#178)

## Kabul ölçütleri
1. [Kritik] AC-1: Oturum açık, profil okunamıyor → `/acilis`'te mesaj ve "Tekrar dene"; otomatik denemeler bitince de rıza ekranına düşmez.
2. [Kritik] AC-2: Rıza var, gebelik okunamıyor → aynı; başlangıç formuna düşmez.
3. [Kritik] AC-3: "Tekrar dene" göstergeyi açar; başarıda uygulama açılır, yine hatada mesaj döner.
4. [Yüksek] AC-4: Ağ gelince dokunmadan da açılır.
5. [Yüksek] AC-5: Yanıt hiç gelmezse 20 sn sonra mesaj; sonradan gelirse açılır.
6. [Yüksek] AC-6: Rıza gerçekten yoksa rıza ekranı açılır (davranış değişmez).
- AC-S1: Rıza bilinmeden ya da yokken gebelik sorgusu yapılmaz.
- AC-S2: Teknik hata metni gösterilmez (`userMessageOf`).

## Davranış sözleşmesi
| Durum | Kapı | Görünen | AC |
|---|---|---|---|
| Profil yükleniyor | `ConsentGate.loading` | gösterge (20 sn sonra mesaj) | AC-5 |
| Profil hatası (deneniyor ya da bitti) | `ConsentGate.error` | mesaj + "Tekrar dene" | AC-1 |
| Gebelik hatası | `PregnancyGate.error` | mesaj + "Tekrar dene" | AC-2 |
| Önceki değer var, yenileme hatası | değişmez | ekran yerinde kalır | — |
| Rıza yok | `ConsentGate.missing` | `/riza` | AC-6 |

## Test eşlemesi
AC-1…AC-6, AC-S1, AC-S2: `test/widget/app/splash_screen_test.dart`. Yönlendirme: `test/unit/app/redirect_test.dart`. Önceki değer: `test/widget/app/pregnancy_flow_test.dart` (düzenleme hatası).
