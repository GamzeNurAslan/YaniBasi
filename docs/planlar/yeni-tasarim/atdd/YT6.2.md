# YT6.2 — Yerel araçlar: doğum planı, su, rutin, isimler, acil kişi (PNG 33, 34, 36, 38, 39)

Veri değişikliği (plan izinli): `EmergencyContact.relation` (isteğe bağlı), `BirthPlan.includeInReport` (YT6.3). İkisi de yalnızca yerel depoda; eski JSON sorunsuz okunur.

## Kabul ölçütleri
- **AC-1 Doğum planı (33):** ten kart "Tercihlerin, tek sayfada" + açıklama + "Doktor raporuna ekle" anahtarı (YT6.3 ile aynı grupta); "Tercihlerin · N/5 cevaplandı"; her soru beyaz kartta tek seçimli çipler; "Notlarım" alanı + "Notu kaydet"; not metni `DisclaimerText`.
- **AC-2 Su (34, üst kart):** gök kart, "Su", büyük serif "N / M bardak" + "bugün", hedef kadar bardak simgesi (dolu beyaz + çam ikon, boş yarı saydam + soluk ikon; tek satıra sığar), "Bir bardak ekle" + "Bir bardak geri al". Hatırlatıcı YT10'da.
- **AC-3 Rutin (38):** bal kart "Bugün N/M tamam" + ilerleme; ayırıcılı liste (onay kutusu + sil); alan + "Ekle"; not `DisclaimerText`.
- **AC-4 İsimler (39):** alan + "Ekle"; "Favoriler" ve "Diğer adaylar" listeleri; isim Fraunces; yıldız (`Icons.star` kil / `Icons.star_border` soluk; tek dolgulu ikon).
- **AC-5 Acil kişi (36):** açıklama, Adı (ikonlu), **Yakınlığı** çipleri (Eşim, Annem, Kardeşim, Arkadaşım, Diğer), Telefon (ikonlu), "Böyle görünecek" önizlemesi (koyu kart, 112 + kişi düğmesi), Kaydet, gizlilik notu. "Rehberden seç" çizilmedi (paket gerekir).
- **AC-6 Düğme etiketi:** Türkçe ek yazılmaz (kod "kişisini ara" biçimini kullanıyor); yakınlık varsa " · eşim" (küçük harf), "Diğer" eklenmez. Araçlar kartı, ana sayfa düğmesi ve acil kişi ekranı aynı etiketi kullanır (`EmergencyContact.callLabel`).

## Davranış sözleşmesi
| Durum | Sonuç |
|---|---|
| Eski JSON `{"name","phone"}` | okunur, `relation == null`, etiket "Mehmet kişisini ara" |
| `relation: ""` ya da bilinmeyen | `null` |
| `relation: "Eşim"` | "Mehmet kişisini ara · eşim" |
| `relation` yok | JSON'a anahtar yazılmaz (eski biçim) |

## Test eşlemesi
AC-1: `local_tools_test.dart` (doğum planı, rapor anahtarı); AC-2: su testi ("2 / 8 bardak"); AC-3, AC-4: `local_tools_test.dart`; AC-5, AC-6: `tools_domain_test.dart` ("acil kişi yakınlığı"), `local_tools_test.dart` ("yakınlık"). Görsel: PNG 33, 34, 36, 38 ile 360 dp'de.
