# ADR-006: İçerik saklama ve kaynak yönetimi

- **Durum:** Accepted (2026-10-18; ekip ilk toplantıda itiraz ederse güncellenir)
- **Tarih:** 2026-10-17
- **Brif karşılaştırması:** **Agree**. Brif §8.3 ve §16.5 iki seçeneği açık bırakmıştı. Kaynak, gözden geçirme tarihi ve yayın durumu gereksinimleri doğrulandı ve yerel JSON seçildi.
- **Ayrıntı:** [content-strategy.md](../content-strategy.md)

## Bağlam

- İçerik 4–40. haftalar için haftalık bebek ve anne bilgisi ile bir hastane çantası şablonundan oluşuyor; toplam yaklaşık 40 kayıt.
- İçerik sorumlusu Büşra Yaşar. Ekipte içerik yönetim paneli yazacak süre yok; brif de paneli varsaymıyor.
- Sağlık içeriği kaynaklı, izlenebilir ve gözden geçirilmiş olmalı.
- Kaynakların telif koşulları kopyalamayı engelliyor (Sağlık Bakanlığı rehberi: *"Kısmen dahi olsa alınamaz, çoğaltılamaz"*).

## Karar

1. Haftalık içerik `assets/content/weekly_tr.json`, hazırlık şablonu `assets/checklists/hospital_bag_tr.json` dosyasında tutulur.
2. Her hafta kaydında şu alanlar zorunludur: `source_ids`, `status` (`draft`/`published`), `written_by`, `reviewed_by`, `reviewed_on`. Kaynak listesinde `url` ve `accessed_on` bulunur.
3. Uygulama yalnızca `published` durumundaki haftaları gösterir. Kaynak bağlantısı ve son gözden geçirme tarihi ekranda görünür.
4. İçerik değişiklikleri PR ile yapılır ve ikinci bir kişi tarafından kaynağa karşı kontrol edilir.
5. Metinler özgün özettir; kaynak metinler kopyalanmaz.

## Alternatifler

| Ölçüt | **Yerel JSON** | Supabase `content_articles` tablosu |
|---|---|---|
| Uygulama maliyeti | Asset okuma + model | Tablo, RLS (`published` için herkese okuma), repository, önbellek, ağ hata durumları |
| Çevrimdışı | Var | Yok (önbellek yazılmazsa) |
| Güncelleme | Yeni APK gerekir | Anında |
| Sürüm ve inceleme izi | Git geçmişi + PR incelemesi | Dashboard'da düzenleme, inceleme izi yok |
| İçerik ekleme kolaylığı | JSON yazımı; doğrulama testiyle desteklenir | Dashboard tablosu |
| Güvenlik | DB yüzeyi yok | Yazma yetkisinin yalnızca ekipte kalması gerekir |

7 haftalık projede içeriğin uzaktan güncellenmesi gerekmiyor. Git tabanlı inceleme, "kim, ne zaman, hangi kaynağa göre" sorusunu Dashboard düzenlemesinden daha iyi cevaplıyor.

## Gerekçe

- Daha az iş, daha az hata durumu ve içerik ekibi için daha iyi bir inceleme süreci.
- Bir birim testi JSON dosyasını doğrular: her yayımlanmış haftanın en az bir geçerli kaynağı var mı, hafta numaraları benzersiz mi, `reviewed_on` dolu mu?

## Sonuçlar ve ödünleşimler

- (+) Çevrimdışı çalışır, DB'ye ve RLS'ye yük getirmez.
- (−) İçerik düzeltmesi yeni APK gerektirir. Bu proje için kabul edilebilir.
- (−) JSON elle yazıldığı için biçim hatası olabilir. Doğrulama testi bu riski kapatır.

## Güvenlik ve test etkileri

- İçerik kullanıcıya özel olmadığı için RLS gerekmez.
- İçerik doğrulama birim testi eklenir.
- Tıbbi sınır metinleri: [content-strategy.md §5](../content-strategy.md#5-tıbbi-sınırlar).

## Sonuç (2026-11-19)

Karar uygulandı. Haftalık içerik ve hastane çantası şablonu yerel asset JSON
dosyalarındadır. Uygulama yalnızca yayımlanmış içeriği gösterir; kaynak ve
gözden geçirme bilgileri içerik modelinde korunur. İçerik için Supabase tablosu
ve yönetim paneli eklenmedi.

## Kaynaklar

| Başlık | URL | Kontrol | Desteklediği karar | Sınırlama |
|---|---|---|---|---|
| T.C. Sağlık Bakanlığı Doğum Öncesi Bakım Yönetim Rehberi (2018) | https://platform.who.int/docs/default-source/mca-documents/policy-documents/guideline/TUR-MN-21-01-GUIDELINE-2018-tur-Antenatal-Care-Management-Guidelines.pdf | 2026-10-17 | Birincil kaynak; telif ifadesi | 2018; güncel sürüm doğrulanamadı |
| WHO ANC 2016 | https://www.who.int/news/item/07-11-2016-new-guidelines-on-antenatal-care-for-a-positive-pregnancy-experience | 2026-10-17 | Uluslararası çerçeve | Arama özeti |
| NHS Pregnancy week by week | https://www.nhs.uk/pregnancy/week-by-week/ | 2026-10-17 | Haftalık yapı | Yeniden kullanım koşulları okunmadı |

## Yeniden değerlendirme koşulları

- Uygulama mağazada yayınlanır ve içerik sık güncellenirse → `content_articles` tablosu + yalnızca `published` için `select` politikası.
- Çoklu dil desteği eklenirse.
- Uzman incelemesi süreci kurulursa → `reviewed_by` alanının anlamı genişletilir.
