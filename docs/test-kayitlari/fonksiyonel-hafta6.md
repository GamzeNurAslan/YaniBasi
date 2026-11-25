# Fonksiyonel test kaydı — hafta 6 (BY6.1)

- **Hazırlayan:** Büşra Yaşar (Claude Code ile)
- **Tarih:** 2026-11-22
- **Kod:** `main` @ `0c9bf6c` + bu dal
- **Veri:** yalnızca sentetik
- **Sonuç işaretleri:** ✓ geçti · ✗ başarısız · ⏳ elle denenecek (henüz yapılmadı)

"Otomatik" sütunu widget testleridir (`flutter test`, fake repository). "Yerel" ve "Bulut" sütunları emülatör/cihazda elle denenir; Elle sütunları BY6.F1'de (2026-11-25) dolduruldu: **Yerel** = Pixel 7 emülatörü (Android 13) + yerel Supabase, release APK; **Bulut** = Samsung SM-A245F gerçek telefon (Android 16) + bulut demo projesi, release APK. Sonuçlar elle denenip kullanıcı tarafından bildirildi.

## Senaryolar

| # | Özellik | Adım | Beklenen | Otomatik | Yerel | Bulut | Not |
|---|---|---|---|---|---|---|---|
| 1 | Başlangıç formu (W3) | İki tarih de boş, Kaydet | Hata metinleri, gönderilmez | ✓ `onboarding_view_test` | ✓ | ✓ | |
| 2 | Başlangıç formu | Gelecek SAT gir | Hata, gönderilmez | ✓ `onboarding_view_test` | ✓ | ✓ | |
| 3 | Başlangıç formu | Geçerli SAT, Kaydet | Ana sayfa, hesaplanan hafta | ✓ `pregnancy_flow_test` | ✓ | ✓ | |
| 4 | Gebelik düzenleme | Tarihi değiştir, Kaydet | Profile dönülür | ✓ `pregnancy_flow_test`, `pregnancy_edit_screen_test` | ✓ | ✓ | |
| 5 | Gebelik sonlandırma | "Doğum gerçekleşti" / "Takibi sonlandır" | Başlangıç formuna dönülür | ✓ `pregnancy_edit_screen_test`, `pregnancy_flow_test` | ✓ | ✓ | |
| 6 | Haftalık içerik | Ana sayfa → Devamını oku | Aynı haftanın detayı; taslak "hazırlanıyor" | ✓ `home_screen_test`, `week_detail_screen_test` | ✓ | ✓ | |
| 7 | Ölçüm: kilo (W5) | 65,5 gir, Kaydet | Listede "65,5 kg" | ✓ `measurement_route_test` | ✓ | ✓ | |
| 8 | Ölçüm: tansiyon | 120/80, Kaydet | Listede "120/80 mmHg" | ✓ `measurement_route_test` (yeni) | ✓ | ✓ | |
| 9 | Ölçüm: nabız | 72, Kaydet | Listede "72 atım/dk" | ✓ `measurement_route_test` (yeni) | ✓ | ✓ | |
| 10 | Ölçüm: kan şekeri | 95 + Açlık, Kaydet | Listede "95 mg/dl" | ✓ `measurement_route_test` (yeni) | ✓ | ✓ | |
| 11 | Ölçüm doğrulama | Aralık dışı değer | Hata, gönderilmez | ✓ `measurement_form_view_test` | ✓ | ✓ | |
| 12 | Ölçüm silme | Sil → onay | Kayıt kalkar; hata → SnackBar | ✓ `measurement_list_screen_test` | ✓ | ✓ | |
| 13 | Randevu (W6) | Randevu ekle/düzenle/iptal/sil | Liste ve rozet güncellenir | ✓ `appointment_*_test` | ✓ | ✓ | |
| 14 | Randevu soruları | Soru ekle, işaretle, sırala, sil | Sıra ve işaret korunur | ✓ `appointment_detail_screen_test` | ✓ | ✓ | |
| 15 | Randevu notu | Cevap notu ekle | Kaydedilir, yeniden okunur | ✓ `appointment_detail_screen_test` | ✓ | ✓ | |
| 16 | İptal edilmiş randevu | Detayı aç | Sorular salt okunur | ✓ `appointment_detail_screen_test` | ✓ | ✓ | |
| 17 | Hazırlık listesi (W7) | İşaretle / kaldır; ağ hatası | İlerleme güncellenir; hatada geri alınır | ✓ `checklist_screen_test` | ✓ | ✓ | |
| 18 | Tehlike işaretleri | Ekranı aç, 112 | İşaretler, kaynak, `tel:112` | ✓ `danger_signs_screen_test` | ✓ | ✓ | |

## W3 / W5 / W6 kapsam denetimi (testing-strategy §5)

| ID | Senaryo | Durum |
|---|---|---|
| W3 | İki tarih boş engeli; gelecek SAT; kayıt sonrası ana sayfa | Tam (önceden) |
| W5 | Boş durum; tür→alanlar; aralık dışı hata | Tam (önceden) |
| W5 | Kaydet → listede görünür | **Eksikti:** yalnız kilo vardı; tansiyon, nabız, kan şekeri bu PR'da eklendi |
| W6 | Soru ekleme/işaretleme/sıralama; iptal görünümü | Tam (önceden) |

## Otomatik sonuç

- `flutter test` (tam paket): bkz. günlük girdisi.

## Elle sonuçlar (BY6.F1)

- Yerel ve bulut sütunlarında 18/18 ✓. Hata bulunmadı, issue açılmadı.
- Hafta 6 cihaz testinde bulunan tek hata (ağ yokken açılış, madde 10) bu senaryo listesinde değil: #178 ([cihaz-hafta6.md](cihaz-hafta6.md)).
- Denenmeyen: hazırlık listesinde ağ hatasında geri alma (senaryo 17'nin ikinci yarısı), yalnızca otomatik testle kapsanıyor.
