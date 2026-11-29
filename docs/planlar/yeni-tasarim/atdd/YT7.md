---
gorev: YT7
sahip: busra-tiras (Meyrem'den devralındı, 2026-11-29)
dal: feature/yt7-takip
oncelik: yüksek
threat_model: gerekmez (yalnızca görünüm; veri katmanı değişmedi)
test_katmanlari: [W]
---

# ATDD — YT7: Takip: ölçümler ve belirtiler

## Kabul ölçütleri
1. AC-1 (13, 15): Sekme kökünde AppBar yok; ortak `TrackingHeader`: hafta etiketi + "Takip", sağda rapor kısayolu ("Doktor için rapor") ve Health Connect aktarımı; altında `AppSegmented` "Ölçümler / Belirti günlüğü" (ayrı rotalar arasında `context.go`).
2. AC-2 (13): Tür ve aralık çipleri yatay kayar; kilo grafiği (mevcut, tek renk); kayıtlar güne göre gruplu ("Bugün", "Dün · 28 Kasım", "26 Kasım Perşembe"); satır: tür ikonu + tür adı + saat (+ "Not var") + değer (mevcut biçim, `deep`, yorumsuz); geniş "Ölçüm ekle" FAB, alt boşluk FAB'ı geçiyor.
3. AC-3 (15): "Son 7 gün" şeridi (gün başına nokta, en fazla 3; bugün kil renkte; yorum yok); güne göre gruplu kayıtlar; sağda `SeverityBars`; not kum zeminli alıntı.
4. AC-4 (14): Tür seçimi dört kare kutu (seçili `seafoam` + `primary`); tansiyon alanları yan yana; kabul edilen aralık yardım metni (`measurement_limits.dart`); tarih ve saat yan yana; Kaydet `BottomActionBar`'da.
5. AC-5 (16): Şiddet seçici beş kare (`SeverityBars` + rakam; seçili `deep` dolgulu), altında seçilenin adı; **şiddet ≥ 4** ten rengi uyarı kutusu (`Disclaimers.symptoms` + "Tehlike işaretlerine bak ›"), ≤ 3 kutu yok; kayıt engellenmez. Uyarı metni her durumda bir kez görünür (BY3.2 AC-2 korunur): ≤ 3'te altta `DisclaimerText`.
6. AC-6 (27): Yükleniyor ve hata durumlarında başlık ve bölümlü kontrol yerinde.
7. AC-7: Mevcut metinler, `Key`'ler ve veri katmanı değişmedi; sağlık değerleri renklendirilmedi.

## Yapılmayanlar
- "Kayıt ekle"de tür ön seçimi: devir-ve-kararlar §3.3-1 onay bekliyor.
- Değer alanlarında büyük serif rakam (Fraunces 48): `AppTextField` stil parametresi almıyor; ortak bileşen değişikliği ayrı küçük PR ister (plan §5.8).
- Belirti formunda "Ne zaman?" çipleri: mevcut tarih/saat alanları yan yana kaldı.
- Grafikte son değerin Fraunces 32 başlığı ve "4 hf / 12 hf": mevcut `WeightChart` korundu.
- Ölçüm satırında değer sağda değil başlığın altında: "120/80 mmHg · nabız 72" gibi değerler 360 dp / 1,3'te sağa sığmıyor.

## Davranış sözleşmesi
| Durum | Ölçümler | Belirtiler |
|---|---|---|
| Yükleniyor / hata | Başlık + `AsyncValueView` | Başlık + `AsyncValueView` |
| Boş | Boş durum + ikon FAB (yazı iki kez çıkmasın) | Aynı |
| Veri | Gruplu liste + geniş FAB | Şerit + gruplu liste + geniş FAB |
| Şiddet 1–3 / 4–5 | — | Not altta / uyarı kutusu + bağlantı |

## Test eşlemesi
AC-2: `measurement_list_view_test.dart` (gün grupları), `measurement_list_screen_test.dart`. AC-3, AC-6: `symptoms_screen_test.dart`, `symptom_list_view_test.dart`. AC-4: `measurement_form_*_test.dart`, `measurement_route_test.dart`. AC-5: `symptom_form_severity_test.dart` (yeni), `symptom_form_view_test.dart`. AC-1: `symptom_route_test.dart` ("Belirti günlüğü" geçişi). Görsel: 360 dp'de test ortamında çizilip PNG 13–16 ile karşılaştırıldı.

## Grup 2 (karar §3.3-1 onaylandı)
- **AC-7 Tür ön seçimi:** Listede tür seçiliyken "Ölçüm ekle" `/takip/yeni?tur=<dbValue>` açar, form o türle başlar; "Tümü"de `?tur` yok, form kiloyla başlar. Bilinmeyen `tur` → kilo.
- **AC-8 Büyük serif rakam:** Değer alanları (kilo, büyük/küçük tansiyon, nabız, kan şekeri) yeni ortak `BigValueField` (Fraunces 48, `deep`, renklendirme yok). İsteğe bağlı nabız ve not `AppTextField` olarak kalır. `labeledField` yeni bileşeni de tanır.

Test eşlemesi: AC-7 `measurement_list_screen_test.dart` ("tür ön seçimi"), `measurement_form_view_test.dart` ("tür ön seçimi": `initialType`, `typeFromQuery`); AC-8 mevcut form testleri (`labeledField`). Görsel: PNG 14 ile 360 dp'de.
