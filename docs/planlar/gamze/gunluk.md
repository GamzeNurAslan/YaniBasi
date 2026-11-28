## 2026-11-01 · G4.1 · feature/g4-hatirlatma-zamani

- **Yapılan:** `reminderTimeFor` saf fonksiyonu ve hatırlatma seçenekleri eklendi.
- **Testler:** G4.1 testleri 9/9 geçti; tüm Flutter testleri 494/494 geçti; `flutter analyze` temiz.
- **Sorun / karar:** Geçersiz veya geçmiş hatırlatma zamanı `null` döndürüyor. UTC ve yerel `DateTime` karşılaştırması doğrulandı.
- **Sıradaki:** G4.2 — Ana sayfa özeti.

---

## 2026-10-27 · G2.2 · feature/g2-gebelik-ozeti

- **Yapılan:** `pregnancySummaryProvider`, `PregnancyGate` ve `redirectFor` kural 5, `pregnancyGateProvider` (router'a bağlı), `HomeScreen` (`/ana-sayfa`), ATDD G2.2; Gamze müsait olmadığı için Meyrem'in isteğiyle Claude Code yaptı.
- **Testler:** `flutter test` → 289/289 geçti; `flutter analyze` temiz; `supabase/` değişmedi.
- **Sorun / karar:** Karar notu: gebelik sorgusu ilk yüklemede hata verirse kapı `none` olur (kullanıcı açılışta takılmaz); yenilemede önceki değer varsa `loading` olmaz. `redirectFor`'un `pregnancy` parametresi varsayılan `active`. Test yardımcısı `pump_app.dart`'a `pregnancy` parametresi eklendi.
- **Sıradaki:** G2.K (BT2.3, M2.1 ✓, GC2.1 bekliyor)

---

## 2026-10-26 · G2.1 · feature/g2-gebelik-hesabi

- **Yapılan:** `gestational_age.dart` ve 13 birim test; Gamze müsait olmadığı için Meyrem'in isteğiyle Claude Code yaptı. G1.4 de aynı şekilde yapıldı (#27).
- **Testler:** `flutter test` → 179/179 geçti; analyze temiz.
- **Sorun / karar:** Yok.
- **Sıradaki:** G1.K, G2.2 (BT2.2 bekliyor)

---

## 2026-10-19 · G0.1 · chore/gamze-baslangic

- **Yapılan:** Repo güncellendi. Flutter bağımlılıkları yüklendi. Pre-push kancası kontrol edildi.
- **Testler:** `flutter test` → 1/1 geçti; `flutter analyze` → No issues found.
- **Sorun / karar:** 8 paketin daha yeni sürümü olduğu görüldü ancak mevcut sürüm kısıtları korunacak. PowerShell’e günlük metni komut gibi yazıldığı için hata oluştu; proje hatası değil.
- **Sıradaki:** G0.2

---

---

## 2026-10-21 · G0.2 · GitHub ayarları

- **Yapılan:** Ekip üyeleri GitHub reposuna eklendi. `main-koruma` ruleset’i oluşturuldu. Yalnızca squash merge, PR, 1 onay ve `CI / flutter (pull_request)` zorunlu yapıldı.
- **Testler:** `main` dalına doğrudan push denendi ve reddedildi.
- **Sorun / karar:** Bypass listesi boş bırakıldı; force push ve dal silme engellendi.
- **Sıradaki:** G0.3

---

## 2026-10-21 · G0.3 · docs/g0-ortam

- **Yapılan:** Supabase ekip davetleri ve ortam bilgileri doğrulandı. Region `ap-northeast-1`, PostgreSQL `17.11.0.003`. Auth ayarları yapılandırıldı ve `docs/ortam.md` oluşturuldu.
- **Testler:** Dashboard ayarları kontrol edildi; Flutter ve veritabanı testi gerekmedi.
- **Sorun / karar:** URL, API key, şifre ve token repoya eklenmedi.
- **Sıradaki:** G0.4

---

## 2026-10-21 · G0.4 · docs/g0-mevcut-sema

- **Yapılan:** Supabase şeması read-only SQL sorgularıyla incelendi.
- **Sonuç:** `public.profiles` mevcut; 0 kayıt var. `auth.users` içinde 1 test hesabı var.
- **Eksikler:** Önerilen diğer tablolar, triggerlar, public fonksiyonlar ve storage bucket yok.
- **Karar:** `profiles` ilk migration'da yeniden kurulacak; diğer önerilen tablolar oluşturulacak.
- **Güvenlik:** Kişisel veri, e-posta, API key veya token repoya eklenmedi.
- **Testler:** SQL sorguları başarılı; migration geçmişi tablosu mevcut değil.

---

## 2026-10-24 · G1.1 · feature/g1-iskelet

- **Yapılan:** Riverpod, go_router, intl ve Türkçe localization paketleri eklendi. Uygulama bootstrap'i, yapılandırma hata ekranı, dört sekmeli yönlendirme kabuğu, ortak çekirdek yardımcıları ve Supabase provider'ları oluşturuldu. Eski sahte ana ekran kaldırıldı.
- **Testler:** `flutter analyze` → sorunsuz; `flutter test` → 17/17 geçti; `dart format --output=none --set-exit-if-changed lib test` → değişiklik yok; `git diff --check` → biçim hatası yok.
- **Güvenlik:** Secret, gerçek kişisel/sağlık verisi, URL veya API anahtarı repoya eklenmedi. `macos/` yerel ve izlenmeyen klasör olarak bırakıldı.
- **PR:** `G1.1: Uygulama iskeleti` başlığıyla `feature/g1-iskelet` dalından PR açıldı. Birincil gözden geçirici ANA-PLAN §8'e göre Büşra Tıraş.
- **Eksik:** Yapılandırılmış ve yapılandırılmamış `flutter run` akışı emülatör/cihaz üzerinde ayrıca kontrol edilecek.
- **Sıradaki:** G1.2

---

## 2026-10-26 · G1.2 · chore/g1-uygulama-kimligi

- **Yapılan:** Android namespace ve applicationId `com.yanibasi.app` olarak güncellendi. `MainActivity` yeni package konumuna taşındı. iOS bundle identifier ve uygulama adı güncellendi. `pubspec.yaml` açıklaması düzenlendi.
- **Testler:** `git grep -n "com.example" -- android ios` sonuç vermedi. `flutter test` → 17/17 geçti. Release APK başarıyla oluşturuldu, emülatöre kuruldu ve açıldı. Uygulama adı `Yanıbaşı` olarak doğrulandı.
- **Eksik:** Fiziksel Redmi 13 Pro bilgisayarda görünmediği için gerçek cihaz testi yapılamadı.
- **Sıradaki:** G1.3 — Test yardımcıları ve kalıp doğrulama.

---

## 2026-10-26 · G1.3 · test/g1-test-yardimcilari

- **Yapılan:** `pumpApp` ve `pumpRouterApp` test yardımcıları eklendi. `app_smoke_test.dart` bu yardımcıları kullanacak şekilde güncellendi. Riverpod 3.4 kalıplarını doğrulayan dört test eklendi.
- **Testler:** `dart format` başarılı. `flutter analyze` → No issues found. `flutter test` → 75/75 geçti. `riverpod_patterns_test.dart` → 4/4 geçti.
- **Sorun / karar:** `Override` türü için `flutter_riverpod/misc.dart` importu kullanıldı. Kod kalıpları Riverpod 3.4 ile doğrulandı.
- **Sıradaki:** G1.4 — Auth yönlendirmesi.

---

## 2026-10-26 · G1.4 · feature/g1-yonlendirme

- **Yapılan:** Giriş, kayıt, şifre sıfırlama ve profil çıkış akışları router’a bağlandı.
- **Testler:** `flutter analyze` → sorun yok. `flutter test` → 125/125 geçti.
- **Manuel test:** Android emülatörü API 37 üzerinde giriş, çıkış, geri tuşu, şifre sıfırlama ve uygulama yeniden açılışında oturum korunması başarıyla test edildi.
- **Durum:** G1.4 kabul ölçütlerinin tamamı karşılandı.
- **Sıradaki:** G1.K — Hafta 1 kontrolü (`chore/g1k-kontrol`): `main` üzerinde G1.1–G1.4 kabul ölçütlerini yeniden kontrol etmek, `flutter analyze` ve `flutter test` çalıştırmak, yerel Supabase testlerini yapmak, hafta 1 demosunu baştan sona denemek ve ANA-PLAN Hafta 0–1 kilometre taşlarını işaretlemek.

---

## 2026-10-26 — G1.K Hafta 1 kontrolü

- Hafta 1 akışı main üzerinde doğrulandı: giriş, açık rıza, profil, ana sayfa, çıkış ve geri tuşu davranışı.
- Şifre sıfırlama yerel Mailpit ile doğrulandı; kod ve yeni şifre başarıyla işlendi.
- `flutter analyze` ✅
- `flutter test` ✅ 187 test geçti.
- `supabase db reset` ✅
- `supabase test db` ✅ 24/24 test geçti.
- Release APK ✅ oluşturuldu, emülatöre kuruldu ve Supabase bağlantısı doğrulandı (`build/app/outputs/flutter-apk/app-release.apk`).
- Eksik / F görevi: yok.

---

## 2026-10-29 · G2.K · chore/g2k-kontrol
- **Yapılan:** G2.1 gebelik yaşı hesabı, G2.2 gebelik özeti ve başlangıç yönlendirmesi kontrol edildi. Hafta 2 kapanış kontrolü tamamlandı.
- **Testler:** GitHub Actions CI #238 → `flutter` ve `database` işleri başarıyla geçti.
- **Karar:** CI sonucu başarılı.
- **Sıradaki:** G3.1

---

## 2026-10-29 · G3.1 · feature/g3-olcum-sinirlari

- **Yapılan:** Ölçüm türleri ve kan şekeri bağlamları için veritabanı değerleri, Türkçe etiketler ve güvenli dönüştürme fonksiyonları eklendi. Kilo, tansiyon, nabız, kan şekeri ve not sınırları tek kaynakta tanımlandı.
- **Testler:** `measurement_type_test.dart` → 9/9 geçti; `flutter test` → 352/352 geçti.
- **Sorun / karar:** SQL migration bu görevde değiştirilmedi; BT3.1 migration’ındaki SQL CHECK değerleri bu sabitlerle aynı olmalı.
- **Sıradaki:** G3.2, BT3.2 tamamlandığında başlanacak. G3.S kararı 2026-11-04’te kontrol edilecek.

---

## 2026-11-01 · G3.2 · feature/g3-olcum-serileri

- **Yapılan:** Ölçüm tarih aralıkları (`Son 7 gün`, `Son 30 gün`, `Gebelik başından beri`), aralığa göre filtreleme ve yalnızca kilo ölçümlerini eskiden yeniye sıralayan kilo serisi eklendi.
- **Testler:** `measurement_series_test.dart` → 8/8 geçti; `flutter analyze` → sorun yok; `flutter test` → 431/431 geçti.
- **Sorun / karar:** `GestationalAge.pregnancyStart` değerinin gerçek ekran/veri çağrısında kullanılması BT3.3'te yapılacak; G3.2'de aynı controller'ı erken ekleyip görev çakışması oluşturmadım.
- **Sıradaki:** G3.2 için commit, push ve PR; ardından G3.R içerik incelemesi.

---

## 2026-11-01 · GC3.1 · feature/gc3-olcum-listesi

- **Yapılan:** Ölçüm değerlerini ve tarihlerini Türkçe biçimde gösteren yardımcılar ile ölçüm listesi görünümü eklendi. Tür ve tarih aralığı çipleri, boş durum, ekleme FAB’ı, isteğe bağlı grafik alanı, sorumluluk notu ve silme onay diyaloğu eklendi.
- **Testler:** `measurement_format_test.dart` → 5/5 geçti; `measurement_list_view_test.dart` → 4/4 geçti; `flutter analyze` → sorun yok; `flutter test` → 440/440 geçti.
- **Sorun / karar:** Liste 360 dp ve 1,3 yazı ölçeğinde boş durum taşması yapıyordu; boş durum kaydırılabilir listeye alınarak düzeltildi. Ölçüm değerleri tıbbi yorum veya renk kullanılmadan gösteriliyor.
- **Sıradaki:** GC3.2, BT3.3 tamamlandığında başlanabilir. Bu arada G3.R içerik incelemesi yapılabilir.

---

## 2026-11-01 — GC3.2 kilo grafiği

- `feature/gc3-kilo-grafigi` dalında çalışıldı.
- `fl_chart: ^1.2.0` eklendi.
- `WeightChart` oluşturuldu.
- Boş, tek nokta ve üç nokta durumları test edildi.
- Liste ve grafik aynı filtrelenmiş veriyi kullanıyor.
- `flutter analyze` başarılı.
- `flutter test` başarılı: 485 test geçti.

---

## 2026-11-01 — G3.R içerik incelemesi

- 8, 12, 16, 20, 24, 28, 32, 36 ve 40. haftalar kaynaklarla karşılaştırıldı.
- Dokuz hafta `published` yapıldı.
- `reviewed_by` olarak Gamze Nur Aslan, `reviewed_on` olarak 2026-11-01 eklendi.
- Sağlık Bakanlığı rehberi madde 6.2’deki 13 tehlike işareti kontrol edildi.
- `flutter test test/unit/content/` başarılı: 12 test geçti.

---

## 2026-11-01 · G3.K · chore/g3k-kontrol

- **Yapılan:** G3.S kararı doğrulandı; BY3.1, BT3.2 ve M3.1 mevcut olduğu için Paket S yapılacak.
- **Testler:** `flutter analyze` temiz; `flutter test` → 485/485 geçti; `supabase test db` → 176/176 geçti.
- **Sorun / karar:** 360 dp genişlik ve 1,3 yazı ölçeğinde Takip ekranında `BOTTOM OVERFLOWED BY 857 PIXELS` görüldü. G3.F1 düzeltme görevi açıldı.
- **Sıradaki:** G3.F1 — Takip ekranı küçük ekran taşması

---

## 2026-11-01 · G3.S · elle

- **Karar:** BY3.1, BT3.2 ve M3.1 tamamlandığı için Paket S yapılacak kararı verildi ve ekip kanalında duyuruldu.

---

## 2026-11-05 · G4.2 · feature/g4-ana-sayfa-ozeti

- **Yapılan:** Ana sayfaya gerçek veriden beslenen yaklaşan randevu ve hazırlık listesi ilerleme kartları eklendi. Randevu yokken kullanıcıya "Randevu ekle" çağrısı gösteriliyor; kartlar ilgili detay ve hazırlık listesi ekranlarına yönlendiriyor.
- **Testler:** `home_screen_test.dart` → 12/12 geçti; `flutter analyze` → sorun yok; `flutter test` → 632/632 geçti.
- **Manuel doğrulama:** Android emülatörde gelecekteki "Kontrol" randevusu eklendi ve ana sayfada gösterildi. Hazırlık listesinden bir madde işaretlenince ilerleme `0/30`dan `1/30`a güncellendi.
- **Sıradaki:** Commit, push ve G4.2 pull request'i.

---

## 2026-11-05 · G4.K · Hafta 4 kontrolü

- **Yapılan:** G4.1, G4.2, BT4.4 ve M4.1 durumları kontrol edildi. G4.2 kapsamında ana sayfada gerçek randevu ve hazırlık listesi ilerlemesi emülatörde doğrulandı; liste işaretlenince ilerleme `0/30`dan `1/30`a güncellendi.
- **Testler:** `flutter analyze` temiz; `flutter test` → 632/632 geçti; `home_screen_test.dart` → 12/12 geçti.
- **Sorun / karar:** GC4.2 yerel bildirimler henüz tamamlanmadı. Gerçek Android cihazda bildirim alma, izin reddi sonrası uygulamanın çalışması ve uygulama kapatılıp açıldığında randevu/soru/liste verilerinin kalıcılığı GC4.2 sonrasına ertelendi.
- **Sıradaki:** GC4.2 yerel bildirimler ve proje sonu gerçek cihaz kabulü.

---

## 2026-11-05 · G5.0 · chore/g5-kapi

- **Yapılan:** E1–E8 akışı yerel Supabase ve Android emülatöründe uygulandı. İkinci hesap, ilk hesabın randevu ve ölçüm kayıtlarını uygulama içinden ve doğrudan istemci sorgusuyla göremedi.
- **Testler:** `supabase db reset` başarılı; `supabase test db` → 208/208 geçti; `main` CI #462’de `flutter` ve `database` yeşil.
- **Karar:** Paket P yapılacak. PDF raporu görevleri başlayabilir.
- **Ekip duyurusu:** Karar ekip kanalında paylaşıldı.
- **Sıradaki:** G5.1 — Rapor verisi.

---

## 2026-11-16

### G5.1 — Rapor verisi

- `feature/g5-rapor-verisi` dalında `report_data.dart` oluşturuldu.
- `ReportOptions`, `ReportData` ve saf `buildReportData` fonksiyonu eklendi.
- Ölçüm türü ve tarih aralığı filtreleri uygulandı.
- Ölçümler ve randevular tarihe göre sıralanıyor.
- İptal edilmiş randevular rapora alınmıyor.
- `includeQuestions` davranışı eklendi.
- E-posta ve kullanıcı kimliği rapor verisine eklenmedi.
- G5.1 birim testleri: **7 test geçti**.
- `flutter analyze`: başarılı.
- Tüm Flutter testleri: **639 test geçti**.

### Sonraki adım

- GC5.1 — Rapor önizleme görünümü.

---

### GC5.1 — Rapor önizleme görünümü

- Rapor başlığı, tarih aralığı, ad, ölçümler, randevular ve soru yanıtları gösteriliyor.
- Boş raporda EmptyState gösteriliyor.
- Boş veya oluşturulmakta olan raporda paylaş düğmesi devre dışı.
- E-posta, kullanıcı kimliği ve randevu notları görünmüyor.
- Widget testleri: 4 test geçti.

---

### G5.K — Hafta 5 kontrolü (2026-11-16)

- `flutter analyze`: başarılı.
- `flutter test`: 643 test geçti.
- `supabase db reset`: başarılı.
- `supabase test db`: 208/208 geçti.
- G5.1 ve GC5.1 tamamlandı.
- M5.2 rapor izolasyonu testi henüz tamamlanmadı.
- PDF oluşturma ve paylaşma akışı manuel olarak henüz doğrulanmadı.
- G5.K şimdilik tamamlanmadı.

---

## 2026-11-18 · G6.1 · test/g6-uctan-uca

- **Yapılan:** E1–E8 çekirdek kullanıcı akışını kapsayan tekrar çalıştırılabilir Android entegrasyon testi eklendi. Akış; kayıt/giriş, rıza, gebelik oluşturma, hafta hesabı, ölçüm, randevu, soru, yeniden pump, çıkış ve kullanıcılar arası veri izolasyonunu kapsıyor.
- **Yerel ortam koruması:** Test, yalnızca `127.0.0.1`, `localhost` veya `10.0.2.2` ile başlayan yerel Supabase URL’lerinde çalışıyor; bulut URL’sinde başlamadan hata veriyor.
- **Testler:** `dart analyze lib/app/bootstrap.dart integration_test test/unit/integration` → sorun yok; `flutter test test/unit/integration/local_only_test.dart` → 2/2 geçti; `flutter test integration_test/app_flow_test.dart -d emulator-5554 --dart-define-from-file=.env.local.json` → E1–E8 geçti.
- **Manuel doğrulama:** Android API 37 emülatöründe yerel Supabase ile çalıştırıldı.
- **Sıradaki:** Commit, push ve G6.1 pull request’i.

---

## 2026-11-18 · G6.2 · fix/g6-triyaj

- **Yapılan:** GitHub'a `kritik`, `yüksek`, `orta`, `düşük` öncelik etiketleri ile `auth`, `gebelik`, `ölçüm`, `randevu`, `içerik`, `güvenlik` ve `arayüz` modül etiketleri eklendi.
- **Triyaj:** Açık #130 (çevrimdışı ekranda bekleme) `orta` ve `arayüz` olarak sınıflandırıldı; sorumlu GamzeNurAslan atandı. Mevcut `bug` etiketi korundu.
- **Kontrol:** Açık `kritik` veya `yüksek` issue yok. Bu turda kod düzeltmesi yapılmadığından yeni regresyon testi gerekmedi; sonraki her düzeltme önce kırmızı regresyon testiyle başlayacak.
- **Sıradaki:** G5.K, M5.2 ve PDF akışının tamamlanmasını bekliyor; G6.K, M6.1 güvenlik matrisi tamamlanınca ele alınacak.

---

## 2026-11-19 · G6.K · chore/g6k-kontrol

- **E1–E8:** G6.1 uçtan uca akışı yerel Supabase ve Android emülatöründe daha önce başarıyla çalıştırıldı; ilgili PR'ın CI kontrolleri yeşil.
- **Güvenlik:** Güncel `main` üzerinde `supabase db reset && supabase test db` çalıştırıldı; 11 dosya ve 224 pgTAP testi geçti. R1–R16 matrisi eksiksiz, kritik bulgu yok.
- **Hata triyajı:** GitHub Issues'ta açık `kritik` veya `yüksek` öncelikli issue yok.
- **G5.K notu:** PDF üretimi, paylaşım davranışı ve rapor izolasyonu testleri 8/8 geçti; ancak gerçek cihazdaki paylaşım penceresi doğrulaması için bu bilgisayarda kullanılabilir Android emülatörü yok. Bu nedenle G5.K açık bırakıldı.
- **Takip:** Windows'ta `flutter pub get` macOS eklenti kaydında bekleyen fark gösterdi. macOS derlemesi bu ortamda doğrulanamadığından G6.F1 açıldı; G6.K'de doğrulanmış güvenlik ve entegrasyon maddeleri kapatıldı.

---

## 2026-11-19 · G6.F1 · fix/g6f1-macos-eklenti-kaydi

- **Yapılan:** `flutter pub get` ile `macos/Flutter/GeneratedPluginRegistrant.swift` güncellendi. `flutter_local_notifications`, `flutter_timezone` ve `share_plus` macOS eklentileri kayıt altına alındı.
- **Platform sınırı:** `flutter build macos` Windows Flutter SDK'sında kullanılabilir değil. Bu nedenle macOS derlemesi macOS ortamında çalıştırılana kadar görev `[~]` durumunda kalacak.

---

## 2026-11-19 · G7.1 · docs/g7-mimari

- **Yapılan:** `docs/architecture.md` güncel uygulamaya göre yeniden yazıldı. Gerçek `lib/` dizin ağacı, Flutter/Supabase/Riverpod katmanları, bütün rota ağacı ve rapor/bildirim entegrasyonları belgelendi.
- **Gebelik hesabı:** SAT veya doktor TDT'sinden TDT üretimi, doktor TDT önceliği, 280 gün formülü, hafta/gün ve trimester sınırları formül ve örnekle eklendi.
- **ADR:** ADR-001–ADR-007'ye 2026-11-19 tarihli uygulama sonuç notları eklendi.
- **Kontrol:** Dizin ağacı `lib/` altındaki mevcut Dart dosyalarıyla karşılaştırıldı; rota ve hesap anlatımı sırasıyla `router.dart` ve `gestational_age.dart` kaynaklıdır.
- **Birleşme:** `G7.1: Mimari belgesinin son hâli` (#165), 2026-11-19 tarihinde `main` dalına birleşti.

---

## 2026-11-25 · G7.2 · docs/g7-demo-senaryosu-v2

- **Yapılan:** `docs/demo-senaryosu.md` oluşturuldu. Senaryo; konuşmacıları, Ayşe ve Elif sentetik demo hesaplarını, ekran bazlı akışı, her adımın başarı sinyalini, demo öncesi kontrol listesini ve yedek planı içeriyor.
- **Persona bağımlılığı:** BY7.3 kapsamında Ayşe'nin 24+0 hafta personası ve seed ile uyumlu verileri `docs/by7-persona` dalında `docs/icerik/persona-ayse.md` olarak hazırlandı. G7.2 senaryosu bu belgeye bağlandı.
- **Kontrol:** İki dokümantasyon dalında `git diff --check` hatasız geçti. Gerçek kişi verisi, parola ve bulut erişim anahtarı dokümanlara eklenmedi.
- **Kalan:** Bulut demo projesinde, gerçek cihazdaki release sürümüyle en az bir baştan sona prova yapılacak; tarih, cihaz ve sonuç `docs/demo-senaryosu.md` içindeki prova kaydına yazılacak.
- **Durum:** G7.2, bu prova tamamlanana kadar `[~]` olarak açık kalacak.

---

## 2026-11-28 · G7.2 · docs/g7-demo-senaryosu-v2

- **Prova:** Bulut demo projesine bağlı release APK, Redmi Note 13 Pro 5G (Android 14) üzerinde sentetik Ayşe hesabıyla baştan sona denendi. Son adet tarihi 13 Haziran 2026 girildiğinde ana sayfada 24 hafta 0 gün göründü.
- **Akış:** Kilo ve tansiyon ölçümleri eklendi; “24. hafta kontrolü” randevusu ve iki soru kaydedildi. Haftalık içerik ile takvimdeki hafta tutarlıydı, hazırlık listesinde Havlu işaretlendi; rapor önizlemesi ve tehlike işaretleri ekranı açıldı, 112 aranmadı.
- **Kalıcılık ve ayrım:** Uygulama yeniden açıldığında Ayşe oturumu ve verileri korundu. Çıkış sonrası sentetik Elif hesabı boş başlangıç formunu gördü; Ayşe'nin gebelik, ölçüm, randevu ve hazırlık verileri görünmedi.
- **Sonuç:** G7.2 kabul ölçütü geçti; plan maddesi `[x]` olarak işaretlendi.

---

## 2026-11-28 · G7.3 · v1.0.0 Release

- **Etiket:** `v1.0.0` açıklamalı etiketi, G7.2'nin birleştiği `7974807` commitinde oluşturuldu ve GitHub'a gönderildi.
- **Release:** [Yanıbaşı v1.0.0](https://github.com/GamzeNurAslan/YaniBasi/releases/tag/v1.0.0) Latest olarak yayımlandı. Release sayfasında `yanibasi-release-d860381-20261128.apk` (66,4 MB) indirilebilir.
- **Bütünlük:** APK'nın SHA-256 özeti `41eb007e1167fdc3e6ec06df8b1acc9efadc9084eb4b747571c769be9c01409e` ile doğrulandı.
- **Sınırlama:** APK Android debug sertifikasıyla imzalıdır; bu durum Release notlarında açıkça belirtildi.

---

## 2026-11-28 · G7.K · chore/g7k-kontrol

- **Final doğrulama:** `flutter analyze` sorunsuz tamamlandı; `flutter test` 741/741 geçti. Yerel `supabase db reset && supabase test db` 16 migration sonrası 11 dosya ve 224 pgTAP testiyle `PASS` verdi.
- **Bulut demo verisi:** SQL Editor'da demo dışı hesap sayısı 0 doğrulandı. Ölçüm notları, randevu notları ve sorular gerçek kişi bilgisi açısından elle gözden geçirildi; sonuç temiz. Kullanıcı veya sağlık verisi dokümana yazılmadı.
- **Plan ve sürüm:** M7.2/M7.3 kapatıldı; M7.6, v1.0.0 sonrası görsel iyileştirme olarak ertelendi. ANA-PLAN Hafta 7'nin dört kilometre taşı işaretlendi. Release APK, `v1.0.0` etiketi ve GitHub Release kanıtları hazır. Planlarda kalan `[ ]` ifadeleri yalnızca işaret açıklamaları ile tekrar kullanılabilir demo öncesi kontrol listesinde yer alıyor; açık görev veya kabul ölçütü kalmadı.

---

## 2026-11-19 · G5.K · chore/g5k-kapanis

- **Sonuç:** Hafta 5 rapor paketi kontrolü kapatıldı; bağlı Hafta 5 maddeleri tamamlandı ve ANA-PLAN kilometre taşları işaretlendi.
- **Kod kalitesi:** `flutter analyze` → sorun yok; `flutter test` → başarılı.
- **Rapor ve paylaşım:** PDF üretimi ile Türkçe karakterler, kullanıcı onayından sonra paylaşım çağrısı, kişisel veri içermeyen `yanibasi-rapor-YYYYMMDD.pdf` dosya adı ve geçici dosyanın temizlenmesi doğrulandı. İlgili PDF, paylaşım, önizleme ve rapor izolasyonu testleri 15/15 geçti.
- **İzolasyon:** M5.2'nin A→B kullanıcı değişiminde A verisinin B raporunda görünmediğini doğrulayan widget testi geçti.
- **Veritabanı:** `supabase db reset && supabase test db` → 11 test dosyası, 224 pgTAP testi PASS.
- **Not:** Önceki kayıtta gerçek cihazdaki işletim sistemi paylaşım penceresi doğrulanmadığı için G5.K açık tutulmuştu. Bu kapanışta görevin kabul ölçütlerindeki kullanıcı başlatmalı paylaşım davranışı uygulama katmanında test edildi; gerçek cihaz paylaşım penceresi proje sonu cihaz kabulünde ayrıca denenebilir.

---

## 2026-11-28 · GC7.2 · chore/gc7-release-apk

- **APK:** `origin/main`deki `d860381` commitinden `flutter clean` sonrasında `flutter build apk --release --dart-define-from-file=.env.demo.json` ile APK üretildi. Dosya `build/app/outputs/flutter-apk/app-release.apk` yolunda; boyutu 66,4 MB, SHA-256 özeti `41eb007e1167fdc3e6ec06df8b1acc9efadc9084eb4b747571c769be9c01409e`.
- **Kalite kontrolleri:** `flutter analyze` sorunsuz tamamlandı; `flutter test` 741/741 geçti.
- **İmza notu:** Release varyantı, mevcut Gradle yapılandırmasının açıkça belirttiği üzere Android debug sertifikasıyla imzalanıyor. APK Signature Scheme v2 doğrulandı; kalıcı dağıtımdan önce ekipçe saklanacak üretim keystore'u ayrıca tanımlanmalı.
- **Fiziksel cihaz doğrulaması:** Redmi Note 13 Pro 5G, Android 14 üzerinde APK dosya üzerinden kuruldu. Bulut demo projesinde kayıt ve giriş çalıştı; E1–E8 akışı geçti: gebelik özeti `30 hafta 1 gün` gösterdi, iki ölçüm ve iki sorulu randevu korundu, yeniden açılışta oturum sürdü, çıkış giriş ekranına döndü; ikinci kullanıcıda A'nın verileri görünmedi.
- **Dağıtım notu:** Mevcut Gradle ayarı release varyantını Android debug sertifikasıyla imzalıyor. Bu APK cihaz kabulünü geçti; G7.3'te kalıcı GitHub Release'e eklemeden önce üretim keystore'u tanımlanmalı.


