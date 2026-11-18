---
gorev: GC5.2
sahip: meyrem
dal: feature/gc5-pdf
oncelik: yuksek
threat_model: done
test_katmanlari: [U, W]
etkilenen_dosyalar:
  - lib/features/report/data/report_pdf_builder.dart
  - lib/features/report/data/report_share.dart
  - lib/features/report/domain/report_format.dart
  - lib/features/report/presentation/report_preview_screen.dart
  - assets/fonts/
  - test/unit/report/report_pdf_builder_test.dart
  - test/widget/report/report_preview_screen_test.dart
---

# ATDD — GC5.2: PDF üretimi ve paylaşım

## Persona ve hedef
Doktoruna rapor götürmek isteyen kullanıcı: seçtiği aralığın raporunu PDF olarak paylaşır; Türkçe karakterler doğru çıkar; paylaşımı kendisi başlatır.

## Kullanıcı hikâyesi
Kullanıcı olarak raporumu önizleyip "Paylaş"a basınca PDF'i telefonumdaki bir uygulamayla paylaşmak istiyorum; hiçbir şey sunucuya gitmesin.

## Kabul ölçütleri
1. [Yüksek] AC-1: `buildReportPdf` çıktısı `%PDF` ile başlar; boş rapor da PDF üretir.
2. [Yüksek] AC-2: Türkçe karakterler (ğ, ş, ı, İ, ö, ü, ç) için Noto Sans gömülür; PDF üretimi bu karakterlerle hata vermez.
3. [Kritik] AC-3: Paylaşımı yalnızca kullanıcı "Paylaş"a basarak başlatır; veri varken buton açık, boş raporda kapalı.
4. [Kritik] AC-4: PDF yalnızca cihazda üretilir ve sistem paylaşım penceresine verilir; ağa/Storage'a gönderilmez (`lib/features/report` içinde `storage`/`upload` yok).
5. [Orta] AC-5: Üretim sırasında `isGenerating` (buton yükleniyor); hata olursa genel mesaj "Rapor paylaşılamadı. Tekrar dene." (hata metni gösterilmez).
- AC-S1 (gizlilik): Hata ve log'a ölçüm, not veya soru yazılmaz.

## Davranış sözleşmesi
| # | Durum | Dönen / hata | Yan etki | Kullanıcı ne görür | AC |
|---|---|---|---|---|---|
| 1 | Veri var, "Paylaş" | PDF baytları | geçici dosya + paylaşım penceresi | sistem paylaşım penceresi | AC-3 |
| 2 | Boş rapor | Paylaş kapalı | yok | "Bu aralıkta kayıt yok." | AC-3 |
| 3 | Üretim sürüyor | — | — | buton yükleniyor | AC-5 |
| 4 | Üretim/paylaşım hata fırlatır | yakalanır | yok | "Rapor paylaşılamadı. Tekrar dene." | AC-5 |
| 5 | Kullanıcı paylaşımı iptal eder | — | — | önizlemede kalır | AC-3 |

Kısmi başarı: PDF üretildi ama paylaşım açılamadı → hata mesajı; veri değişmez.

## Test eşlemesi
| AC | Dosya | Tür |
|---|---|---|
| AC-1, AC-2 | test/unit/report/report_pdf_builder_test.dart | U |
| AC-3, AC-5 | test/widget/report/report_preview_screen_test.dart | W |
| AC-4 | `git grep` (verify) | — |

## Kapsam dışı
Bilgilendirme diyaloğu, dosya adı, geçici dosyanın silinmesi (M5.1). Gerçek cihazda paylaşım denemesi (okul projesi).

## Varsayımlar
- Dosya adı M5.1'e kadar sabit `yanibasi-rapor.pdf`.
- Fontlar `assets/fonts/` içinde, lisans `OFL.txt`.
