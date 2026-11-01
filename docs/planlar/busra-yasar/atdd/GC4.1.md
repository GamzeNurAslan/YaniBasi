---
gorev: GC4.1
sahip: busra-yasar
dal: feature/gc4-randevu-gorunumleri
oncelik: yuksek
threat_model: not-applicable
test_katmanlari: [U, W]
etkilenen_dosyalar:
  - lib/features/appointments/domain/appointment_validators.dart
  - lib/features/appointments/presentation/appointment_format.dart
  - lib/features/appointments/presentation/appointment_status_badge.dart
  - lib/features/appointments/presentation/appointment_list_view.dart
  - lib/features/appointments/presentation/appointment_form_view.dart
  - lib/features/appointments/presentation/appointment_detail_view.dart
  - test/unit/appointments/appointment_validators_test.dart
  - test/widget/appointments/appointment_list_view_test.dart
  - test/widget/appointments/appointment_form_view_test.dart
  - test/widget/appointments/appointment_detail_view_test.dart
---

# ATDD — GC4.1: Randevu görünümleri

threat_model: not-applicable — saf görünümler ve doğrulayıcılar; veri erişimi, log ve ağ yok. Randevu metinleri loglanmaz.

## Persona ve hedef
Gebelik takibinde doktor randevusunu kaydeden, listeleyen ve durumunu yöneten kullanıcı (plan.md GC4.1).

## Kabul ölçütleri
1. [Kritik] AC-1: Given yerel 14:00'te kayıtlı randevu, Then liste, form ve ayrıntıda "14:00" görünür; form `onSubmit`'te `scheduledAt` aynı yerel saattir.
2. [Kritik] AC-2: Başlık boş / >120, doktor >120, yer >200, not >2000 → alan hatası ve `onSubmit` çağrılmaz; sınırdaki değer kabul.
3. [Yüksek] AC-3: `scheduledAtWarning`: geçmiş tarih → "Bu tarih geçmişte. Geçmiş bir randevuyu kaydediyorsan sorun yok."; gelecek/aynı an → null. Uyarı engellemez, kayıt yapılabilir.
4. [Yüksek] AC-4: Liste "Yaklaşan" ve "Geçmiş" bölümlerini ayırır; durum rozeti metin + ikonla (Planlandı / Tamamlandı / İptal edildi); boş durum ve ekleme eylemi vardır.
5. [Yüksek] AC-5: Hatırlatma seçenekleri `reminderOffsetOptions` etiketleriyle; seçim `reminderOffsetMinutes` olarak gider; altında "Hatırlatma yaklaşık zamanda gelir."
6. [Yüksek] AC-6: `notificationsDenied` iken "Bildirim izni kapalı; hatırlatma gönderilemez. Ayarlardan açabilirsin." bilgi kutusu görünür; değilken görünmez.
7. [Yüksek] AC-7: Ayrıntıda "Tamamlandı olarak işaretle" ve "İptal et" onay diyaloğu ister; Vazgeç çağırmaz, onay `onChangeStatus(durum)` çağırır. Silme diyaloğu "Randevu ve soruları silinecek." der; onay `onDelete` çağırır.
8. [Orta] AC-8: Planlanmamış (tamamlandı/iptal) randevuda durum değiştirme düğmeleri yok.
9. [Orta] AC-9: Riverpod/Supabase importu yok; 1.3 yazı ölçeğinde taşma yok.

## Davranış sözleşmesi
| # | Durum | Dönen / etki | Kullanıcı ne görür | AC |
|---|---|---|---|---|
| 1 | Geçerli form | `onSubmit(AppointmentInput)` (trim; boş isteğe bağlı alan → null) | — | AC-1,5 |
| 2 | Geçersiz alan | callback yok | alan hata metni | AC-2 |
| 3 | Geçmiş tarih | kayıt engellenmez | uyarı kutusu | AC-3 |
| 4 | `errorMessage` dolu | — | hata satırı (ikon + metin) | — |
| 5 | `isSubmitting` | düğme pasif | yükleniyor | — |
| 6 | Liste boş | — | "Henüz randevu eklemedin." + "Randevu ekle" | AC-4 |
Ağ/yetki/çakışma/kısmi başarı satırları uygulanmaz: görünümler veri erişimi yapmaz; hata mesajını üst katman `errorMessage` ile verir.

## Test eşlemesi
| AC | Kimlik | Dosya | Tür |
|---|---|---|---|
| AC-2,3 | U4 | test/unit/appointments/appointment_validators_test.dart | birim |
| AC-1,4 | W6 | test/widget/appointments/appointment_list_view_test.dart | widget |
| AC-1,2,3,5,6 | W6 | test/widget/appointments/appointment_form_view_test.dart | widget |
| AC-7,8 | W6 | test/widget/appointments/appointment_detail_view_test.dart | widget |

## Kapsam dışı
Screen/controller, repository, rota, bildirim kurma (G4.x / BT4.x).

## Varsayımlar
- Plandaki `AppointmentFormView` imzasına `required String pregnancyId` eklendi: `onSubmit(AppointmentInput)` için `pregnancyId` gerekir ve view onu bilemez. Eksik parametre derleme hatası verir (sessiz boş kimlikten iyi).
- Hatırlatma seçeneklerinde olmayan bir değer (örn. 30) düzenlemede "Yok" olarak açılır.
- Tamamlandı ve İptal et eylemlerinin ikisi de onay ister (plan "durum değiştirme onayı").
- `questionsSection` sınırlı yükseklikte verilmelidir (içindeki `AppointmentQuestionsView` `Expanded` kullanır); sarma işi screen'dedir. İptal edilmiş randevuda `readOnly` bilgisini screen geçirir.
