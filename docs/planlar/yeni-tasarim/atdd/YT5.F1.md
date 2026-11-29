---
gorev: YT5.F1
sahip: busra-tiras (Meyrem'den devralındı, 2026-11-29)
dal: feature/yt5-f1-eksikler
oncelik: orta
threat_model: gerekmez (yalnızca görünüm)
test_katmanlari: [W]
---

# ATDD — YT5.F1: Kalan eksikler

## Kapsam

Plan adımlarından yalnızca onay gerektirmeyen yapıldı:

| Adım | Durum |
|---|---|
| (1) `ToolsView` geçici girişleri | Dokunulmadı (YT6.1 yeniden çizer) |
| (2) Hafta çipinde kil nokta | **Atlandı:** devir-ve-kararlar §3.3-4 onay bekliyor |
| (3) Takvim özet kartı ve randevu noktası | **Atlandı:** §3.3-5 onay bekliyor |
| (4a) Çanta: `AppSegmented` kategori | **Yapıldı** |
| (4b) Çanta: "yalnızca eksikleri göster" | **Atlandı:** §3.3-2 onay bekliyor |
| (5) Android açılış rengi | **Atlandı:** §3.3-6 onay bekliyor |

## Kabul ölçütleri (4a)
1. AC-1: Kategoriler bölümlü kontrolde, her biri kendi sayacıyla ("Senin için 9/14").
2. AC-2: Yalnızca seçili kategorinin maddeleri listelenir; varsayılan ilk kategori.
3. AC-3: Kategori değişince liste ve sayaç o kategorinin; işaretleme sayaçlara hemen yansır.
4. AC-4: Grubu olmayan madde "Diğer" kategorisinde.
5. AC-5: İyimser işaretleme, hata geri alma ve metinler değişmedi.
6. AC-6: 360 dp ve 1.3 yazı ölçeğinde taşma yok.

## Davranış sözleşmesi
| Durum | Görünen |
|---|---|
| Yükleniyor / hata | `AsyncValueView` (değişmedi) |
| Veri | Üst kart (`n/m hazır` + ilerleme), bölümlü kontrol, seçili kategorinin maddeleri |
| Tek kategori | Bölümlü kontrol tek bölümle (kategori adı görünsün) |

## Test eşlemesi
AC-1…AC-6: `test/widget/checklist/checklist_view_test.dart`; ekran: `checklist_screen_test.dart`. Görsel karşılaştırma emülatörde yapılmadı; yapı 360 dp widget testinde denetlendi.
