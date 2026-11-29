# ATDD: YT5.1 — Ana sayfa

Plan: [plan.md §6 YT5.1](../plan.md), PNG 08. Yalnızca görünüm; veri katmanı ve sağlayıcılar değişmedi.

## Kabul ölçütleri

- Üstte tarih (`EEEE, d MMMM`, büyük harf) ve saate göre selamlama + ad; sağda baş harfli profil kısayolu (→ `/profil`).
- Gebelik kartı (ten): trimester rozeti, "Takvim ›", 40 çentikli halka (ortada "Bu hafta", hafta sayısı, "hafta · N gün"), "Tahmini doğum" ve "Kalan" sütunları, altında tahmin notu. Trimester çubukları yok.
- Sıradaki randevu (gök): tarih kutusu, "Yaklaşan randevun · N gün sonra", başlık, saat. Randevu yoksa beyaz kart + "Randevu ekle".
- "Bu hafta okuyabileceğin" (beyaz): başlık, en çok 2 satır özet, "Devamını oku →".
- "Kayıt ekle": Kilo, Tansiyon (→ `/takip/yeni`), Belirti (→ `/takip/belirti/yeni`), Soru (→ sıradaki randevu ya da `/randevular/yeni`).
- Renkli kart yalnızca iki: gebelik ve randevu.

## Davranış sözleşmesi

| Durum | Sonuç |
|---|---|
| Yükleniyor | iskelet (`Semantics: Yükleniyor`) |
| Gebelik yok | "Gebelik bilgilerini ekle" kartı, haftalık içerik yok |
| Randevu yok | beyaz kart "Yaklaşan randevun yok" + "Randevu ekle" |
| Hata | ilgili bölümde `ErrorState` + "Tekrar dene"; diğer bölümler kalır |
| TDT bugün / geçti / 42+ hafta | Kalan: "Bugün" / "N gün önce" / halka dolu + uyarı kutusu |
| Selamlama | 05:00–11:59 Günaydın, 12:00–17:59 İyi günler, 18:00–04:59 İyi akşamlar |
| 1.3 ölçek, 360×640 | taşma yok (halka içi 1.15'te sınırlı) |

## Tehdit modeli
Veri ve yetki değişmedi; bölümler aynı sağlayıcılardan gelir, kullanıcıya özel.

## Karar notları
- **Ana sayfadan çıkanlar:** hazırlık listesi, doktor raporu, tehlike işaretleri kartı ve 112/yakın arama alanı, eski "Araçlar" kartı. Bunların yeni yeri Araçlar sekmesidir (YT6.1). **YT6.1 birleşmeden YT5.1 tek başına birleştirilmemeli**: aksi hâlde bu girişler (özellikle 112) geçici olarak erişilemez.
- Metinler koddan: "Yaklaşan randevun", "Yaklaşan randevun yok", "Devamını oku", "Takvim" korundu; "Sıradaki randevu · 4 gün sonra" yerine "Yaklaşan randevun · N gün sonra".
- Soru sayısı veriden gelmediği için "3 soru hazır" gösterilmedi (yeni sorgu eklenmedi).
- Ölçüm formu tür parametresi almıyor: Kilo ve Tansiyon aynı formu açar.
- `PregnancyProgressCard.onOpenWeek` kaldırıldı (haftalık içerik kartı zaten aynı yere gidiyor).
- Güncellenen testler: "Merhaba, <ad>" → saate göre selamlama (`greetingText`), "24 hafta 3 gün" → halka sayısı + "hafta · 3 gün", randevu metni, ana sayfa hazırlık/tehlike/112 testleri kaldırıldı (YT6.1/YT5.2'de Araçlar ve Tehlike ekranı testlerine taşınacak).
