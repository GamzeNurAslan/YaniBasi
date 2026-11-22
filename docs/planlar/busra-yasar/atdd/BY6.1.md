---
gorev: BY6.1
sahip: busra-yasar
dal: test/by6-fonksiyonel
oncelik: yuksek
threat_model: not-applicable
test_katmanlari: [W]
etkilenen_dosyalar:
  - test/widget/app/measurement_route_test.dart
  - docs/test-kayitlari/fonksiyonel-hafta6.md
---

# ATDD — BY6.1: Fonksiyonel testler

threat_model: not-applicable — yeni tablo, yetki veya log yok; yalnızca sentetik veriyle test ve kayıt belgesi.

## Persona ve hedef
Demo öncesi her özelliğin uçtan uca çalıştığını kanıtlamak isteyen ekip (plan.md BY6.1).

## Kabul ölçütleri
1. [Yüksek] AC-1: Her özellik (form, gebelik düzenleme/sonlandırma, haftalık içerik, 4 ölçüm türü, randevu+soru+not, hazırlık listesi, tehlike işaretleri) için senaryo tablosu var; otomatik sonuçlar gerçek test çıktısına bağlı.
2. [Yüksek] AC-2: W3, W5, W6 senaryoları testing-strategy §5 ile karşılaştırıldı; eksik olan test yazıldı.
3. [Orta] AC-3: Elle denenecek (yerel/bulut) satırlar "bekliyor" işaretli; sonuç uydurulmaz.

## Davranış sözleşmesi
Yeni üretim kodu yok; yalnızca test. Kısmi başarı / sessiz başarı: kaydet sonrası "listede görünür" yeniden okunan veriden doğrulanır.

## Test eşlemesi
| AC | Kimlik | Dosya | Tür |
|---|---|---|---|
| AC-2 | W5 | test/widget/app/measurement_route_test.dart (tansiyon, nabız, kan şekeri) | widget |

## Kapsam dışı
Üretim kodu, hata düzeltme (bulgular issue olur).

## Varsayımlar
- W3 ve W6 senaryoları mevcut testlerle tam karşılanıyor; W5'te yalnız kilo için rota testi vardı, eksik buydu.
