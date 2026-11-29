---
gorev: BT7.H4
sahip: busra-tiras
dal: feature/bt7-health-connect
oncelik: yüksek
threat_model: done
test_katmanlari: [U, W]
---

# ATDD — BT7.H4: Health Connect'ten ölçüm aktarma (dört tür)

## Kabul ölçütleri
1. [Kritik] AC-1: "Kayıtları oku" kilo, tansiyon, kan şekeri ve nabız kayıtlarını (son 30 gün, gebelikten önce değil) listeler; kullanıcı seçip "Seçilenleri ekle"ye basmadan hiçbir kayıt yazılmaz.
2. [Kritik] AC-2: Tansiyon: sistolik ve diyastolik aynı kayıt kimliğiyle eşleşir; yarım kayıt alınmaz; değerler karışmaz.
3. [Kritik] AC-3: Kan şekeri mg/dL, tam sayı; seçili kan şekeri kaydının ölçüm koşulu seçilmeden ekleme düğmesi kapalı ve ipucu görünür.
4. [Kritik] AC-4: Nabız: dinlenme nabzı ve tek örnekli kayıtlar listelenir; çok örnekli seriler listelenmez, ortalama üretilmez; ekranda tek cümlelik not.
5. [Yüksek] AC-5: Elle girişin aralıkları dışındaki kayıtlar soluk ve seçilemez ("Girilebilir aralığın dışında").
6. [Yüksek] AC-6: Daha önce aktarılan kayıt "Zaten eklendi" diye soluk ve seçilemez; eklerken sunucuda zaten varsa atlanır ve sayılır ("N kayıt zaten vardı").
7. [Yüksek] AC-7: İzin yok / Health Connect yok / kayıt yok durumları boş durumla; hata metni `userMessageOf` ile, teknik ayrıntı gösterilmez.
8. [Yüksek] AC-8: Tür çipleri sayılarıyla; çip kapatınca o tür listeden gizlenir.
9. [Orta] AC-9: 360 dp ve 1.3 yazı ölçeğinde taşma yok; "Health Connect ve gizlilik" gizlilik ekranını açar, geri tuşu aktarıma döner.
- AC-S1: Manifest yalnızca beş okuma iznini ister (`READ_WEIGHT`, `READ_BLOOD_PRESSURE`, `READ_BLOOD_GLUCOSE`, `READ_HEART_RATE`, `READ_RESTING_HEART_RATE`); yazma, geçmiş, arka plan yok.
- AC-S2: Kayıtlar `source = 'health_connect'` ve `<tür>:<kayıt kimliği>` ile yazılır; `user_id` gönderilmez (BT7.H1 kısıtı tekrarı engeller).
- AC-S3: Kullanıcı değişince önceki kullanıcının okuması bellekten atılır. Okunan değerler loglanmaz, cihaza yazılmaz.
- AC-S4: Varsayılan gerçek kaynak; uydurma kaynak yalnızca `HEALTH_SOURCE=fake` ve testlerde, ekranda "Prototip" notuyla.

## Davranış sözleşmesi
| Durum | Ekran | Alt düğme | AC |
|---|---|---|---|
| Başlangıç | açıklama | "Kayıtları oku" | AC-1 |
| Health Connect yok | boş durum "kullanılamıyor" | "Kayıtları oku" | AC-7 |
| İzin yok | boş durum "izni verilmedi" | "Kayıtları oku" | AC-7 |
| Okuma hatası | `userMessageOf` metni | "Kayıtları oku" | AC-7 |
| Kayıt yok | boş durum + nabız notu | "Takibe dön" | AC-7 |
| Kayıtlar var | çipler + liste + notlar | "Seçilenleri ekle (N)" (kan şekeri koşulsuzsa kapalı) | AC-1…AC-6, AC-8 |
| Eklendi | "N kayıt eklendi." (+ zaten vardı) | "Takibe dön" | AC-6 |
| Yazma hatası | hata metni, yazılanlar "Zaten eklendi" | "Seçilenleri ekle (N)" | AC-6 |

## Test eşlemesi
AC-2, AC-3 (yuvarlama, bağlam zorunlu), AC-4, AC-5: `test/unit/health_import/health_import_test.dart`. AC-1, AC-3, AC-6, AC-7, AC-S2, AC-S3: `test/unit/health_import/health_import_controller_test.dart`. AC-1, AC-3, AC-4, AC-6, AC-7, AC-8, AC-9: `test/widget/health_import/health_import_route_test.dart`. AC-S1: `test/unit/health_import/health_permissions_test.dart`. AC-S4: `health_connect_data_source.dart` sağlayıcısı; gerçek cihaz BT7.H5.

## Tehdit modeli (kısa)
- Fazla izin → AC-S1. Arka planda sessiz okuma → okuma yalnızca düğmeyle (AC-1), arka plan izni yok. Başka kullanıcının verisine yazma → RLS + `user_id` istemciden gönderilmez (AC-S2). Paylaşılan cihazda önceki kullanıcının okuması → AC-S3. Kopya kayıtla grafiğin bozulması → AC-6 (veritabanı kısıtı). Yanlış eşleşmiş tansiyon → AC-2.
