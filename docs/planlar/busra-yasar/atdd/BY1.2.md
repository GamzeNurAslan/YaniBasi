---
gorev: BY1.2
sahip: busra-yasar
dal: feature/by1-icerik-semasi
oncelik: yuksek
threat_model: not-applicable
test_katmanlari: [U]
etkilenen_dosyalar:
  - assets/content/weekly_tr.json
  - pubspec.yaml
  - lib/features/content/domain/weekly_content.dart
  - test/unit/content/weekly_content_test.dart
  - test/unit/content/weekly_content_file_test.dart
---

# ATDD — BY1.2: Haftalık içerik şeması ve ayrıştırıcı

Not: Büşra Yaşar'ın yerine, Meyrem'in isteğiyle Meyrem'in oturumunda yapıldı.

threat_model: not-applicable — kullanıcı verisi, girdi, auth veya log yok; yalnızca APK'ya gömülü statik içerik.

## Persona ve hedef
İçerik yazarı/gözden geçiren: şemayı kod ve testle sabitlemek, hatalı içeriğin APK'ya girmesini engellemek (content-strategy §3).

## Kabul ölçütleri
1. [Kritik] AC-1: Given `weekly_tr.json`, When ayrıştırılır, Then `schema_version == 1`, üç kaynak (`saglik-bakanligi-dobr-2018`, `who-anc-2016`, `nhs-week-by-week`) https url ve geçerli `accessed_on` ile vardır, `weeks` boştur.
2. [Kritik] AC-2: Given bir `published` hafta; Then başlık/`baby`/`mother` boş değil, `source_ids` dolu ve hepsi `sources` içinde, `reviewed_by` dolu ve `written_by`'dan farklı, `reviewed_on` geçerli tarih.
3. [Yüksek] AC-3: Hafta numaraları benzersiz ve 4–40 aralığında.
4. [Yüksek] AC-4: Bilinmeyen `status` değeri `ArgumentError` verir (sessizce taslağa düşmez).
5. [Yüksek] AC-5: `publishedWeek` yalnızca `published` haftayı döndürür; taslak ve olmayan hafta `null`.
6. [Orta] AC-6: `assets/content/` pubspec'te asset olarak tanımlı.
7. [Orta] AC-7: İçerik doğrulama testi bozulmuş kopyada kırmızı olur (elle denendi, PR'da belirtildi).

## Davranış sözleşmesi
| # | Durum | Dönen değer | AC |
|---|---|---|---|
| 1 | Geçerli dosya | `WeeklyContentFile` | AC-1 |
| 2 | Bilinmeyen `status` | `ArgumentError` | AC-4 |
| 3 | `publishedWeek(n)`, hafta yayımda | `WeekContent` | AC-5 |
| 4 | `publishedWeek(n)`, taslak / olmayan | `null` | AC-5 |
| 5 | `sourceById` bilinmeyen kimlik | `null` | AC-1 |
| 6 | Eksik zorunlu alan / bozuk tarih | `TypeError` / `FormatException` (içerik testi yakalar) | AC-2 |
| 7 | Taslakta `reviewed_by`/`reviewed_on` yok | `null` alanlar, hata yok | AC-2 |

Kısmi başarı / sessiz başarı: yok; bozuk içerik ayrıştırmada hata verir, yutulmaz. Dosya yükleme (asset okuma, hata durumu) BY2.2'dedir.

## Test eşlemesi
| AC | Dosya |
|---|---|
| AC-1, AC-2, AC-3, AC-6 | test/unit/content/weekly_content_file_test.dart |
| AC-4, AC-5, sözleşme 5–7 | test/unit/content/weekly_content_test.dart |

## Kapsam dışı
- Hafta içeriği (BY2.1), yükleme/provider (BY2.2).

## Varsayımlar
- `reviewed_on` yalnızca `yyyy-MM-dd` (CalendarDate). `content_version` da tarih biçiminde (planda `"2026-10-26"`).
- Kaynak `accessed_on` tarihleri content-strategy §7'deki kontrol tarihi (2026-10-17).
