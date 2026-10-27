---
gorev: GC2.3
sahip: gulbahar
dal: feature/gc2-icerik-karti
oncelik: yuksek
threat_model: not-applicable
test_katmanlari: [W]
etkilenen_dosyalar:
  - lib/features/content/presentation/weekly_content_card.dart
  - lib/features/home/presentation/home_screen.dart
  - test/widget/content/weekly_content_card_test.dart
  - test/widget/home/home_screen_test.dart
---

# ATDD — GC2.3: Ana sayfa haftalık içerik kartı

Not: Gülbahar'ın işi Meyrem'in isteğiyle Claude Code tarafından yapıldı.

threat_model: not-applicable — paketle gelen statik içeriği gösterir; kullanıcı girdisi, ağ yazması ve log yok.

## Kabul ölçütleri
1. [Kritik] AC-1: Yayımlanmış içerik varsa kart başlığı ve `baby` metninin ilk ~120 karakterini (kelime sınırında, "…" ile) ve "Devamını oku" gösterir.
2. [Kritik] AC-2: İçerik yoksa "{hafta}. hafta için içerik hazırlanıyor." gösterilir.
3. [Kritik] AC-3: Taslak (`draft`) içerik yok sayılır, kullanıcıya gösterilmez (AC-2 metni).
4. [Kritik] AC-4: Ana sayfadaki hafta = kartın haftası = detay ekranına giden haftadır (`age.weeks`).
5. [Yüksek] AC-5: Dokunma/"Devamını oku" `onOpen` çağırır; ekranda `/ana-sayfa/hafta/<hafta>` açılır.
6. [Orta] AC-6: Gebelik özeti yokken veya yüklenirken kart gösterilmez; içerik dosyası yüklenemezse yalnızca bu kartta hata + "Tekrar dene", diğer bölümler görünür kalır.
7. [Orta] AC-7: 1,3 yazı ölçeğinde taşma yok.

## Davranış sözleşmesi
| # | Durum | Görünen | AC |
|---|---|---|---|
| 1 | Yayımlanmış içerik | başlık + özet + "Devamını oku" | AC-1 |
| 2 | İçerik yok / taslak | "{hafta}. hafta için içerik hazırlanıyor." | AC-2, AC-3 |
| 3 | Özet yok | kart yok | AC-6 |
| 4 | İçerik yüklenemedi | kartta hata + tekrar dene | AC-6 |

Yazma, yetki, çakışma satırları uygulanmaz: salt okuma.

## Test eşlemesi
test/widget/content/weekly_content_card_test.dart (var / taslak / yok / kısa metin / ölçek); test/widget/home/home_screen_test.dart (bağlama, hata, haftalar aynı).

## Kapsam dışı
Hafta detay ekranı (BY2.2), takvim (GC2.2).

## Varsayımlar
- Özet uzunluğu 120 karakter; kelime ortasında kesilmez. Metin ≤ 120 ise "…" eklenmez.
