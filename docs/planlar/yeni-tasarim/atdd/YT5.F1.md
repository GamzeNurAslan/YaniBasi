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

## Grup 2 (kararlar §3.3 onaylandı, 2026-11-29)
- **AC-7 Hafta çipi noktası:** Hafta detayında kullanıcının haftası kil noktayla; `WeekDetailScreen` `pregnancySummaryProvider`'dan `currentWeek` verir. Gebelik yoksa nokta yok.
- **AC-8 Takvim özet kartı:** Tarihler varken ten kart: "BUGÜN", "<n>. hafta <g> gün", ilerleme (n/40), başlangıç ve "Tahmini <tarih>". Tarih yoksa kart ve "Sırada" görünmez.
- **AC-9 Randevu noktası:** Yaklaşan (planlanmış) randevunun haftasında kil nokta; kare "<n>. hafta, randevu var" diye okunur. Randevu yüklenemezse takvim yine açılır (nokta yok).
- **AC-10 Sırada:** En yakın üç randevu + "Tahmini doğum"; satıra dokunmak o haftayı açar.
- **AC-11 Yalnızca eksikler:** Çantada anahtar; açıkken işaretli maddeler gizlenir, kategoride eksik yoksa "Bu kategoride eksik kalmadı."; kalıcı değil.
- **AC-12 Açılış rengi:** Android açılış zemini `#2F5D50` (`values/colors.xml`, Android 12+ `windowSplashScreenBackground`).

| Durum | Sonuç |
|---|---|
| Randevunun haftası | Başlangıçtan gün farkı ÷ 7 (1–42 arası sınırlı) |
| İptal/tamamlanmış randevu | Nokta yok |
| 40. hafta | Kil kenar (kesik çizgi değil: düz; çizim farkı karar notunda) |

Test eşlemesi: AC-8…AC-10 `test/widget/pregnancy/pregnancy_calendar_view_test.dart` ("yeni tasarım" grubu); AC-11 `checklist_view_test.dart`; AC-7 `week_detail` testleri + `WeekDetailView.currentWeek`; AC-12 `flutter build apk --debug` (elle). Görsel: PNG 10 ile 360 dp'de karşılaştırıldı.
