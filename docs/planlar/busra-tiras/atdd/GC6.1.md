---
gorev: GC6.1
sahip: busra-tiras
dal: feature/gc6-arayuz-cilasi
oncelik: yuksek
threat_model: n/a (yalnızca arayüz metni, düzen ve gezinme; veri erişimi değişmiyor)
test_katmanlari: [W]
etkilenen_dosyalar:
  - lib/core/widgets/unsaved_changes_scope.dart
  - lib/features/measurements/presentation/measurement_list_view.dart
  - lib/features/measurements/presentation/measurement_form_view.dart
  - lib/features/measurements/presentation/measurement_form_screen.dart
  - lib/features/appointments/presentation/appointment_list_view.dart
  - lib/features/appointments/presentation/appointment_detail_view.dart
  - lib/features/appointments/presentation/appointment_detail_screen.dart
  - lib/features/appointments/presentation/appointment_form_view.dart
  - lib/features/appointments/presentation/appointment_form_screen.dart
  - lib/features/appointments/presentation/appointment_questions_view.dart
  - lib/features/symptoms/presentation/symptom_list_view.dart
  - lib/features/symptoms/presentation/symptom_form_view.dart
  - lib/features/pregnancy/presentation/onboarding_view.dart
  - lib/features/pregnancy/presentation/pregnancy_edit_screen.dart
  - lib/features/content/presentation/week_detail_screen.dart
  - docs/ui/ekran-akislari.md
---

# ATDD — GC6.1: Arayüz cilası

## Persona ve hedef
Gebe kullanıcı uygulamayı küçük bir telefonda, büyük yazıyla kullanır. Hiçbir ekran taşmamalı. Metinler her ekranda aynı dili konuşmalı ([ekran-akislari](../../../ui/ekran-akislari.md)). Yarım bıraktığı form, geri tuşuyla sessizce kaybolmamalı.

## Kabul ölçütleri (Given/When/Then)
1. [Kritik] AC-1: Given 360×800 dp ve yazı ölçeği 1,3, When her rota açılır, Then taşma hatası yok; dokunma alanları ≥ 48 dp ve etiketli; her `IconButton`'da `tooltip` var.
2. [Kritik] AC-2: Given ölçüm, randevu, belirti ya da gebelik formunda bir değişiklik, When geri tuşuna basılır, Then "Değişiklikler kaydedilmesin mi?" sorulur. "Vazgeç" formda bırakır, değerler korunur. "Kaydetmeden çık" önceki ekrana döner, kayıt yapılmaz.
3. [Yüksek] AC-3: Değişiklik yoksa ya da geri dönülecek ekran yoksa (`/baslangic`) soru sorulmaz. Kaydetme sonrası yönlendirme (`go`) soruyu tetiklemez.
4. [Yüksek] AC-4: Onay diyalogları §2.3'teki başlık, gövde ve düğme metinlerini kullanır (ölçüm, randevu, soru ve belirti silme; randevu iptali; tamamlama).
5. [Yüksek] AC-5: Boş durumlar §3.2'deki metinleri kullanır. Ölçüm listesinde filtre seçiliyken "Bu aralıkta ölçüm yok."; randevularda geçmiş boşsa "Geçmiş randevun yok.".
6. [Orta] AC-6: Bulunamayan kayıt: "Bu ölçüm bulunamadı." / "Bu randevu bulunamadı.".
7. [Orta] AC-7: Haftalık içerik yüklenemezse "İçerik yüklenemedi. Tekrar dene." gösterilir; teknik ayrıntı gösterilmez.
8. [Orta] AC-8: Randevunun notu yoksa "Randevu notu ekle" düzenlemeyi açar.
9. [Orta] AC-9 (BT6.1 B2): `/profil/gebelik` ilk yüklemede hata alırsa sonsuz gösterge yerine `ErrorState` + "Tekrar dene" gösterir.
10. [Yüksek] AC-10: GC1.0 belgesinde her ekran için ✓ (§6).

## Test eşlemesi
| AC | Test | Tür |
|---|---|---|
| AC-1 | geçici tarama (22 rota, 360×800, 1,3; commit'lenmedi, sonuç belgede §6) | W |
| AC-2, AC-3 | `test/widget/core/widgets/unsaved_changes_scope_test.dart`, `test/widget/app/unsaved_changes_route_test.dart` | W |
| AC-4 | `appointment_detail_view_test.dart`, `appointment_detail_screen_test.dart`, mevcut silme testleri | W |
| AC-5 | `measurement_list_view_test.dart`, `appointment_list_view_test.dart`, `symptom_list_view_test.dart` | W |
| AC-6 | `measurement_form_screen_test.dart`, `appointment_form_screen_test.dart`, `appointment_detail_screen_test.dart` | W |
| AC-7 | `week_detail_screen_test.dart` | W |
| AC-8 | `appointment_detail_view_test.dart` | W |
| AC-9 | `pregnancy_edit_screen_test.dart` | W |

## Kararlar
- Kaydedilmemiş değişiklik diyaloğunun gövdesi ("Yaptığın değişiklikler kaybolacak.") ve düğmesi ("Kaydetmeden çık") belgede yoktu. §2.3 biçiminde belirlendi ve belgeye eklendi.
- Randevuyu tamamlama diyaloğu belgede yoktu. İptal diyaloğuyla aynı biçimde belirlendi ("İşaretle").
- Belirti uyarısında belge ile kod farklıydı. Kod BY3.2 planındaki "112'yi ara" metnini kullanıyor; plan daha yeni ve acil durumu kapsıyor. Bu yüzden belge güncellendi, kod değişmedi.
- Başkalarının dosyaları (GC3.1 Gamze; GC4.1, BY1.1, BY2.2, BY3.2, BY4.1 ve `core/widgets`, `docs/ui` Büşra Yaşar) GC6.1 adımı gereği düzeltildi. Sahipleri PR'a gözden geçirici olarak eklendi.
