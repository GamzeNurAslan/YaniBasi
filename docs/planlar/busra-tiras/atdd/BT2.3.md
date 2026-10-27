---
gorev: BT2.3
sahip: busra-tiras
dal: feature/bt2-baslangic-formu
oncelik: kritik
threat_model: done
test_katmanlari: [W]
etkilenen_dosyalar:
  - lib/features/pregnancy/presentation/onboarding_screen.dart
  - lib/features/pregnancy/presentation/pregnancy_edit_screen.dart
  - lib/features/pregnancy/presentation/end_pregnancy_dialog.dart
  - lib/app/router.dart
  - test/widget/pregnancy/onboarding_screen_test.dart
  - test/widget/pregnancy/pregnancy_edit_screen_test.dart
  - test/widget/app/pregnancy_flow_test.dart
  - test/helpers/pump_app.dart
---

# ATDD — BT2.3: Başlangıç formu ve gebelik düzenleme

Not: Büşra Tıraş'ın işi Meyrem'in isteğiyle Claude Code tarafından yapıldı.

## Persona ve hedef
Rızasını vermiş ama aktif gebeliği olmayan kullanıcı; adını ve SAT/TDT'sini girip takibi başlatır. Aktif gebeliği olan kullanıcı tarihlerini düzeltir ya da takibi sonlandırır.

## Kabul ölçütleri
1. [Kritik] AC-1: Yeni kullanıcı `/baslangic` formunu doldurup "Başla"ya basınca fake repository'ye doğru tarih iletilir (`create`), yönlendirme kullanıcıyı `/ana-sayfa`'ya götürür ve hesaplanan hafta görünür.
2. [Kritik] AC-2: Ad değiştiyse `updateDisplayName` çağrılır, değişmediyse çağrılmaz; ad önce, gebelik sonra kaydedilir.
3. [Kritik] AC-3: `/profil/gebelik` mevcut tarihlerle açılır, ad alanı yoktur; "Kaydet" `updateDates` çağırır, başarıda `/profil`'e döner.
4. [Kritik] AC-4: "Gebelik takibini sonlandır" → diyalog; "Doğum gerçekleşti" → `end(completed, bugün)`, "Takibi sonlandır" → `end(ended, bugün)`, "Vazgeç" → hiçbir çağrı yok. Sonrasında `/baslangic`'a dönülür.
5. [Yüksek] AC-5: Çakışma/ağ hatasında formun üstünde `userMessageOf` mesajı görünür; form girdisi kaybolmaz, ekran açılışa yönlenmez.
6. [Yüksek] AC-6: Gönderim sürerken düğme devre dışı + gösterge (çift tıklama yok).
7. [Orta] AC-7: Profil ekranındaki "Gebelik bilgilerini düzenle" `/profil/gebelik`'e gider.
- AC-S1: Tarih, ad ve hata ayrıntısı log'a yazılmaz; kullanıcıya `e.toString()` gösterilmez.
- AC-S2: `user_id` gönderilmez (repository, BT2.2); başkasının gebeliği güncellenemez (RLS, M2.1).

## Davranış sözleşmesi
| # | Durum | Dönen / görünen | Yan etki | AC |
|---|---|---|---|---|
| 1 | Geçerli form | ana sayfa | `create` (+ ad değiştiyse `updateDisplayName`) | AC-1, AC-2 |
| 2 | Geçersiz form | alan hataları, gönderilmez | yok | (BY1.1) |
| 3 | Aktif gebelik zaten var (23505) | `ConflictFailure` mesajı formun üstünde | yok | AC-5 |
| 4 | Ağ hatası | `NetworkFailure` mesajı | yok | AC-5 |
| 5 | Yetkisiz (42501) | `UnauthorizedFailure` mesajı | yok | AC-5 |
| 6 | Kısmi başarı: ad kaydedildi, gebelik kaydedilemedi | gebelik hatası görünür; yeniden denemede ad değişmediği için tekrar yazılmaz | ad kalıcı | AC-2, AC-5 |
| 7 | Hiçbir şey olmadı ama hata yok (güncelleme 0 satır) | repository `UnauthorizedFailure` fırlatır (BT2.2) → mesaj görünür | yok | AC-5 |
| 8 | Sonlandırma | `/baslangic` | `end` | AC-4 |

Kısmi başarı notu: ad kaydı başarılı, `create` başarısızsa kullanıcı aynı formda hata görür. Ad profilde kalıcı olduğundan sonraki denemede "ad değişmedi" yoludur.

## Test eşlemesi
| AC | Dosya | Tür |
|---|---|---|
| AC-1, 2, 5, 6 | test/widget/pregnancy/onboarding_screen_test.dart | W3 |
| AC-3, 4, 5 | test/widget/pregnancy/pregnancy_edit_screen_test.dart | W3 |
| AC-1, 3, 4, 7 | test/widget/app/pregnancy_flow_test.dart (gerçek `pregnancyGateProvider` ile) | W |

## Kapsam dışı
Profil ekranında ad kaydetmenin router'da bağlanması (`_ProfileRoute.onSaveDisplayName` boş; BT1.4/BT1.5 kapsamı), randevu ve ölçüm verileri.

## Varsayımlar
- Sonlandırma diyalogu metinleri `docs/ui/ekran-akislari.md` §2.3'ten (†): başlık "Gebelik takibini sonlandırmak istiyor musun?", gövde "İstediğin zaman yeni bir takip başlatabilirsin."
- "Kaydet" başarısında `/profil`'e `context.go` ile dönülür (ekran-akislari: "Kaydet → /profil").
