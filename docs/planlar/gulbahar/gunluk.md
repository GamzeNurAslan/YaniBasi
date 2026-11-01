# Gülbahar Çavlı — Günlük

En yeni girdi en üstte. Biçim:

```markdown
## YYYY-AA-GG · <ID> · <dal>
- **Yapılan:** …
- **Testler:** `flutter test` → N/N geçti; `supabase test db` → …
- **Sorun / karar:** … (yoksa "Yok")
- **Sıradaki:** <ID>
```

---

## 2026-11-01 · Devir · docs/gulbahar-devri
- **Yapılan:** Açık görevlerin hepsi Meyrem'in kararıyla dağıtıldı (ANA-PLAN §2.2). Görevler silinmedi; kimlikleri aynı kaldı.
- **Testler:** Belge değişikliği.
- **Sorun / karar:** Karar notu: içerik gözden geçirici Gamze oldu (Q14). Devralma kuralı eklendi (ANA-PLAN §2.1).
- **Sıradaki:** —

## 2026-10-28 · GC2.F1 · chore/gc2-f1-cihaz
- **Yapılan:** Hafta 2 ekranları gerçek cihazda denendi: Samsung SM-A235F (Android 14), `flutter run -d R68T602GG5E -t lib/main_gorunumler.dart` (galeri sürümü, Supabase gerekmedi). Ana sayfada gebelik ilerleme kartı ve haftalık içerik kartı, "Takvim" ve hafta detayı gezildi; ana sayfadaki hafta, takvimdeki vurgulu hafta ve içerik kartı/detay aynı haftayı gösteriyor; büyütülmüş yazı boyutunda taşma görülmedi.
- **Testler:** Yeni kod yok; `main` üzerinde `flutter test` → 324/324 (GC2.K). Cihaz denemesi elle yapıldı.
- **Sorun / karar:** Karar notu: deneme galeri sürümüyle (sentetik veri) yapıldı; gerçek Supabase akışı (yeni kullanıcıyla başlangıç formu, BT2.3) BT2.3 birleşmediği için denenmedi. BT2.3 birleşince aynı ekranlar `flutter run --dart-define-from-file=.env.local.json` ile bir kez daha gezilmeli.
- **Sıradaki:** GC3.1 (BT3.2 ve G3.2 birleşince); BT2.3 sonrası gerçek akış denemesi

## 2026-10-27 · GC2.K · chore/gc2k-kontrol
- **Yapılan:** Hafta 2 kontrolü `main` (dd2264e) üzerinde yapıldı: GC2.1 (#50), GC2.2 (#51), GC2.3 (#52) birleşmiş, dosyalar var, kabul ölçütleri testlerle kanıtlı (kart değerleri `GestationalAge`'den; TDT günü/geçmiş/42 hafta durumları; takvimde vurgu = `age.weeks`; ana sayfa gebelik kartı, içerik kartı ve detay aynı haftaya gidiyor; "Takvim" düğmesi `/ana-sayfa/takvim`'e bağlı). Üç plan maddesi `[x]` yapıldı. Haftalık özet: GC2.1, GC2.2, GC2.3 tamam; açık: GC2.F1 (cihazda deneme).
- **Testler:** `dart format` değişiklik yok; `flutter analyze` → sorun yok; `flutter test` → 324/324 geçti; CI `main` üzerinde yeşil; `supabase/` değişmedi.
- **Sorun / karar:** Ekranlar telefonda gezilmedi (bu oturum kod ortamında çalıştı) → `GC2.F1` yazıldı. Karar notu: PR'lar ekip kararıyla sahipleri tarafından birleştirildi; üç iş Meyrem'in isteğiyle Claude Code tarafından yapıldı. BT2.3 (başlangıç formu) henüz yok; yeni kullanıcı akışının tamamı o birleşince denenebilir.
- **Sıradaki:** GC2.F1, sonra GC3.1

---

## 2026-10-27 · GC2.3 · feature/gc2-icerik-karti
- **Yapılan:** `WeeklyContentCard` (başlık + `baby` ilk ~120 karakter kelime sınırında + "Devamını oku"; içerik yok/taslak → "{hafta}. hafta için içerik hazırlanıyor."); `HomeScreen`'de `weeklyContentSection` olarak `weeklyContentProvider` + `pregnancySummaryProvider` ile bağlandı, dokununca `/ana-sayfa/hafta/<hafta>`. ATDD: `atdd/GC2.3.md`. Meyrem'in isteğiyle Claude Code yaptı.
- **Testler:** `flutter test` → 324/324 geçti; `flutter analyze` temiz; `supabase/` değişmedi.
- **Sorun / karar:** Karar notu: içerik yüklenemezse hata yalnızca bu kartta gösterilir (gebelik kartı kalır); gebelik özeti yokken kart gösterilmez. `main` ile birleştirilirken `gunluk.md` çakışması çözüldü; `home_screen.dart` otomatik birleşti. Cihazda elle bakılmadı.
- **Sıradaki:** GC2.K

---

## 2026-10-27 · GC2.2 · feature/gc2-gebelik-takvimi
- **Yapılan:** `PregnancyCalendarView` (1–40. hafta, 5 sütun, trimester başlıkları 1–13/14–27/28–40, geçmiş soluk, bu hafta vurgulu + "Bu hafta" etiketi), `PregnancyCalendarScreen`, `/ana-sayfa/takvim` rotası. ATDD: `atdd/GC2.2.md`. Meyrem'in isteğiyle Claude Code yaptı.
- **Testler:** `flutter test` → 300/300 geçti; `flutter analyze` temiz; `supabase/` değişmedi.
- **Sorun / karar:** Karar notu: vurgulu hafta tamamlanan haftadır (`age.weeks`), kart ve hafta detayıyla aynı; 0 veya 40'tan büyükse vurgu yok. GC2.1 birleştikten sonra ana sayfa kartındaki "Takvim" düğmesi bağlandı (`HomeScreen`'de `onOpenCalendar` → `/ana-sayfa/takvim`); `main` ile birleştirme sırasında `gunluk.md` çakışması çözüldü. Cihazda elle bakılmadı.
- **Sıradaki:** GC2.3

