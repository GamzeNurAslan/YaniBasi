---
gorev: BY5.3
sahip: busra-yasar
dal: feature/by5-rapor-secimi
oncelik: yuksek
threat_model: not-applicable
test_katmanlari: [W]
etkilenen_dosyalar:
  - lib/features/report/presentation/report_options_view.dart
  - test/widget/report/report_options_view_test.dart
---

# ATDD — BY5.3: Rapor seçim görünümü

threat_model: not-applicable — yeni tablo, kolon, yetki yok; görünüm yalnızca `ReportOptions` üretir, veri okumaz, loglamaz.

## Persona ve hedef
Doktora gitmeden önce hangi kayıtların rapora gireceğini seçen kullanıcı (plan.md BY5.3).

## Kabul ölçütleri
1. [Kritik] AC-1: Given varsayılan açılış ("Son 30 gün", tüm türler, randevular ve sorular açık), When "Önizle", Then `onPreview` `from = bugün−30`, `to = bugün 23:59:59.999`, dört tür, `includeAppointments/includeQuestions = true` ile çağrılır.
2. [Yüksek] AC-2: "Gebelik başından beri" ön ayarı `from`'u `pregnancyStart` (yalnızca tarih) yapar; `pregnancyStart` yoksa bu ön ayar görünmez.
3. [Kritik] AC-3: Tür onay kutuları seçimi `types`'a yansıtır.
4. [Kritik] AC-4: Hiç tür seçili değilse ve "Randevuları ekle" kapalıysa "Önizle" devre dışı; randevu açıkken etkin.
5. [Yüksek] AC-5: "Randevuları ekle" kapalıyken "Soruları ve notları ekle" devre dışı ve `includeQuestions=false` döner.
6. [Yüksek] AC-6: Alt metin: "Rapor yalnızca bu telefonda oluşturulur. Paylaşıp paylaşmamaya sen karar verirsin."
7. [Orta] AC-7: 360 dp, yazı ölçeği 1.3'te taşma yok.

## Davranış sözleşmesi
| # | Durum | Etki | Kullanıcı ne görür | AC |
|---|---|---|---|---|
| 1 | Varsayılan | önizleme tam seçimle | Son 30 gün seçili | AC-1 |
| 2 | Tür yok + randevu kapalı | callback yok | Önizle pasif | AC-4 |
| 3 | Randevu kapalı | questions=false | Soru anahtarı pasif | AC-5 |
| 4 | Başlangıç yok | — | Başlangıç ön ayarı yok | AC-2 |

## Test eşlemesi
| AC | Kimlik | Dosya | Tür |
|---|---|---|---|
| AC-1..7 | W6 | test/widget/report/report_options_view_test.dart | widget |

## Kapsam dışı
Sağlayıcı/ekran bağlama (BT5.2), PDF.
