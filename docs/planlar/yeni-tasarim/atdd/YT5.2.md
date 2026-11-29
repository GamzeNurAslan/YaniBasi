# ATDD: YT5.2 — İçerik ekranları

Plan: [plan.md §6 YT5.2](../plan.md), PNG 09–12. Yalnızca görünüm; içerik `weekly_tr.json`'dan değişmeden gelir.

## Kabul ölçütleri

- **Hafta:** yatay hafta çipleri (4–40, açılışta seçili haftaya kayar), eyebrow ("2. TRİMESTER · BU HAFTA"), başlık, Bebeğin (ten) ve Sen (gök) kartları, numaralı "Öneriler", kaynaklar, sorumluluk notları (`DisclaimerText`), altta önceki/sonraki hafta düğmeleri (4. haftada önceki, 40'ta sonraki pasif).
- **Takvim:** 7 sütunlu hafta ızgarası; geçmiş çam açığı, bu hafta çam, gelecek beyaz, 40. hafta kil kenarlık.
- **Çanta:** bal sayaç kartı, ilerleme çubuğu, işaretli satır soluk ve üstü çizili.
- **Tehlike:** koyu kart (112 beyaz kutuda, "Ad kişisini ara" altında), 01–13 numaralı liste, kaynak.
- **Araçlar (geçici):** üstte 112 ve yakın arama, altta Hastane çantası, Doktor için rapor, Ne zaman hemen yardım almalısın? girişleri.

## Davranış sözleşmesi

| Durum | Sonuç |
|---|---|
| İçerik yok / taslak | "Bu hafta için içerik hazırlanıyor." (çipler kalır) |
| `onSelectWeek` yok | çip ve önceki/sonraki düğmesi yok |
| Yakın kişi yok | tehlike ekranında "kişisini ara" alanı yok |
| 1.3 ölçek, 360×640 | taşma yok |

## Tehdit modeli
112 aramasını kullanıcı başlatır (`tel:`), `CALL_PHONE` izni yok; yakın kişi cihazda kalır.

## Karar notları
- Metinler koddan: "Öneriler" başlığı korundu ("Bu hafta için" değil).
- Yapılmadı: çantada kategori bölümlü kontrol ve "yalnızca eksikleri göster"; takvimde özet kartı ve randevu noktası; hafta çiplerinde kil "bu hafta" noktası (ekran `currentWeek` almıyor). Bkz. [devir-ve-kararlar.md](../devir-ve-kararlar.md) §3.3.
- `ToolsView` geçici olarak ana sayfadan çıkan girişleri taşır; YT6.1 yeniden çizecek.
