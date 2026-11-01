---
gorev: GC4.3
sahip: busra-yasar
dal: feature/gc4-hazirlik-listesi
oncelik: yuksek
threat_model: not-applicable
test_katmanlari: [W]
etkilenen_dosyalar:
  - lib/features/checklist/presentation/checklist_view.dart
  - lib/features/checklist/presentation/checklist_screen.dart
  - lib/app/router.dart
  - test/widget/checklist/checklist_view_test.dart
  - test/widget/checklist/checklist_screen_test.dart
---

# ATDD — GC4.3: Hazırlık listesi görünümü

threat_model: not-applicable — yeni tablo/RLS yok; mevcut `checklist_progress` repository'si (BT4.3, RLS M4.1) kullanılır. Madde adı/anahtarı loglanmaz; kullanıcıya ham hata gösterilmez.

## Persona ve hedef
Doğuma hazırlanan kullanıcı, hastane çantası maddelerini işaretler; işaretler kalıcıdır (plan.md GC4.3).

## Kabul ölçütleri
1. [Kritik] AC-1: Given liste, When bir madde işaretlenir, Then işaret **hemen** (onToggle bitmeden) görünür ve ilerleme ("N/M hazır" + çubuk) artar.
2. [Kritik] AC-2: Given `onToggle` hata fırlatır, Then işaret geri alınır, ilerleme eski değere döner ve SnackBar "Kaydedilemedi, tekrar dene." görünür.
3. [Yüksek] AC-3: Maddeler grup başlıklarının altında, şablon sırasıyla; ilerleme tüm maddeler üzerinden hesaplanır.
4. [Yüksek] AC-4: İşaret kaldırma `onToggle(key, false)` çağırır.
5. [Yüksek] AC-5 (screen): işaretleme repository'ye `mark`, kaldırma `unmark` ile aktif gebelik kimliğiyle gider; ardından liste yeniden okunur (kalıcılık).
6. [Yüksek] AC-6 (screen): repository hata verirse görünüm geri alır; kullanıcı ham hata görmez.
7. [Orta] AC-7: Aynı madde için bekleyen istek varken ikinci dokunma yok sayılır (çift istek yok).
8. [Orta] AC-8: Yükleniyor / hata (Tekrar dene) durumları `AsyncValueView` ile; 360 dp ve 1.3 yazı ölçeğinde taşma yok. Rota `/ana-sayfa/hazirlik`.

## Davranış sözleşmesi
| # | Durum | Dönen / etki | Kullanıcı ne görür | AC |
|---|---|---|---|---|
| 1 | Dokun, başarı | `onToggle(key, yeni)`; yerel işaret kalır, provider yenilenir | işaret + ilerleme | AC-1,4,5 |
| 2 | Dokun, `onToggle` hata | yerel işaret geri alınır | SnackBar "Kaydedilemedi, tekrar dene." | AC-2,6 |
| 3 | Aktif gebelik yok (screen) | `mark/unmark` çağrılmaz, hata fırlatılır | geri alma + SnackBar | AC-6 |
| 4 | Liste yüklenemedi | — | hata + "Tekrar dene" | AC-8 |
| 5 | Aynı madde bekliyor | ikinci dokunma yok sayılır | — | AC-7 |
| 6 | Zaten işaretli madde tekrar işaretlenir | repository `ConflictFailure`'ı yutar → başarı | işaretli kalır | AC-5 |
Yetki/RLS BT4.3/M4.1'dedir. "Hiçbir şey olmadı ama hata yok": işaret yalnızca provider yeniden okuması ile kalıcı sayılır; yeniden okunan veri farklıysa liste onu gösterir (yerel işaret `didUpdateWidget` ile sunucu verisine bırakılır).

## Test eşlemesi
| AC | Kimlik | Dosya | Tür |
|---|---|---|---|
| AC-1..4,7,8 | W7 | test/widget/checklist/checklist_view_test.dart | widget |
| AC-5,6,8 | W7 | test/widget/checklist/checklist_screen_test.dart | widget |

## Kapsam dışı
Ana sayfa ilerleme kartı (G4.2), şablon içeriği (BY4.2), yeni madde ekleme.

## Varsayımlar
- Şablonda grubu bulunmayan madde "Diğer" başlığı altında gösterilir (sessizce düşmez).
- Yerel işaret, ana veri yenilenince (`entries` değişince) bekleyen olmayan maddeler için temizlenir ve sunucu değeri esas alınır.
- Başarıda `checklistProvider` ve `checklistProgressProvider` invalidate edilir.