---

## 2026-10-27 · GC2.1 · feature/gc2-gebelik-karti
- **Yapılan:** `PregnancyProgressCard` (hafta rozeti, trimester, kalan gün, TDT + kaynak, ilerleme çubuğu, TDT günü/geçmiş/42 hafta sonrası durumları, `Disclaimers.estimate`); `HomeScreen` G2.2'nin basit kartı yerine bunu kullanıyor. ATDD: `atdd/GC2.1.md`. Gülbahar'ın işi Meyrem'in isteğiyle Claude Code tarafından yapıldı.
- **Testler:** `flutter test` → 300/300 geçti; `flutter analyze` temiz; `supabase/` değişmedi.
- **Sorun / karar:** Karar notu: 42 hafta sonrası ana satır "42 haftayı geçti". `onOpenWeek` → `/ana-sayfa/hafta/<hafta>` (en çok 42); `onOpenCalendar` takvim rotası olmadığı için `null` (GC2.2'de bağlanacak). Cihazda elle bakılmadı.
- **Sıradaki:** GC2.2

---

## 2026-10-26 · GC1.F1 · chore/gc1-f1-cihaz
- **Yapılan:** Uygulama gerçek cihazda çalıştırıldı: Samsung SM-A235F (Android 14), `flutter run -d R68T602GG5E -t lib/main_gorunumler.dart` (galeri sürümü, Supabase gerekmedi). Giriş, kayıt, şifre sıfırlama, ana sayfa ve profil ekranları elle gezildi; ekranlar telefonun genişliğinde sığıyor, büyütülmüş yazı boyutunda taşma görülmedi. Profilde "Rızamı geri al" metni cihazda doğrulandı. GC0.1 `[x]`.
- **Testler:** Yeni kod yok; `main` üzerinde `flutter test` → 75/75, `flutter analyze` → sorun yok (GC1.K). Ana sayfa ve profil ekran görüntüleri alındı.
- **Sorun / karar:** İlk derlemede Android NDK 28.2.13676358 eksikti; Android Studio → SDK Manager → SDK Tools → NDK (Side by side) ile kuruldu, derleme tekrar çalıştı (~6 dk). Emülatör bu makinede hâlâ çalışmıyor; denemeler telefonla yapılıyor. Karar notu: büyük yazı denemesi 1,3 ölçeğine yakın bir telefon ayarıyla elle yapıldı. Cila notu (GC6.1): profilde "Rızamı geri al" düğmesi karttaki diğer metinlerden biraz içeride duruyor.
- **Sıradaki:** GC2.1–GC2.3 için G2.2 ve BY2.2 birleşmeli; sonra `/durum gulbahar`

## 2026-10-26 · GC1.K · chore/gc1k-kontrol
- **Yapılan:** Hafta 1 kontrolü `main` (8f59e10) üzerinde yapıldı: GC1.0 (#13), GC1.1 (#14, #18) ve GC1.2 (#10) birleşmiş, kabul ölçütleri işaretli. Profil ekranındaki "Rızamı geri çek" metni belgeye uygun "Rızamı geri al" yapıldı (`profile_view.dart`, tek satır). `docs/ui/ekran-akislari.md` açık noktası güncellendi. Haftalık özet: GC1.0, GC1.1, GC1.2 ve GC1.K tamam; GC0.1 cihazda `flutter run` bekliyor.
- **Testler:** `dart format lib test` → değişiklik yok; `flutter analyze` → sorun yok; `flutter test` → 75/75 geçti; `supabase/` değişmedi.
- **Sorun / karar:** Emülatör bu makinede çökmeye devam ediyor (WHPX açık); kontrolün elle ekran denemesi ve GC0.1'in `flutter run` ölçütü yapılamadı, `GC1.F1` olarak plana yazıldı. Karar notu: PR'lar ekip kararıyla (Meyrem'in değiştirdiği kural) sahipleri tarafından birleştiriliyor; ANA-PLAN §8 bu kurala göre güncellenmeli.
- **Sıradaki:** GC1.F1 (Android telefon bulununca); GC2.1–GC2.3 için G2.2 ve BY2.2 birleşmeli

## 2026-10-26 · GC1.1 · feature/gc1-bilesenler
- **Yapılan:** `lib/core/widgets/async_value_view.dart` eklendi (yükleniyor, hata + "Tekrar dene", boş, veri; yeniden yüklemede eski veri görünmeye devam eder; yalnızca `AsyncValue` türü ve `core/errors` kullanılır). Testler: `async_value_view_test.dart`, `empty_state_test.dart` ve `error_state_test.dart` (eski `states_test.dart` ikiye ayrıldı), `text_scale_test.dart` (8 bileşen, 1,3 yazı ölçeği, taşma yok). Tema ve diğer 7 bileşen G1.1'den hazırdı, değişmedi. GC1.0 (#13) ve GC1.1 (#14) `main`'e birleşti; plan maddeleri `[x]` yapıldı.
- **Testler:** `flutter test` → 75/75 geçti; `flutter analyze` → sorun yok; `dart format` değişiklik bırakmadı; `supabase/` değişmedi.
- **Sorun / karar:** Riverpod 3.4'te `AsyncValue.hasValue` yok; önceki veri `value.value` ile okunuyor. `copyWithPrevious` dışarıdan kullanılamadığı için yeniden yükleme testi gerçek bir `FutureProvider` ve `ref.invalidate` ile yazıldı. Karar notu: boş durumun varsayılan metni "Henüz kayıt yok." Ortam notu: emülatör bu makinede çökmeye devam ediyor (WHPX açık, Pixel 8 API 35); cihaz denemesi için Android telefon gerekecek, widget testleri bileşen davranışını kapsıyor. Birleştirme: ekip kararıyla (Meyrem'in değiştirdiği kural) PR sahibi kendi PR'ını birleştirdi; ANA-PLAN §8 bu kurala göre güncellenmeli (Gülbahar'ın PR'ını Büşra Yaşar incelerdi).
- **Sıradaki:** GC1.2 `[~]` kaldı (birleşme doğrulanınca `[x]`), sonra GC1.K; GC2.x için G2.2 ve BY2.2 beklenir

## 2026-10-25 · GC1.0 · docs/gc1-ekran-akislari
- **Yapılan:** `docs/ui/ekran-akislari.md` yazıldı: 24 rotanın hepsini içeren gezinme haritası ve "hangi ekrandan nereye" tablosu; ortak metin kılavuzu (sen dili, düğme adları, onay diyalogları, hata biçimi, sabit sağlık notları, tarih/sayı biçimleri); 22 satırlık ekran envanteri (rota, amaç, görünüm dosyası, yazan/bağlayan, görev kimliği, paket); her ekran için yükleniyor/boş/hata/veri metinleri; ekran bazında `AppColors` adlarıyla renkler; ana sayfa, ölçüm listesi ve randevu detayı için ASCII tel çerçeve.
- **Testler:** Yok (belge görevi). Betikle denetlendi: 24 rota hem ağaçta hem envanterde, belgedeki bağlantılar kırık değil, yasaklı renk/ifade/emoji yok. `lib/`, `test/`, `supabase/` değişmedi.
- **Sorun / karar:** Karar notu: planlarda olmayan metinler belgede † ile işaretlendi (ör. onay diyalog gövdeleri, ek boş durumlar); ilgili görünümü yazan kişi bunları kullanır, değiştirmek isterse önce bu belge güncellenir. Karar notu: profil ekranında kodda "Rızamı geri çek", M1.3 planında "Rızamı geri al" yazıyor; belge "Rızamı geri al"ı esas aldı, kod GC1.K'de düzeltilecek. Ortam notu: `/durum` bu çalışmada git deposu olmayan bir zip üzerinde çalıştı; `git fetch`, `origin/main` bağımlılık denetimi (GC0.1) ve dal/push adımları yapılamadı, dal ve push elle yapılmalı. GC0.1'in `main`'e birleştiği doğrulanmadı.
- **Sıradaki:** GC1.1 (G1.1 `[x]`; GC1.1 dalı `feature/gc1-bilesenler`), sonra GC1.2'nin `[x]`'e dönmesi ve GC1.K

## 2026-10-20 · GC1.2 · feature/gc1-gorunumler
- **Yapılan:** Büşra Tıraş, sunum öncesi ekran gösterebilmek için Gülbahar'ın GC1.2 işini G1.1'den önce yaptı: doğrulayıcılar, giriş/kayıt/şifre sıfırlama/profil/ana sayfa görünümleri, [atdd/GC1.2.md](atdd/GC1.2.md). Gereken GC1.1 parçaları (tema, AppButton, AppTextField, AppCard, InfoBanner, EmptyState, ErrorState, SectionHeader) plandaki yollarda geçici yazıldı. Sunum için `lib/main_gorunumler.dart` + `lib/showcase/` (Supabase gerektirmez).
- **Testler:** `flutter test` → 42/42 geçti; `flutter analyze` → sorun yok; `supabase/` değişmedi.
- **Sorun / karar:** Emülatörde denendi: başlık renginde (okunmayan beyaz metin) hata bulunup düzeltildi. Galeri demo girişi: `ayse.demo@example.com` / `demo12345` (sentetik); yanlış bilgide hata, doğruda ana sayfaya yönlenir. Karar notu: G1.1 birleşmeden yazıldığı için `lib/app/theme.dart` ve `Disclaimers` G1.1 ile çakışabilir; Gamze birleştirirken G1.1 sürümünü esas alıp `buildAppTheme()` ve `AppColors` adlarını koruyacak. `AsyncValueView` (Riverpod gerekir), `textTheme` ayrıntıları ve GC1.1 widget testlerinin kalanı GC1.1'de yapılacak; GC1.1 `[ ]` kaldı. Rıza tarihi `intl` olmadan elle biçimlendi.
- **Sıradaki:** GC1.1 (G1.1 sonrası), GC1.0

## 2026-10-20 · GC0.1 · chore/gulbahar-baslangic
- **Yapılan:** Flutter 3.47.7, `core.hooksPath` ve `.env.local.json` hazır; `flutter pub get` çalıştı. Büşra Tıraş, Gülbahar'ın kurulum işini onun adına yürüttü. Emülatör/telefon kurulumu Gülbahar'ın kendi makinesinde yapılacak.
- **Testler:** `flutter test` → 1/1 geçti
- **Sorun / karar:** GC1.1 ve GC1.2 (giriş/kayıt/profil görünümleri) G1.1 (uygulama iskeleti, Gamze) `main`'e birleşmeden başlayamaz; `lib/` altında yalnızca `main.dart` var. Karar notu: önce G1.1 birleşmeli.
- **Sıradaki:** GC1.0 (belge, bağımsız) · GC1.1 için G1.1 beklenir

## 2026-10-18 · — · —
- **Yapılan:** Plan oluşturuldu (2026-10-18): [plan.md](plan.md).
- **Testler:** —
- **Sorun / karar:** Yok
- **Sıradaki:** GC0.1
