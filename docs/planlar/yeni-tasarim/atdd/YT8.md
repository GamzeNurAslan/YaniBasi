# YT8 — Randevular (PNG 17, 18, 19, 26)

Kaynak: `docs/planlar/yeni-tasarim/plan.md` YT8; kararlar `devir-ve-kararlar.md` §3.3-3 (soru sayısı listede). Veri katmanı değişmedi.

## Kabul ölçütleri
- **AC-1 Liste başlığı:** "KASIM – ARALIK" (mini takvimin ayları) + "Randevular"; AppBar yok; yükleniyor/hata durumunda başlık yerinde.
- **AC-2 Mini takvim:** Bu hafta + gelecek hafta, Pazartesi başlangıçlı. Bugün kil halka ("<gün>, bugün"), planlanmış randevulu gün gök daire + kil nokta ("<gün>, randevu var"), geçmiş günler soluk. Randevulu güne dokunmak o randevuyu açar.
- **AC-3 Bölümlü kontrol:** "Yaklaşan N" / "Geçmiş N". Yaklaşan: en yakın randevu gök kartta (tarih kutusu, "4 gün sonra", rozet, başlık, "saat · doktor", yer, sorulmamış soru varsa "N soru hazır ›"), sonrakiler beyaz kart; altta "Son geçenler" (en çok 3). Geçmiş: bütün geçmiş randevular kompakt listede. İptal satırının başlığı soluk.
- **AC-4 Durum rozeti:** Planlandı (gök, saat), Tamamlandı (çam açığı, tik), İptal edildi (kum, çarpı); her zaman ikon + kelime. Gök kart üstünde beyaz zemin.
- **AC-5 Boş durum (26):** mevcut boş metin + "Randevu ekle" düğmesi; FAB yalnızca ikon (yazı iki kez çıkmasın). Veri varken geniş FAB "Randevu ekle".
- **AC-6 Detay (18):** rozet, başlık, cümle gibi tarih ("3 Aralık Perşembe, 10:30"), "4 gün sonra · 25. hafta" (hafta gebelik varsa); bilgi listesi (Doktor, Yer, Hatırlatma: "1 gün önce · 2 Ara, 10:30"); "Doktoruna soracakların" + "N / M soruldu"; "Notlar" kum kart ya da "Randevu notu ekle"; planlanmışta alt çubukta "Tamamlandı olarak işaretle" (tonal). Düzenle kalemle, "İptal et" (yalnızca planlanmış) ve "Sil" AppBar "⋮" menüsünde; onay diyalogları ve metinleri aynı.
- **AC-7 Form (19):** başlık altında hazır çipler (Rutin kontrol, Ultrason, Kan tahlili: dokununca alana yazar); tarih + saat yan yana; doktor ve yer ikonlu; hatırlatma çipleri + "Bildirim: 2 Aralık Çarşamba, 10:30" (randevu − süre) + "Hatırlatma yaklaşık zamanda gelir."; not; alt çubukta "Kaydet".

## Davranış sözleşmesi
| Durum | Sonuç |
|---|---|
| Hatırlatma "Yok" | "Bildirim:" satırı yok |
| Hatırlatma 1 gün, randevu 12 Kas 14:00 | "Bildirim: 11 Kasım Çarşamba, 14:00" |
| En yakın randevunun sorusu yok / hepsi soruldu | "N soru hazır" satırı yok |
| Geçmiş 4 kayıt, Yaklaşan sekmesi | "Son geçenler" 3 kayıt |
| İptal edilmiş randevu | Alt çubuk yok; menüde yalnızca "Sil" |
| Gebelik yok | Detayda hafta yazılmaz |

## Test eşlemesi
AC-1, AC-3: `appointments_screen_test.dart`, `appointment_list_view_test.dart` (YT8 grubu); AC-2: YT8 grubu ("29, bugün", "3, randevu var"); AC-4: "durum rozeti ikon + kelime"; AC-5: "boş durum ve ekleme"; AC-6: `appointment_detail_view_test.dart`, `appointment_detail_screen_test.dart` (menü); AC-7: `appointment_form_view_test.dart` (YT8: bildirim zamanı sabit saatle, hazır başlık). Görsel: PNG 17–19 ile 360 dp'de karşılaştırıldı.

## Test güncellemeleri (tasarım gereği)
- Bölüm başlıkları sayıyla: `find.text('Yaklaşan 1')`.
- Detayda Düzenle `byTooltip('Düzenle')`, İptal/Sil "Diğer işlemler" menüsünden.
- Tarih `find.text('12 Kasım Perşembe, 14:00')` (hatırlatma satırında da saat var).
- Form ekranında "Ultrason" çipte de var: alanın içeriği `EditableText` ile okunur.
