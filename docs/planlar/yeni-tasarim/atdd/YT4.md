# ATDD: YT4 — Giriş akışı

Plan: [plan.md §6 YT4](../plan.md). Yalnızca görünüm; metinler koddan, rıza metni ve sürümü (`2026-10-v1`) değişmez.

## Kabul ölçütleri

- **Açılış:** tam ekran çam zemin, marka işareti, "Yanıbaşı" (Fraunces), "Her hafta, yanı başında.", alt not; hata/yavaş durumunda `ErrorState` + "Tekrar dene".
- **Giriş:** üstte ten rengi marka paneli ve slogan; alanlar etiketi üstte, ikonlu; "Şifremi unuttum" sağa hizalı; öğrenci notu. Klavye açıkken ya da ekran < 700 dp iken panel yerine küçük marka satırı (form taşmaz).
- **Kayıt:** `StepProgress(0)` ve "Kayıt ol" alt çubukta.
- **Rıza:** `StepProgress(1)`; dört soru-cevap (`consentSummary`, `consentBody`'den); "Tam metni oku" paneli `consentBody`'yi aynen gösterir; onay kutusu işaretlenmeden "Onayla" pasif.
- **Başlangıç:** `StepProgress(2)`; iki radyo kartı (seçili kart çam kenarlıklı); gömülü takvim (`CalendarDatePicker`, aralık: SAT −300…bugün, TDT −28…+280); seçim anında "BU TARİHE GÖRE" sonuç kartı (hafta, gün, tahmini doğum); alt çubukta "Başla".

## Davranış sözleşmesi

| Durum | Sonuç |
|---|---|
| Tarih seçilmedi | sonuç kartı yok; gönderimde `pregnancyDatesFormError` |
| Tarih aralık dışı / hatalı | takvimin altında hata metni, sonuç kartı yok |
| 42 haftadan eski SAT | uyarı kutusu, gönderim engellenmez |
| Klavye açık / ekran kısa | marka paneli gizli, küçük marka satırı |
| Yazı ölçeği 1.3, 360×640 | taşma yok |
| Gebelik düzenleme (`showNameField: false`) | adım çubuğu ve başlık yok, aynı takvim |

## Tehdit modeli
Auth ekranları: davranış (oturum, rıza onayı, yönlendirme) değişmedi; e-posta ve şifre loglanmaz; rıza kutusu işaretsiz başlar.

## Karar notları
- Açılışta üç nokta nabzı yerine mevcut `CircularProgressIndicator` korundu (testler göstergeyi arıyor; sonsuz animasyon `pumpAndSettle`'ı kilitler).
- Şifre sıfırlama (04–05): akış kod tabanlı (aynı ekranda kod girilir), bu yüzden "E-postanı kontrol et" başarı ekranı çizilmedi; yalnızca yeni iskelet uygulandı.
- Rıza düğmesi etiketi "Onayla" kaldı (PNG'deki "Onayla ve devam et" değil): kod kazanır.
- `OnboardingView` gömülü takvime geçti; testler gün hücresine dokunuyor (`test/helpers/calendar.dart`). Takvim her zaman bir gün seçili gösterir; kayıt, kullanıcı bir güne dokunana kadar yapılmaz.
- `AppTextField`'a isteğe bağlı `prefixIcon` eklendi; yeni `BrandMark` bileşeni.
