---
gorev: BY2.2
sahip: busra-yasar
dal: feature/by2-hafta-detay
oncelik: yuksek
threat_model: done
test_katmanlari: [U, W]
etkilenen_dosyalar:
  - pubspec.yaml
  - android/app/src/main/AndroidManifest.xml
  - lib/features/content/data/weekly_content_source.dart
  - lib/features/content/presentation/week_detail_view.dart
  - lib/features/content/presentation/week_detail_screen.dart
  - lib/app/router.dart
  - test/widget/content/week_detail_view_test.dart
  - test/widget/content/week_detail_screen_test.dart
---

# ATDD — BY2.2: Haftalık içerik kaynağı ve hafta detay ekranı

Not: Büşra Yaşar'ın yerine, Meyrem'in isteğiyle Meyrem'in oturumunda yapıldı.

## Persona ve hedef
Gebelik takibi yapan kullanıcı, bulunduğu haftanın kaynaklı içeriğini okur ve kaynağı tarayıcıda açar (ADR-006 karar 3).

## Kabul ölçütleri
1. [Kritik] AC-1: Yalnızca `published` hafta gösterilir; taslak, olmayan ve geçersiz hafta numarası "Bu hafta için içerik hazırlanıyor." gösterir (başlık/Bebeğin/Sen yok).
2. [Yüksek] AC-2: Yayımlanmış haftada başlık, "Bebeğin", "Sen", "Öneriler", kaynak listesi, "Son gözden geçirme: 5 Kasım 2026", `Disclaimers.contentReview` ve `general` görünür.
3. [Yüksek] AC-3: Kaynağa dokunmak `onOpenSource(Uri)` çağırır.
4. [Yüksek] AC-4: Ekran `weeklyContentProvider` ile yükler: yükleniyor, hata (tekrar dene, `userMessageOf`), veri durumları.
5. [Yüksek] AC-5: Bağlantı açılamazsa SnackBar "Bağlantı açılamadı."
6. [Orta] AC-6: Rota `/ana-sayfa/hafta/:hafta`; sayı olmayan parametre çökmez.
7. [Orta] AC-7: Manifest `<queries>` içinde https VIEW intent'i var (cihazda denenecek).
- AC-S1 (I): Dosya yükleme hatası `userMessageOf` ile gösterilir, ham hata/yol gösterilmez; hafta numarası ve kaynak bağlantısı loglanmaz.
- AC-S2 (T/E): Yalnızca içerikteki `https://` bağlantılar açılır; `http`/başka şema açılmaz (içerik testi `https://` zorunlu kılıyor; ekran ek olarak şemayı denetler).

## Davranış sözleşmesi
| # | Durum | Sonuç | Kullanıcı ne görür | AC |
|---|---|---|---|---|
| 1 | Hafta yayımda | `WeekContent` | içerik + kaynaklar | AC-2 |
| 2 | Hafta taslak / dosyada yok / geçersiz numara | `content == null` | "Bu hafta için içerik hazırlanıyor." | AC-1 |
| 3 | Asset okunamaz / JSON bozuk | `AsyncError` | ErrorState + "Tekrar dene" | AC-4 |
| 4 | Yükleniyor | `AsyncLoading` | gösterge | AC-4 |
| 5 | `launchUrl` false / hata | — | SnackBar "Bağlantı açılamadı." | AC-5 |
| 6 | `source_ids` dosyada olmayan kaynak | atlanır | listede görünmez | AC-2 |
Kısmi başarı / sessiz başarı: bağlantı açılamazsa sessiz kalınmaz (satır 5). Yetkisizlik/çakışma/ağ: uygulanmaz (yerel asset).

## Test eşlemesi
| AC | Dosya |
|---|---|
| AC-1, AC-2, AC-3 | test/widget/content/week_detail_view_test.dart |
| AC-4, AC-5(şema), AC-S1 | test/widget/content/week_detail_screen_test.dart |
| AC-6 | test/widget/content/week_detail_screen_test.dart |

## Kapsam dışı
- Ana sayfadaki hafta kartı (GC2.3), içeriğin kendisi (BY2.1).

## Varsayımlar
- Geçersiz numara rotada `content: null` görünümüyle karşılanır (plan: Gamze gözden geçirir).
- `launchUrl` doğrudan ekranda çağrılır; cihazda açılma kabul ölçütü cihazda elle denenir.
