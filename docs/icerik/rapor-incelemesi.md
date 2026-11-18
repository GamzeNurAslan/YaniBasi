# Rapor metin incelemesi (BY5.2)

PDF raporun (`lib/features/report/data/report_pdf_builder.dart`, GC5.2) kullanıcıya görünen metinlerinin incelenmesi. Belge kodu değiştirmez.

- **İnceleme tarihi:** 2026-11-19 · **Yazan:** Büşra Yaşar
- **Yöntem:** Sentetik veriyle (40 ölçüm, 4 tür, 1 tamamlanmış randevu, 1 soru + not, ad "Ayşe Demo") örnek PDF üretildi, metni `pdftotext -enc UTF-8` ile çıkarılıp satır satır okundu. Örnek 3 sayfa oldu. Örnek PDF repoya eklenmedi.

## Kontrol listesi

| Kontrol | Sonuç | Not |
|---|---|---|
| Yorum, tanı, "normal/yüksek" ifadesi yok | Geçti | Değerler yalnızca `değer + birim` olarak yazılıyor (`reportMeasurementValue`). Yüksek değerli örnekte (150/95 mmHg, 180 mg/dL) hiçbir ek ifade çıkmadı. |
| Renkli uyarı yok | Geçti | Kodda `PdfColor` / `color:` kullanımı yok; yalnızca varsayılan siyah metin. |
| Başlıklar doğru | Geçti | "Yanıbaşı kişisel kayıt özeti", "Ölçümler", "Randevular"; tablo başlıkları "Tür / Tarih / Değer". Türkçe karakterler doğru (Noto Sans). |
| Alt bilgi metni doğru | Geçti | "Bu rapor kişisel kayıtlardan oluşturulmuştur, tıbbi değerlendirme içermez." tam olarak yazılı. |
| Alt bilgi her sayfada | **Kaldı** | Bkz. B1. |

## Bulgular

| # | Önem | Bulgu | Öneri |
|---|---|---|---|
| B1 | Orta | Uyarı cümlesi `MultiPage` gövdesinin **sonunda** duruyor; 3 sayfalık örnekte yalnızca son sayfada çıktı. Tek bir sayfa ayrı paylaşılırsa veya ilk sayfa okunursa "tıbbi değerlendirme içermez" ifadesi görünmez. | Cümleyi `pw.MultiPage(footer: …)` ile her sayfanın altına koy. |
| B2 | Düşük | Sayfa numarası yok; çok sayfalı raporda sayfalar birbirinden ayrılamıyor. | Aynı `footer` içine "Sayfa N / M" ekle. |
| B3 | Düşük | Kan şekeri değeri ölçüm koşulu (açlık/tokluk/rastgele) olmadan yazılıyor (`glucoseContext` modelde var, PDF'e girmiyor). Bağlamsız değer yanlış okunabilir. | Değerin yanına koşul etiketini ("Açlık" vb.) ekle; yorum değil, kullanıcının girdiği bilgidir. |
| B4 | Düşük | Not alanı PDF'te "Yanıt: …" diye çıkıyor; uygulamada alan "Doktorun cevabı / notun" (BY5.1). "Yanıt" yalnızca doktor cevabı gibi okunabilir. | Etiketi "Not:" yap (önizleme ekranı ile birlikte, ikisi aynı kalmalı). |
| B5 | Bilgi | Randevu durumu (planlandı/tamamlandı/iptal) PDF'te yok. Sağlık verisi yorumu değil, yalnızca eksik bilgi. | Karar Meyrem'in; eklenmezse sorun değil. |

Tıbbi sınır açısından kritik bulgu yok (B1 dışında): rapor yorum, tanı veya eşik ifadesi içermiyor.

## Durum

B1–B4 aynı PR'da düzeltildi (2026-11-19): uyarı cümlesi ve "Sayfa N / M" her sayfanın altında (`MultiPage.footer`), kan şekeri değeri koşuluyla yazılıyor ("95 mg/dL (Açlık)"; önizleme ile PDF aynı biçimi kullanır), not etiketi "Not:". B5 bilgi notudur, eklenmedi; karar Meyrem'in. Düzeltme sonrası örnek PDF yeniden üretilip okundu.
