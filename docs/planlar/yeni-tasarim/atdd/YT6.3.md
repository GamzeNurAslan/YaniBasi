# YT6.3 — Doğum planı raporda (PNG 24, 25, 33)

## Kabul ölçütleri
- **AC-1:** `ReportOptions.includeBirthPlan` (varsayılan `false`; `==`/`hashCode` içerir).
- **AC-2:** Rapor seçeneklerinde "Ek bölümler" altında "Doğum planı" anahtarı, alt yazı "N tercih"; plan boşsa pasif + "Henüz tercih yok"; plan yüklenmediyse anahtar yok. Varsayılan doğum planı ekranındaki "Doktor raporuna ekle" (yerelde saklanır).
- **AC-3:** Açıkken önizleme ve PDF'te "Doğum planı" bölümü: cevaplanan sorular "Soru: Seçenek", not varsa son satır "Not: …". Kapalıyken bölüm yok. Yalnızca doğum planı seçiliyse rapor boş sayılmaz.
- **AC-4:** Veri yerel depodan (`birthPlanProvider`) rapor sağlayıcısında okunur, builder'a `ReportData` ile gider.

## Güvenlik notu
PDF cihazda üretilir; doğum planı cihazdan kendiliğinden çıkmaz, yalnızca kullanıcı paylaşırsa gider. Rapor seçeneklerindeki gizlilik notu yeterli; `/threat-model` gerekmez (plan YT6.3).

## Davranış sözleşmesi
| Durum | Sonuç |
|---|---|
| Anahtar kapalı | `birthPlan` boş, `birthPlanNote` null, PDF'te bölüm yok |
| Anahtar açık, not boşluk | yalnızca soru satırları |
| Eski doğum planı JSON (`includeInReport` yok) | `false` |

## Test eşlemesi
AC-1, AC-3: `test/unit/report/report_birth_plan_test.dart` (satırlar, eşitlik, PDF açıkken büyür); AC-2: `report_options_view_test.dart` ("doğum planı" grubu); AC-4 + yerel saklama: `report_birth_plan_test.dart` (BirthPlan JSON), `local_tools_test.dart` ("rapor anahtarı").
