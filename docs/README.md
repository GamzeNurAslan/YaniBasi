# Yanıbaşı — Teknik Dokümantasyon

Bu klasör, kodlamaya başlamadan önce yapılan mimari araştırmanın sonuçlarını içerir. Tarih: **2026-10-17**.

> Buradaki bütün kararlar **Proposed** (önerilen) durumundadır. Ekip onaylayana kadar hiçbiri kesinleşmiş sayılmaz. Bir karar onaylandığında ilgili ADR'nin `Durum` alanı `Accepted` olarak güncellenmelidir.

## Okuma sırası

| Belge | Ne anlatır |
|---|---|
| [architecture.md](architecture.md) | Mevcut kodun incelemesi, önerilen Flutter mimarisi, dizin ağacı, brifle karşılaştırma özeti |
| [data-model.md](data-model.md) | Mevcut Supabase şemasının durumu, önerilen tablolar, tarih/gebelik hesaplama kuralları |
| [security-and-privacy.md](security-and-privacy.md) | Anahtarlar, Auth, tablo bazında RLS, iki kullanıcılı izolasyon testleri, KVKK notları |
| [testing-strategy.md](testing-strategy.md) | Birim, widget, RLS, entegrasyon ve manuel testler; CI |
| [content-strategy.md](content-strategy.md) | Haftalık içerik kaynakları, saklama biçimi, tıbbi sınırlar |
| [mvp-scope.md](mvp-scope.md) | Özelliklerin MVP / Sonraki sürüm / Kapsam dışı sınıflandırması |
| [open-questions.md](open-questions.md) | Cevaplanamayan sorular, riskler, onay bekleyen kararlar |
| [adr/](adr/) | Tekil karar kayıtları (ADR-001 … ADR-007) |

## Brif karşılaştırma etiketleri

Her önemli karar, proje kökündeki mimari brife (`docs/arsiv/mimari-brif.md`) göre şu etiketlerden biriyle işaretlenmiştir:

- **Agree**: Brifteki öneri araştırmayla doğrulandı.
- **Modify**: Öneri kısmen değiştirildi.
- **Disagree**: Daha uygun bir alternatif bulundu.
- **Open**: Karar için bilgi eksik.

## Bu aşamada yapılmayanlar

Kod, paket, `pubspec.*`, veritabanı, migration ve RLS politikalarında **hiçbir değişiklik yapılmadı**. Görev dağılımı (`docs/arsiv/gorev-dagilimi.md`) değiştirilmedi. Belgelerdeki SQL ve Dart parçaları yalnızca açıklama amaçlıdır, henüz uygulanmamıştır.
