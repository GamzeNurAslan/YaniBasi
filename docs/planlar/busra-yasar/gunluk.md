# Büşra Yaşar — Günlük

## 2026-11-25 · BY7.K · chore/by7k-kontrol
- **Yapılan:** Final kontrolü `main` (`f57930e`) üzerinde. Planda BY7.1, BY7.2 (başkası yaptı, #174), BY7.3, GC7.3 ve BY6.F1 `main`'de birleşmiş ve `[x]`; BY7.3 bu PR'da `[x]` yapıldı. Planda yalnızca BY7.K `[ ]` kalıyor (görev PR'ı birleşince `git log`'dan anlaşılır; satırı sonraki küçük plan PR'ında `[x]` yapılır). `[-]` yok.
- **Testler:** `flutter test -j 12` → 729/729 geçti; kodda değişiklik yok.
- **Sorun / karar:** Karar notu: BY7.K kendi PR'ında kendini `[x]` yapmadı (CLAUDE.md §8 ve plan kuralı). Proje özeti aşağıda.
- **Sıradaki:** Planımda iş kalmadı. Yalnızca BY7.K satırının `[x]` işareti.

### Proje özeti (Büşra Yaşar)
- **Görevler:** 36 görev `[x]`, 1 görev (BY7.K) birleşme bekliyor, iptal yok. Bunların kendi görevlerim dışında devraldıklarım: BT4.M, GC4.1, BT4.3, GC4.3, G6.F1, GC6.2, GC7.3.
- **İçerik:** `assets/content/weekly_tr.json` 37 hafta (4–40); 9 hafta `published` (8, 12, 16, 20, 24, 28, 32, 36, 40), 28 hafta `draft` (yayım ve inceleme G3.R ve içerik sürecinde). 3 kaynak bağlantısı 2026-11-24'te denendi, `accessed_on` ve `content_version` güncel.
- **Belgeler:** `docs/kullanici-rehberi.md` (11 bölüm, 14 ekran görüntüsü), `docs/icerik/persona-ayse.md` (12 adımlı demo sırası), `docs/sunum/` (24 ekran görüntüsü, 2 diyagram, README), `docs/icerik/rapor-incelemesi.md`, `docs/icerik/esik-teyidi.md`, `docs/ui/uygulama-ikonu-1024.png`; uygulama ikonu (GC7.1, devralındı).
- **Test kayıtları:** `docs/test-kayitlari/fonksiyonel-hafta6.md` (18 senaryo, otomatik + yerel + bulut elle: hepsi ✓), `cihaz-hafta6.md` (Pixel 7 emülatörü 17/17, Samsung SM-A245F 16/17), `veri-hafta6.md`. `flutter test` 729/729.
- **Açık / sonraya kalan:**
  - #178: ağ yokken açılışta sonsuz yükleme (orta öncelik, kritik değil); düzeltme sahibi belli değil (Gamze'ye soruldu, cevap bekleniyor).
  - Kullanıcı rehberinin APK kurma bölümü GC7.2 (APK dağıtımı) sonrası güncellenmeli.
  - Seed'de belirti kaydı yok; demoda belirti günlüğü boş durumda.
  - Elle: hazırlık listesinde ağ hatasında geri alma yalnızca otomatik testle kapsanıyor.
  - GitHub Actions faturalandırma nedeniyle çalışmadı; son PR'lar CLAUDE.md'deki istisna gereği yerel doğrulamayla (format, analyze, test) birleştirildi.

## 2026-11-25 · BY7.3 · docs/by7-persona
- **Yapılan:** `docs/icerik/persona-ayse.md` yazıldı: uydurma Ayşe (24. hafta) hikâyesi, hesaplar (yerel `ayse.demo@example.com`, bulut için ekibin demo hesabı), seed verisinin tablosu (`supabase/seed.sql` ile satır satır karşılaştırıldı), bulutta elle girilecek veri listesi, 12 adımlı demo sırası (her adım için söylenecek cümle ve GC7.3 ekran görüntüsü), "yorum yapılmaz" notu. Demoda girilecek yeni veriler: tansiyon 113/72, kan şekeri 92 (açlık), yeni soru, "Havlu" işareti; seed'deki değerlerle çelişmiyor.
- **Testler:** Yalnızca belge; kodda değişiklik yok. Elle: seed ile karşılaştırma (tarihler göreli, ölçüm sayıları ve değerleri, randevu metinleri, 5 hazırlık anahtarı) tutuyor. Planda BY7.1 `[x]` yapıldı (#184).
- **Sorun / karar:** Karar notu: demo şifresi persona belgesine yazılmadı, [kurulum.md §9](../../kurulum.md)'a bağlandı. Karar notu: seed'de nabız, kan şekeri ve belirti kaydı yok; demoda yalnızca kan şekeri girilmesi önerildi, belirti günlüğü demoya konmadı (boş durum). Seed'e belirti eklenirse persona güncellenmeli. Grafiğin kaç kayıtla çizildiği doğrulanmadı, demo öncesi denenmeli.
- **Sıradaki:** BY7.K (final kontrolü)

## 2026-11-25 · BY7.1 · docs/by7-kullanici-rehberi
- **Yapılan:** `docs/kullanici-rehberi.md` yazıldı: öğrenci projesi uyarısı, tıbbi sınır notu ve 11 bölüm (APK kurma, kayıt/giriş/şifre sıfırlama, rıza, başlangıç formu, ana sayfa, ölçümler ve belirti günlüğü, randevular ve sorular, hazırlık listesi, rapor, tehlike işaretleri/112, profil ve çıkış). 14 ekran görüntüsü GC7.3'ten (`docs/sunum/ekranlar/`) bağlandı; bütün bağlantılar dosya olarak mevcut. Anlatılan davranışlar koddan doğrulandı: hatırlatma seçenekleri (Yok, 1 saat, 1 gün, 2 gün önce), ölçüm aralıkları (`measurement_limits.dart`), randevu durumları, rapor seçenekleri, çıkışta bildirimlerin iptali.
- **Testler:** Yalnızca belge; kodda değişiklik yok. Elle: görüntü bağlantıları betikle denetlendi (14/14 var).
- **Sorun / karar:** Karar notu: APK'nın nasıl dağıtılacağı (GC7.2, Gamze) henüz belli olmadığı için kurma bölümü "ekip sana APK dosyası verir" diye genel yazıldı; dağıtım netleşince güncellenmeli. Karar notu: bulut projede e-posta doğrulaması açık olduğu için kayıt bölümüne "doğrulama e-postası gelirse bağlantıya dokun" notu ve "demo için hazır hesap" önerisi eklendi. Rehberde `ayse.demo` şifresi yazılmadı.
- **Sıradaki:** BY7.3 (persona), sonra BY7.K

## 2026-11-25 · GC7.3 · docs/gc7-sunum
- **Yapılan:** `docs/sunum/ekranlar/` altına 24 ekran görüntüsü (`01-giris` … `24-sifre-sifirla`): giriş, kayıt, rıza, başlangıç formu, ana sayfa (2), haftalık içerik, takvim, hazırlık, tehlike işaretleri, rapor (seçim, önizleme), takip, ölçüm ekle, belirti (2), randevu (liste, ayrıntı, sorular, ekle), profil, gebelik düzenle, çıkış onayı, şifre sıfırlama. Yerel Supabase + `supabase db reset` sonrası seed'deki `ayse.demo@example.com` (24. hafta) ile, Pixel 7 emülatöründe, release APK. Durum/gezinme çubuğu kırpıldı, 720 px genişlik; en büyük dosya 261 KB. `docs/sunum/mimari-diyagram.png` ve `akis-diyagram.png` (Pillow ile, uygulama paletiyle; kaynak `architecture.md`). `docs/sunum/README.md` ekran listesi (BY7.1 için).
- **Testler:** Yalnızca belge ve görsel; kodda değişiklik yok (`flutter test` bu dalda çalıştırılmadı, `main` ile aynı kod). Elle: ekranlar emülatörde gezilerek alındı, her görüntü gözle kontrol edildi.
- **Sorun / karar:** Karar notu: ekran görüntüleri gerçek telefon yerine emülatörden alındı (yerel seed verisi gerçek cihazdan erişilemez, 10.0.2.2). Karar notu: rıza ve başlangıç formu için seed dışı geçici bir hesap açıldı (yerel veritabanı, sentetik ad "Sunum"), görüntülerde kişisel veri yok. Not: emülatörde Google Çeviri katmanı kenarda ince çizgi bırakıyordu, kırpılarak giderildi. Belirti günlüğü ekranı boş durumda (seed'de belirti yok); dolu liste istenirse seed'e belirti eklenmeli.
- **Sıradaki:** BY7.1 (kullanıcı rehberi; GC7.3 birleşince uygun), sonra BY7.3

## 2026-11-25 · GC7.1 · feature/gc7-son-duzenlemeler (devralındı → Büşra Yaşar, 2026-11-25)
- **Yapılan:** Uygulama ikonu: petrol (`#407C87`) zeminde beyaz büyük daire ve yanında şeftali (`#FCD8CC`) küçük daire ("yan yana"). 1024×1024 kaynak `docs/ui/uygulama-ikonu-1024.png` (31 KB). Eski ikonlar `mipmap-{mdpi…xxxhdpi}/ic_launcher.png` (48–192 px, yuvarlak köşeli), adaptive ikon (Android 8+): `mipmap-anydpi-v26/ic_launcher.xml`, `ic_launcher_foreground.png` (108–432 px) ve `values/ic_launcher_background.xml`. Pillow ile üretildi; ek paket yok. Uygulama adı "Yanıbaşı" zaten doğruydu.
- **Testler:** `dart format` 0 değişiklik; `flutter analyze` temiz; `flutter test -j 12` → 729/729 geçti; `flutter build apk --release` derlendi. Elle: Samsung SM-A245F'e kuruldu, ikon ve ad doğru görünüyor (kullanıcı onayladı).
- **Sorun / karar:** Karar notu: planın "kalan küçük arayüz düzeltmeleri" adımı için somut bir liste yoktu; kapsama yalnızca ikon alındı, arayüz düzeltmesi yapılmadı. Ağ yokken açılışta sonsuz yükleme (#178) bu görevde yapılmadı, ayrı karar bekliyor. Karar notu: splash rengi zaten beyaz (`launch_background.xml`), bu da `AppColors.white` (sayfa zemini); planda geçen `AppColors.background` diye bir sabit yok, değiştirilmedi.
- **Sıradaki:** GC7.3 (GC7.1 birleşince), sonra BY7.1

## 2026-11-25 · BY6.F1 · test/by6f1-elle-sutunlar
- **Yapılan:** `fonksiyonel-hafta6.md` içindeki 18 senaryonun elle sütunları dolduruldu. Bulut: Samsung SM-A245F (Android 16) gerçek telefon + bulut demo projesi, release APK, 18/18 ✓. Yerel: Pixel 7 emülatörü (Android 13) + yerel Supabase (`supabase db reset` sonrası temiz veritabanı), release APK, 18/18 ✓. Sonuçlar elle denenip kullanıcı tarafından bildirildi; deneme hesapları sentetik, bulutta işten sonra silinecek.
- **Testler:** Yalnızca belge; kodda değişiklik yok. Elle: yerel 18/18, bulut 18/18. Senaryolarda hata bulunmadı, yeni issue yok.
- **Sorun / karar:** Karar notu: senaryo 17'nin "ağ hatasında geri alma" kısmı elle denenmedi, yalnızca otomatik testle kapsanıyor (kayıtta belirtildi). Ağ yokken açılış hatası #178 ayrı kayıtlı.
- **Sıradaki:** GC7.3 (GC7.1'i bekliyor), BY7.1

## 2026-11-25 · BY6.K · chore/by6k-kontrol
- **Yapılan:** Hafta 6 kontrolü `main` (`947ed35`) üzerinde yapıldı.
  - BY6.1: `fonksiyonel-hafta6.md` var, 18 senaryonun otomatik sütunu ✓; elle yerel/bulut sütunları ⏳ (eksik).
  - BY6.2: `weekly_tr.json` içinde `content_version` ve üç `accessed_on` 2026-11-24; birleşmiş (#172).
  - GC6.2: `cihaz-hafta6.md` dolu; C1 17/17, C2 16/17; madde 10 için #178 (orta). Birleşmiş (#179).
  - G6.F1: birleşmiş (#164).
- **Testler:** `flutter test -j 12` → 729/729 geçti; `supabase/` değişmedi.
- **Sorun / karar:** Eksik için plana **BY6.F1** eklendi (fonksiyonel kaydın elle sütunları). Karar notu: kritik/yüksek hata bilinmiyor; #178 orta öncelikli ve açık. Bu makinede `gh` olmadığı için açık issue listesi GitHub arayüzünden kontrol edildi (Issues sekmesinde 2 açık issue göründü; biri #178, diğerinin önceliği bu kontrolde incelenmedi). Planda GC6.2 ve BY7.2 `[x]` yapıldı (main'de birleşmişti). CI faturalandırma nedeniyle çalışmıyor; yerel doğrulama esas.
- **Sıradaki:** BY6.F1; sonra GC7.3 (GC7.1'e bağlı, bekliyor) ve BY7.1

## 2026-11-24 · BY7.2 · docs/by7-icerik-belgesi
- **Yapılan:** `docs/content-strategy.md` uygulandığı hâliyle güncellendi: kullanılan kaynaklar (WHO kayıtlı ama hiçbir haftaya bağlı değil; ACOG yalnızca TDT için), yayımlanan hafta sayısı (9 published / 28 draft), inceleme süreci nasıl işledi (G3.R, BY6.2), uyarı metinlerinin son hâli (tablo), acil durum bölümü (tehlike işaretleri ekranı, 112 butonu M7.5), kaynak tablosu tarihleri ve NHS bağlantısı. Plan: BY6.2 `[x]` yapıldı (#172 ile birleşti).
- **Testler:** Yalnızca belge; `flutter analyze` temiz, `flutter test` 729/729 geçti; `supabase/` değişmedi.
- **Sorun / karar:** Karar notu: GC6.2 isteğiyle bekletildi, BY6.K ona bağlı olduğu için atlandı; GC7.3/BY7.1 GC7.1'i bekliyor, bu yüzden sıradaki uygun iş BY7.2 oldu. Belgedeki iddialar kodla karşılaştırıldı (disclaimers.dart, weekly_tr.json, home_view, danger_signs_screen).
- **Sıradaki:** GC7.3 / BY7.1 (GC7.1 bekliyor); BY6.K (GC6.2 bekliyor)
## 2026-11-25 · GC6.2 · test/gc6-cihaz-testleri (devralındı → Büşra Yaşar, 2026-11-01)
- **Yapılan:** `docs/test-kayitlari/cihaz-hafta6.md` tamamlandı. Release APK bulut demo projesine bağlı olarak iki cihazda denendi: C1 Pixel 7 emülatörü (Android 13, yerel Supabase) 17/17 ✓; C2 Samsung SM-A245F (gerçek telefon, Android 16, bulut) 16/17 ✓. Sonuçlar elle denenip kullanıcı tarafından bildirildi. Test hesapları denemeden sonra Dashboard'dan silindi.
- **Testler:** Yalnızca belge; kodda değişiklik yok. APK `flutter build apk --release` ile derlendi.
- **Sorun / karar:** Madde 10 (ağ yokken açılış) C2'de ✗: uçak modunda açılış ekranı sürekli dönüyor, hata mesajı yok; ağ gelince kendiliğinden açılıyor, çökme yok. Issue #178 (orta öncelik, kritik değil). Karar notu: madde 17'de saat dilimi değişince randevu saati aynı an olarak gösteriliyor (Almanya'da 2 saat erken, Türkiye'ye dönünce ilk saat); randevu zamanı tek bir an olarak saklandığı için beklenen davranış sayıldı. Madde 13'te C2'de yalnızca büyük yazı tipi denendi; ≤ 360 dp C1'de ✓. C1 yerel Supabase ile denendi (yerel adres gerçek cihazdan erişilemez).
- **Sıradaki:** BY6.K (kritik/yüksek issue yok); GC7.1'e bağlı GC7.3

## 2026-11-24 · BY7.2 · docs/by7-icerik-belgesi
- **Yapılan:** `docs/content-strategy.md` uygulandığı hâliyle güncellendi: kullanılan kaynaklar (WHO kayıtlı ama hiçbir haftaya bağlı değil; ACOG yalnızca TDT için), yayımlanan hafta sayısı (9 published / 28 draft), inceleme süreci nasıl işledi (G3.R, BY6.2), uyarı metinlerinin son hâli (tablo), acil durum bölümü (tehlike işaretleri ekranı, 112 butonu M7.5), kaynak tablosu tarihleri ve NHS bağlantısı. Plan: BY6.2 `[x]` yapıldı (#172 ile birleşti).
- **Testler:** Yalnızca belge; `flutter analyze` temiz, `flutter test` 729/729 geçti; `supabase/` değişmedi.
- **Sorun / karar:** Karar notu: GC6.2 isteğiyle bekletildi, BY6.K ona bağlı olduğu için atlandı; GC7.3/BY7.1 GC7.1'i bekliyor, bu yüzden sıradaki uygun iş BY7.2 oldu. Belgedeki iddialar kodla karşılaştırıldı (disclaimers.dart, weekly_tr.json, home_view, danger_signs_screen).
- **Sıradaki:** GC7.3 / BY7.1 (GC7.1 bekliyor); BY6.K (GC6.2 bekliyor)
## 2026-11-25 · GC6.2 · test/gc6-cihaz-testleri (devralındı → Büşra Yaşar, 2026-11-01; yarım)
- **Yapılan:** `docs/test-kayitlari/cihaz-hafta6.md` yazıldı. Release APK (`main` @ `7fabfd4`) yerel Supabase'e bağlı, Pixel 7 emülatöründe (Android 13) çalıştırıldı; testing-strategy §6.1'deki 17 madde elle denendi, C1 için hepsi ✓ (kullanıcı bildirdi). C2 (gerçek cihaz) sütunu ⏳.
- **Testler:** Yalnızca belge; kodda değişiklik yok. APK `flutter build apk --release` ile derlendi.
- **Sorun / karar:** GC6.2 **bitmedi**: plan en az iki cihaz istiyor, ikinci cihaz (gerçek telefon, bulut demo projesi gerekir) denenmedi. Kabul ölçütü "liste eksiksiz" karşılanmadı; plan `[x]` yapılmadı, BY6.K bekliyor. Kritik hata bulunmadı, issue açılmadı. Karar notu: C1 yerel Supabase ile denendi (yerel adres gerçek cihazdan erişilemez).
- **Sıradaki:** GC6.2'nin C2 kısmı (bulut `.env.cloud.json` + gerçek telefon); sonra BY6.K

## 2026-11-24 · BY6.2 · content/by6-son-gozden-gecirme
- **Yapılan:** 3 kaynak bağlantısı açıldı (Sağlık Bakanlığı DÖBR PDF, WHO ANC haberi, NHS hafta hafta rehberi): üçü de HTTP 200, kırık bağlantı yok. `accessed_on` üç kaynakta `2026-11-24` yapıldı, `content_version` `2026-11-24`. Hâlâ `draft` olan 28 hafta: 4, 5, 6, 7, 9, 10, 11, 13, 14, 15, 17, 18, 19, 21, 22, 23, 25, 26, 27, 29, 30, 31, 33, 34, 35, 37, 38, 39. `published`: 8, 12, 16, 20, 24, 28, 32, 36, 40 (9 hafta). Plan: BY6.1 `[x]` yapıldı (main'de #171 ile birleşti).
- **Testler:** `flutter test` → 729/729 geçti (içerik testleri 12/12); `flutter analyze` temiz; `supabase/` değişmedi.
- **Sorun / karar:** Bağlantılar yalnızca curl ile (HTTP durumu) denendi; sayfa içeriğinin hâlâ aynı olduğu gözle kontrol edilmedi. Karar notu: draft haftalar bu görevin kapsamı dışında (inceleme/yayım G3.R ve içerik sürecinde) olduğu için olduğu gibi bırakıldı, yalnızca listelendi.
- **Sıradaki:** BY6.K (GC6.2 cihaz testi bekliyor)

## 2026-11-22 · BY6.1 · test/by6-fonksiyonel
- **Yapılan:** `docs/test-kayitlari/fonksiyonel-hafta6.md` (18 senaryo) yazıldı; otomatik sütun gerçek testlerle dolduruldu, yerel/bulut elle sütunları ⏳ bırakıldı. W3/W5/W6 denetlendi: tek eksik W5 "kaydet → listede görünür" idi (yalnız kilo); `measurement_route_test.dart`'a tansiyon, nabız, kan şekeri testleri eklendi. ATDD: `atdd/BY6.1.md`. Plan: BY5.K ve G6.F1 `[x]` yapıldı (main'de birleşmişti).
- **Testler:** `flutter test` → 729/729 geçti; `flutter analyze` temiz; `supabase/` değişmedi.
- **Sorun / karar:** Elle yerel + bulut denemesi ve issue açma yapılmadı (kullanıcı adımı); BY6.1'in "kayıt dosyası dolu" ölçütü bunlar bitince tamamlanır. Bu makinede `gh` yok.
- **Sıradaki:** BY6.2 (En erken 2026-11-23)

## 2026-11-21 · BY5.K · chore/by5k-kontrol
- **Yapılan:** Hafta 5 kontrolü `main` (`80e13c9`) üzerinde yapıldı.
  - BY5.1: `answerNote` alanı ve `onEditAnswerNote` callback'i var, "cevap notu" widget testleri geçiyor.
  - BY5.3: `report_options_view.dart` ve `report_options_screen.dart` main'de; görünüm testleri (varsayılan seçim, gebelik başından beri ön ayarı, tür seçimi, "Önizle" pasifliği, soru anahtarı, gizlilik metni) geçiyor.
  - BY5.2: `docs/icerik/rapor-incelemesi.md` var; B1–B4 düzeltmesi kodda doğrulandı (`report_pdf_builder.dart` alt bilgisinde uyarı cümlesi ve "Sayfa N / M").
  - Hafta 5 PDF paketi (BT5.2, GC5.2, M5.x, G5.K) main'de.
- **Testler:** `dart format` 0 değişiklik; `flutter analyze` → sorun yok; `flutter test` → 718/718 geçti; `supabase/` değişmedi.
- **Sorun / karar:** Karar notu: BY5.3'ün kabul ölçütü satırı (`[ ] seçimler ReportOptions'a doğru dönüşüyor`) görev `[x]` olduğu hâlde işaretsiz kalmış; testlerle doğrulandı. Plan dosyasına bu PR'da dokunulmadı, F görevi açılmadı; satır ve BY5.K `[x]` işareti sonraki küçük plan PR'ında yapılacak. Bu makinede `git fetch` günlerce çalışmadığı için eski `feature/by5-rapor-secimi` dalı (BY5.3'ün ikinci kopyası) yanlışlıkla push'landı; main'deki #135 ile çakışıyor, PR açılmadı, dal silinebilir. Elle cihaz kontrolü bu görevin kapsamı değil (GC6.2).
- **Sıradaki:** BY6.1 (Fonksiyonel testler)

## 2026-11-19 · G6.F1 · Gamze'den devralındı

- **Başlangıç:** `fix/g6f1-macos-eklenti-kaydi` dalında macOS eklenti kaydı güncellendi; `flutter_local_notifications`, `flutter_timezone` ve `share_plus` kaydı eklendi.
- **Mevcut kanıt:** Windows'ta hedefli paylaşım/bildirim testleri 8/8 geçti.
- **Sıradaki:** macOS ortamında `flutter pub get` ve `flutter build macos` çalıştır; başarılı olursa F1'i `[~]` yapıp `G6.F1: macOS eklenti kaydı` başlıklı PR aç.

---

En yeni girdi en üstte. Biçim:

```markdown
## YYYY-AA-GG · <ID> · <dal>
- **Yapılan:** …
- **Testler:** `flutter test` → N/N geçti; `supabase test db` → …
- **Sorun / karar:** … (yoksa "Yok")
- **Sıradaki:** <ID>
```

## 2026-11-19 · BY5.2 · docs/by5-rapor-incelemesi
- **Yapılan:** Sentetik veriyle örnek PDF üretildi (3 sayfa), metni okundu; bulgular `docs/icerik/rapor-incelemesi.md` dosyasına yazıldı. Yorum/tanı/renkli uyarı yok, alt bilgi metni doğru. Bulgular: B1 (orta) uyarı cümlesi yalnızca son sayfada; B2–B5 düşük/bilgi. Düzeltmeler için Meyrem'e issue açıldı (#158); B1–B4 aynı PR'da düzeltildi (alt bilgi + sayfa no her sayfada, glukoz koşulu, "Not:" etiketi), B5 eklenmedi.
- **Testler:** Yalnızca belge. Örnek PDF için geçici test dosyası yazıldı, çalıştırıldı ve silindi (repoda yok). `supabase/` değişmedi. Düzeltmelerden sonra `flutter test` → 714/714 geçti, analyze temiz.
- **Sorun / karar:** Karar notu: B5 (randevu durumu) bilgi notu olarak bırakıldı; bulgular kapatıldı sayıldı.
- **Sıradaki:** BY5.K

## 2026-11-17 · BY5.3 · feature/by5-rapor-secimi
- **Yapılan:** `report_options_view.dart` (tarih ön ayarları, ölçüm türü kutuları, randevu/soru anahtarları, `onPreview(ReportOptions)`, gizlilik metni); ATDD dosyası ve widget testleri.
- **Testler:** `flutter test` → 650/650 geçti; `flutter analyze` temiz; `supabase/` değişmedi.
- **Sorun / karar:** Karar notu: G5.1 commit başlığı `G5.1:` biçiminde değil (`feat: G5.1 …`), içeriği main'de olduğu için bağımlılık sağlanmış sayıldı. Karar notu: "Bitiş" günü 23:59:59.999'a çekilir; soru anahtarı randevu kapalıyken pasif ve `false` döner.
- **Sıradaki:** BY5.2 (GC5.2 bekliyor)

## 2026-11-05 · BY5.1 · feature/by5-cevap-notu
- **Yapılan:** Soru görünümüne "Doktorun cevabı / notun" alanı (≤ 2000 karakter, `onEditAnswerNote`); randevu `completed` iken alan notsuz da görünür, iptalde salt okunur. Controller'a `editAnswerNote` (boş → `null`), detay ekranına bağlama. ATDD: `atdd/BY5.1.md`.
- **Testler:** `flutter test` → 629/629 geçti; `flutter analyze` temiz. `supabase/` değişmedi.
- **Sorun / karar:** Karar notu: boş not kaydedilirse notu temizler (view `''` yollar, controller `null` yazar). Sürükleme testinin kaydırma mesafesi 300→400 yapıldı (satır yükseldi).
- **Sıradaki:** BY5.3 (G5.1 bekliyor; P paketi kararı G5.0'a bağlı)

---

## 2026-11-02 · Hafta 0–4 kapanış işaretleri · chore/by-hafta0-4-kapanis
- **Yapılan:** BY4.K (#118) birleşti, `[x]`. Önceki haftalarda kanıtı olan eski `[ ]` ölçütler `[x]` yapıldı: BY0.1 (PR #2), BY2.1 (9 hafta yayımlı), BY3.2 (uyarı testleri, renkli risk yok), BY4.2 (G3.R'de incelendi), BY3.K metni. Yalnızca plan/günlük.
- **Testler:** Yalnızca plan/günlük.
- **Sorun / karar:** BY2.F2 elle denendi (Pixel 7 emülatörü, yerel Supabase, `ayse.demo` hesabı): yayımlı haftanın kaynak bağlantısı tarayıcıda açıldı, ağ kapalıyken açılamama durumu görüldü. BY2.F2 ve BY2.2'deki ölçüt `[x]`. Sonuç kullanıcı beyanına dayanır. Hafta 0–4'te açık iş kalmadı. Not: giriş ilk denemede görünüm galerisi (`main_gorunumler.dart`, sahte giriş `demo12345`) yüzünden reddedildi; gerçek uygulama `Demo1234!` ile açıldı.
- **Sıradaki:** BY5.1

## 2026-11-02 · BY4.K · chore/by4k-kontrol
- **Yapılan:** Hafta 4 kapanışı. Görevler `main` üzerinde denendi: BT4.M (#102), BY4.1 (#103), GC4.1 (#104), BY4.2 (#72), BT4.3 (#83), GC4.3 (#106) birleşmiş, dosyalar ve testleri var. Randevu ve liste görünümleri 360 dp ve 1,3 yazı ölçeğinde: soru, liste, detay ve hazırlık listesi testlerinde bu ölçek zaten var; testi olmayan randevu formu geçici bir denemeyle aynı koşulda (bildirim izni kapalı bilgi kutusu açık) denendi, taşma yok (deneme dosyası silindi).
- **Testler:** `dart format` → temiz; `flutter analyze` → No issues found!; `flutter test` → 620/620 geçti; `supabase/` değişmedi.
- **Sorun / karar:** Eksik yok, F görevi gerekmedi. Not: BY4.2'deki "tehlike işaretleri ... incelemeden geçti" ölçütü planda `[ ]` kalmış, ama G3.R'de (Gamze, #96/#97) "tehlike işaretleri incelendi" `[x]`; sonraki plan-işareti PR'ında `[x]` yapılacak. Randevu ve hazırlık ekranları cihazda ve gerçek Supabase'e karşı BT4.K'de denendi (Büşra Tıraş günlüğü). BY2.F2 (cihazda kaynak bağlantısı) hâlâ elle bekliyor.
- **Sıradaki:** BY5.1 (BY4.1 ve BT4.4 birleşmiş), BY2.F2 (elle)

## 2026-11-01 · BY2.F1 · chore/by2-f1-olcut-kapanisi
- **Yapılan:** BY2.F1'de açık kalan "9 hafta `published`" ölçütü ve BY2.4'teki eski "hiçbir hafta yayımlanmadı" ölçütü, `weekly_tr.json` ve G3.R (#96, #97) kanıtıyla `[x]` yapıldı. Yalnızca plan dosyası değişti.
- **Testler:** `flutter test test/unit/content/` → 12/12 geçti
- **Sorun / karar:** Yok. Kanıt: 9 hafta yayımlı, hepsinde `reviewed_by` Gamze Nur Aslan ≠ `written_by` Büşra Yaşar, `reviewed_on` 2026-11-01; taslak haftalarda gözden geçiren kaydı yok.
- **Sıradaki:** BY2.F2 (cihazda elle deneme), BY4.K

## 2026-11-01 · BY3.2 · feature/by3-belirti-gorunumu
- **Yapılan:** (devralındı → Büşra Yaşar, 2026-11-01) Paket S belirti günlüğü görünümleri: `SymptomType` (`dbValue`/`fromDb`, data-model §5.8 listesiyle aynı), `SymptomInput`, `SymptomLog`, doğrulayıcılar, `SymptomFormView` (çipli belirti ve 1–5 şiddet seçimi, tarih-saat, not ≤ 500, üstte her zaman görünen uyarı kutusu), `SymptomListView` (liste, silme onayı, boş durum, uyarı) ve `Disclaimers.symptoms`. ATDD: `atdd/BY3.2.md`. GC4.3 planda `[x]` yapıldı.
- **Testler:** `flutter test` → 565/565 geçti (yeni 17); `flutter analyze` → No issues found!; `dart format` → temiz; `supabase test db` → N/A (supabase/ değişmedi)
- **Sorun / karar:** Karar notu: liste görünümü için `SymptomLog` modeli (fromJson'suz) eklendi; BT3.5 `fromJson`'u ekler. Karar notu: not alanı `maxLength` ile 500'de keser, 501 girilemez; doğrulayıcı ayrıca birim testle kapsandı. Şiddet renklendirilmez, yalnızca "3/5 · Orta" metni. Görünümler cihazda denenmedi. Yerel `dart` PATH'te eski bir SDK'ya işaret ediyor ve `dart format` takılıyor; Flutter'ın kendi `dart`'ı kullanıldı.
- **Sıradaki:** BY4.K (Hafta 4 kontrolü)

## 2026-11-01 · GC4.3 · feature/gc4-hazirlik-listesi
- **Yapılan:** Gülbahar'dan devralınan GC4.3. `ChecklistView` (grup başlıkları, "N/M hazır" + çubuk, iyimser işaretleme, hata olunca geri alma + "Kaydedilemedi, tekrar dene." SnackBar), `ChecklistScreen` (`mark`/`unmark`, ardından `checklistProvider` ve `checklistProgressProvider` invalidate) ve `/ana-sayfa/hazirlik` rotası. ATDD: `atdd/GC4.3.md`. BT4.3 (#83) ve GC4.1 (#104) planda `[x]` yapıldı.
- **Testler:** `flutter test` → 548/548 geçti (yeni 13: 7 view + 6 screen); `flutter analyze` → No issues found!; `dart format` → temiz; `supabase test db` → N/A (supabase/ değişmedi)
- **Sorun / karar:** Karar notu: grubu şablonda olmayan madde "Diğer" altında gösterilir. Karar notu: aynı madde için bekleyen istek varken ikinci dokunma yok sayılır. Karar notu: aktif gebelik yoksa kayıt yapılmaz, görünüm geri alır. Ana sayfadan listeye giriş bağlantısı G4.2'nindir. Gerçek Supabase'e karşı ve cihazda denenmedi.
- **Sıradaki:** BY4.K (Hafta 4 kontrolü)

## 2026-11-01 · GC4.1 · feature/gc4-randevu-gorunumleri
- **Yapılan:** Gülbahar'dan devralınan GC4.1. `appointment_validators.dart` (`titleError`, `doctorNameError`, `locationError`, `notesError`, `scheduledAtWarning`), `AppointmentListView` (Yaklaşan/Geçmiş, durum rozeti, boş durum), `AppointmentFormView` (tarih/saat seçici, hatırlatma, `notificationsDenied` bilgi kutusu), `AppointmentDetailView` (onaylı durum değiştirme ve silme), ortak `AppointmentStatusBadge` ve biçim yardımcıları. Riverpod/Supabase importu yok. ATDD: `atdd/GC4.1.md`. BY4.1 planda `[x]` yapıldı (#103).
- **Testler:** `flutter test` → 535/535 geçti (yeni 22); `flutter analyze` → No issues found!; `dart format` → temiz; `supabase test db` → N/A
- **Sorun / karar:** Karar notu: `AppointmentFormView` imzasına `required String pregnancyId` eklendi (`onSubmit(AppointmentInput)` için gerekli; view bilemez). Screen yazan kişi (BT4.2/G4.x) bunu geçirmeli. Karar notu: Tamamlandı ve İptal et ikisi de onay ister. Karar notu: hatırlatma seçeneklerinde olmayan değer düzenlemede "Yok" açılır. `questionsSection` sınırlı yükseklikte verilmeli ve iptal edilmişte `readOnly` screen'de geçirilmeli. Ekran görüntüsü/cihaz denemesi yapılmadı.
- **Sıradaki:** GC4.3 ve BT4.3 (hazırlık listesi), BY4.K

## 2026-11-01 · BY4.1 · feature/by4-soru-gorunumu
- **Yapılan:** `AppointmentQuestionsView` (ekleme alanı 1–500 karakter, `ReorderableListView` ile sürükle-bırak, "Soruldu" onay kutusu, düzenleme diyaloğu, onaylı silme, boş durum, `readOnly`). Riverpod/Supabase importu yok. ATDD: `atdd/BY4.1.md`. BT4.M planda `[x]` yapıldı (#102).
- **Testler:** `flutter test` → 513/513 geçti (yeni 10 widget testi); `flutter analyze` → No issues found!; `dart format` → temiz; `supabase test db` → N/A
- **Sorun / karar:** Karar notu: düzenleme küçük bir diyalogla yapılır, metin `trim` edilip 1–500 denetlenir (DB `btrim` ile aynı). Karar notu: sürükleme için `onReorderItem` kullanıldı (`onReorder` kullanımdan kalktı). `answerNote` bu görünümde gösterilmiyor (planda yok). Ekran görüntüsü cihazda alınmadı.
- **Sıradaki:** GC4.1 (G4.1 birleşti; BT4.M birleşti), ardından GC4.3 ve BT4.3

## 2026-11-01 · BT4.M · feature/bt4-randevu-modeli
- **Yapılan:** Gülbahar'dan devralınan BT4.M. `Appointment`, `AppointmentStatus`, `AppointmentInput` (`toWriteJson`, `scheduled_at` UTC yazılır, okunurken yerel) ve `AppointmentQuestion` modelleri; Supabase/Riverpod importu yok. ATDD: `atdd/BT4.M.md`.
- **Testler:** `flutter test` → 494/494 geçti; `flutter analyze` → No issues found!; `dart format` → temiz; `supabase test db` → N/A (supabase/ değişmedi)
- **Sorun / karar:** Karar notu: plan "yazma için" dediği için `AppointmentInput.toWriteJson` eklendi (BT4.2 JSON'u yeniden yazmasın). Yerelde PATH'teki ayrı bir Dart SDK'sı `dart format`'ı kilitliyordu; Flutter'ın kendi Dart'ı kullanıldı. BY2.F2 (kaynak bağlantısı cihazda deneme) hâlâ bekliyor: 37 hafta `draft`, yayımlı hafta yok.
- **Sıradaki:** BY4.1 (BT4.M birleşince)

## 2026-10-31 · BY4.2 · content/by4-hazirlik-ve-tehlike
- **Yapılan:** `assets/checklists/hospital_bag_tr.json` (3 grup, 30 madde, anahtarlar `[a-z0-9_]`), `pubspec.yaml` assets, `Disclaimers.dangerSignsTitle/dangerSigns/emergencyCall`, `DangerSignsScreen` ve `/ana-sayfa/tehlike-isaretleri` rotası. Tehlike işaretleri Sağlık Bakanlığı rehberinin (WHO kopyası, PDF 2026-10-31'de okundu) madde 6.2 listesinin 13 maddesidir. BY3.K planda `[x]` yapıldı (#71).
- **Testler:** `flutter test` → 404/404 geçti; `flutter analyze` → No issues found!; `dart format` → temiz; `supabase test db` → N/A
- **Sorun / karar:** Karar notu: `content/` dalı olduğu için ATDD dosyası yazılmadı, testler önce yazıldı. Karar notu: "ateş" rehberdeki gibi sayısal eşik verilmeden yazıldı. Gülbahar incelemesi bekliyor; hazırlık listesi maddeleri genel içeriktir, kaynak gerektiren tıbbi iddia yok.
- **Sıradaki:** BY4.1 (BT4.2 bekliyor); BY2.F2 elle deneme

## 2026-10-31 · BY3.K · chore/by3k-kontrol
- **Yapılan:** Hafta 3 `main` üzerinde kontrol edildi. BY3.1: `MeasurementInput`, doğrulayıcılar ve form görünümü var; `65,5` kabul ediliyor, sınırlar `MeasurementLimits`'ten geliyor, değer yorumu yok, `Disclaimers.measurements` formda görünüyor, `measurements/domain` ve `presentation` içinde Supabase/Riverpod, `DateTime.now`, log yok. BY3.3: 13 hafta `weekly_tr.json`'da (hepsi `draft`), içerik testleri geçiyor. BY3.2 (S): Gamze'nin paket kararı yok, yapılmadı. BY3.3 planda `[x]` yapıldı (#70 birleşti).
- **Testler:** `flutter test` → 395/395 geçti; `flutter analyze` → No issues found!; `dart format` → değişiklik yok; `supabase test db` → N/A. Elle deneme gerektiren madde yok.
- **Sorun / karar:** Sorun: Haftalık içeriklerin hiçbiri `published` değil (37 hafta `draft`); Gülbahar'ın cümle cümle incelemesi bekliyor, BY2.F1'in kalan şartı ve BY2.F2 buna bağlı. F görevi açılmadı. Not: ilk `dart format` kontrolü sistem tarafından sonlandırıldı (çıkış 137), yeniden çalıştırılınca temiz çıktı.
- **Sıradaki:** BY4.2 (BY1.2 birleşti, uygun); BY4.1 BT4.2'yi (Büşra Tıraş) bekliyor

## 2026-10-31 · BY3.3 · content/by3-haftalar-23-40
- **Yapılan:** Demo haftaları dışındaki 23–40. haftalar için 13 hafta (23, 25, 26, 27, 29, 30, 31, 33, 34, 35, 37, 38, 39) özgün Türkçe metin `weekly_tr.json`'a eklendi, hepsi `status: "draft"`. Kaynak: NHS hafta sayfaları (her sayfa ayrı çekildi); izlem cümlesi Sağlık Bakanlığı rehberindeki aralıklara (24–28, 36–38, 18–24) denk gelen 23, 25, 26, 27, 37, 38. haftalarda. `content_version` ve NHS `accessed_on` 2026-10-31 yapıldı. BY2.F1 (#69) birleştiği için planda `[x]` yapıldı.
- **Testler:** `flutter test` → 395/395 geçti; `flutter analyze` → No issues found!; `dart format` → değişiklik yok; `supabase test db` → N/A
- **Sorun / karar:** Karar notu: Beden ölçüsü, meyve karşılaştırması, aşı ve destek hattı bilgileri BY2.1'deki gibi bilerek yazılmadı. Karar notu: Hiçbir hafta `published` yapılmadı (yazandan farklı gözden geçiren şartı). Sorun: Sayfalar bir getirme aracıyla özetlendi, tam metin okunmadı; Gülbahar'ın cümle cümle karşılaştırması şart. Yasaklı kelime denetimi 25. ("yüksek" ses) ve 29. ("tanı" fiili) haftalarda kırmızı oldu, metinler düzeltildi.
- **Sıradaki:** BY3.K (BY3.3 birleşince); BY3.2 (S) paket kararı bekliyor; BY2.F2 yayımlı hafta olmadığı için bekliyor

## 2026-10-30 · BY2.F1 · content/by2-f1-yayimla
- **Yapılan:** Demo haftalarının (8, 12, 16, 20, 24, 28, 32, 36, 40) metni NHS hafta sayfalarıyla karşılaştırıldı; kaynakta karşılığı olmayan 11 cümle düzeltildi (8, 12, 16, 20, 24, 28, 32, 40. haftalar; 36. hafta olduğu gibi). BY3.1 (#68) birleştiği için planda `[x]` yapıldı.
- **Testler:** `flutter test test/unit/content` → 12/12 geçti; `flutter analyze` → değişen Dart dosyası yok; `supabase test db` → N/A
- **Sorun / karar:** Sorun: Sayfalar bir getirme aracıyla özetlendi, tam metin okunmadı; karşılaştırma özetlerle çapraz kontroldür, tam sayfa okuması değildir. Karar notu: Haftalar `draft` bırakıldı; `weekly_content_file_test.dart` yayımlanan haftada gözden geçirenin yazandan farklı olmasını şart koşuyor (`written_by` Büşra Yaşar). Yazandan farklı bir gözden geçiren onaylayana kadar `published` yapılmadı, BY2.F1 `[~]`. Onay gelince `reviewed_by`, `reviewed_on`, `status: published` küçük bir PR'la eklenecek; ardından BY2.F2.
- **Sıradaki:** BY3.3; BY2.F1'in kalanı (onay) ve BY2.F2 onaya bağlı

## 2026-10-30 · BY3.1 · feature/by3-olcum-formu
- **Yapılan:** `MeasurementInput`, `measurement_validators.dart` (`parseDecimal`, `parseInteger`, tür başına hata fonksiyonları, `optionalPulseError`, `bloodPressurePairError`, `noteError`, `measuredAtError`) ve `measurement_form_view.dart` (tür seçimi, türe göre alanlar, tarih/saat seçici, not, sorumluluk notu) yazıldı. ATDD: `atdd/BY3.1.md`. BY2.4 (#56) birleşmişti; planda `[x]` yapıldı.
- **Testler:** `flutter test` → 395/395 geçti (yeni: U3 doğrulayıcılar + W5 form görünümü); `flutter analyze` → No issues found!; `dart format` → değişiklik yok; `supabase test db` → N/A (`supabase/` değişmedi).
- **Sorun / karar:** Karar notu: Tansiyondaki nabız isteğe bağlı (`optionalPulseError`). Karar notu: Kan şekerinde bağlam seçimi zorunlu ve varsayılan yok ("Bir seçenek seç."), çünkü DB `health_measurements_shape` bağlamı zorunlu kılıyor. Karar notu: tarih seçici en fazla 2 yıl geriye gidiyor; gelecek zaman hem seçicide hem `measuredAtError` ile engelli. Öz-inceleme (/red-team) sonrası: kilo en fazla 2 ondalık basamak (DB numeric(5,2)), gelecek zaman hatası yalnızca Saat alanında, gelecek zaman için widget testi eklendi. Kırmızı test aşamasının çıktısı kaydedilmedi (doğrulayıcı dosyası yokken testler derlenmiyordu).
- **Sıradaki:** BY2.F1 (Gülbahar incelemesi bekleniyor); BY3.2 (S) paket kararı bekliyor; BY3.3 (BY2.4 birleşti, uygun)

## 2026-10-27 · BY2.4 · content/by2-haftalar-4-22
- **Yapılan:** Demo haftaları dışındaki 4–22. haftalar için 15 hafta (4, 5, 6, 7, 9, 10, 11, 13, 14, 15, 17, 18, 19, 21, 22) özgün Türkçe metin `weekly_tr.json`'a eklendi, hepsi `status: "draft"`. Kaynak: NHS hafta sayfaları (bu kez her sayfa ayrı ayrı çekildi); izlem cümlesi Sağlık Bakanlığı rehberindeki aralıklara (ilk 14 hafta, 18–24) denk gelen 4–7, 9–11, 13, 14, 18, 19, 21, 22. haftalarda, 15 ve 17'de yok. `content_version` ve NHS `accessed_on` 2026-10-27 yapıldı.
- **Testler:** `flutter test test/unit/content` → 12/12 geçti; `flutter test` → 324/324 geçti; `flutter analyze` → No issues found!; `supabase test db` → N/A. Yasaklı kelime denetimi 17. haftada "yüksek" yüzünden kırmızı oldu, metin düzeltildi.
- **Sorun / karar:** Karar notu: Beden ölçüsü, meyve karşılaştırması, vitamin/aşı/destek hattı bilgileri BY2.1'deki gibi bilerek yazılmadı. Karar notu: Hiçbir hafta `published` yapılmadı; "yayımlanan her hafta incelendi" ölçütü Gülbahar incelemesine bağlı (BY2.F1 ile aynı süreç). Sorun: Sayfalar bir getirme aracıyla özetlendi, tam metin okunmadı; Gülbahar'ın cümle cümle karşılaştırması şart.
- **Sıradaki:** BY2.F1 (Gülbahar incelemesi bekleniyor); sonra BY3.1

## 2026-10-26 · BY2.K · chore/by2k-kontrol
- **Yapılan:** Hafta 2 kontrolü `main` üzerinde (9d6ef3e). BY2.2: `url_launcher`, manifest sorgusu, kaynak/görünüm/ekran dosyaları ve `/ana-sayfa/hafta/:hafta` rotası var; yalnızca `published` hafta gösteriliyor (görünüm, ekran ve rota testleriyle kapsanıyor). BY2.3: `docs/icerik/esik-teyidi.md` var, `[x]`. BY2.1: 9 haftanın metni birleşti ama hepsi `draft`; içerik doğrulama testi (taslaklar dahil yapı ve yasaklı ifade denetimi) geçiyor.
- **Testler:** `flutter test` → 269/269 geçti; `flutter analyze` → No issues found!; `supabase test db` → N/A
- **Sorun / karar:** Açılan F görevleri: **BY2.F1** (Gülbahar incelemesi ve `published`; BY2.1'in "9 hafta published" ölçütü bu yüzden açık), **BY2.F2** (kaynak bağlantısının cihazda denenmesi; yayımlı hafta olmadan denenemiyor). Atlanan kontrol: "ana sayfadaki hafta ile hafta detayındaki hafta aynı mı" — GC2.3 `main`'de yok, atlandı. Not: BY2.3'ün kendi başlıklı commit'i yok (BY2.3 #10 birleşik commit'inde geldi); dosya mevcut.
- **Sıradaki:** BY2.F1 (Gülbahar incelemesi bekleniyor); BY2.4 bu oturumun kapsamı dışında

## 2026-10-26 · BY2.1 · content/by2-demo-haftalari
- **Yapılan:** Haftalar 8, 12, 16, 20, 24, 28, 32, 36, 40 için özgün Türkçe metin yazıldı (`weekly_tr.json`), hepsi `status: "draft"`. Kaynak: NHS hafta sayfaları (başlıklar ve gelişim bilgisi, kopyalama yok); izlem penceresi cümlesi 8, 12, 20, 24, 28, 36. haftalarda, Sağlık Bakanlığı rehberi izlem aralıklarına (ilk 14 hafta, 18–24, 24–28, 36–38) dayanıyor. NHS kaynak adresi taşınan sayfaya güncellendi (`accessed_on` 2026-10-26). İçerik testine taslaklar dahil yapı ve yasaklı ifade denetimi eklendi.
- **Testler:** `flutter test test/unit/content` → 12/12 geçti; yasaklı kelime denetimi "normal" eklenince kırmızı oldu, geri alındı.
- **Sorun / karar:** Sorun: Metinler 9 NHS sayfasının özetlerinden hazırlandı (sayfalar bir getirme aracıyla özetlendi, tam metin tek tek okunmadı); bu yüzden her cümlenin Gülbahar tarafından kaynağıyla karşılaştırılması şart, `published` yapılmadı ve `reviewed_by`/`reviewed_on` boş. Karar notu: Beden ölçüsü (cm, meyve karşılaştırması), kalp atış hızı, vitamin/aşı/ilaç ve kalori rakamları bilerek yazılmadı. Karar notu: Hareket azalması uyarısı hafta 32 ve 40'ta yalnızca "ebene/doktoruna başvur" diye yönlendirme olarak var (NHS); tehlike işaretleri listesi BY4.2'nin işi.
- **Sıradaki:** BY2.K (BY2.1 incelenip birleşince; Gülbahar onayı sonrası bir güncelleme PR'ında `published` yapılacak)

## 2026-10-26 · BY2.2 · feature/by2-hafta-detay
- **Yapılan:** `url_launcher` eklendi, manifest `<queries>` https VIEW intent'i eklendi. `weekly_content_source.dart` (`WeeklyContentSource`, `weeklyContentSourceProvider`, `weeklyContentProvider`), `week_detail_view.dart`, `week_detail_screen.dart` ve `/ana-sayfa/hafta/:hafta` rotası yazıldı. ATDD: `atdd/BY2.2.md`. Meyrem'in isteğiyle Meyrem'in oturumunda yapıldı.
- **Testler:** `flutter test` → 268/268 geçti (yeni 13: görünüm 5, ekran 6, rota 2); `flutter analyze` → No issues found!; `supabase test db` → N/A
- **Sorun / karar:** Karar notu: Ekran yalnızca `https` bağlantıları açar (AC-S2); `launchUrl` testte değiştirilebilsin diye ekrana isteğe bağlı `openUrl` parametresi eklendi. Karar notu: geçersiz hafta numarası rotada "hazırlanıyor" görünümünü gösterir. Açık: "kaynak bağlantısı tarayıcıda açılıyor" ölçütü cihazda elle denenmeli (Meyrem).
- **Sıradaki:** BY2.1 (içerik)

## 2026-10-26 · BY1.K · chore/by1k-kontrol
- **Yapılan:** Hafta 1 kontrolü `main` üzerinde (28f2d3f): BY1.1 ve BY1.2 dosyaları var; doğrulama fonksiyonları sınır testleriyle, form görünümü W3 testleriyle, içerik şeması içerik doğrulama testiyle kapsanıyor; görünümde Riverpod/Supabase importu yok; `assets/content/` pubspec'te. Bozulmuş içerikte testin kırmızı olduğu BY1.2'de gösterilmişti. Eksik bulunmadı, F görevi açılmadı. Hafta özeti: BY1.1 ve BY1.2 birleşti, BT2.3 için `OnboardingView` hazır.
- **Testler:** `flutter test` → 255/255 geçti; `flutter analyze` → No issues found!; `supabase test db` → N/A
- **Sorun / karar:** Yok
- **Sıradaki:** BY2.2 (kod), BY2.1 (içerik, kaynak okuması gerekiyor)

## 2026-10-26 · BY1.2 · feature/by1-icerik-semasi
- **Yapılan:** `assets/content/weekly_tr.json` (şema v1, 3 kaynak, `weeks: []`), `pubspec.yaml` assets, `weekly_content.dart` (`ContentStatus`, `ContentSource`, `WeekContent`, `WeeklyContentFile`) ve içerik doğrulama testi yazıldı. ATDD: `atdd/BY1.2.md`. Meyrem'in isteğiyle Meyrem'in oturumunda yapıldı.
- **Testler:** `flutter test` → 217/217 geçti (yeni 11); `flutter analyze` → No issues found!; `supabase test db` → N/A. Bozulmuş kopya denemesi: hafta 3 (aralık dışı), boş başlık ve olmayan `source_ids` ile içerik testi kırmızı oldu; dosya geri yüklendi, yeşil.
- **Sorun / karar:** Karar notu: Kaynak `accessed_on` tarihleri content-strategy §7'deki kontrol tarihi (2026-10-17) olarak yazıldı; WHO sayfası doğrudan açılmamış, NHS kullanım koşulları okunmamıştı. BY6.2'de bağlantılar yeniden açılıp tarih güncellenecek.
- **Sıradaki:** BY2.1 (BY1.2 birleşince)

## 2026-10-26 · BY1.1 · feature/by1-baslangic-formu
- **Yapılan:** `pregnancy_validators.dart` (`lmpDateError`, `lmpDateWarning`, `doctorDueDateError`, `pregnancyDatesFormError`; gün hesabı `CalendarDate`) ve `onboarding_view.dart` (`OnboardingInput`, `OnboardingView`: ad alanı, SAT/TDT `SegmentedButton`, tarih seçici, uyarı kutusu, `Disclaimers.estimate`) yazıldı. ATDD: `atdd/BY1.1.md`. Meyrem'in isteğiyle Meyrem'in oturumunda yapıldı.
- **Testler:** `flutter test` → 244/244 geçti (yeni: 22 birim + 16 widget); `flutter analyze` → No issues found!; `dart format` → değişiklik yok; `supabase test db` → N/A (supabase/ değişmedi)
- **Sorun / karar:** Karar notu: Başlık "Hoş geldin, birlikte başlayalım" yalnızca `showNameField: true` iken gösterilir; `/profil/gebelik`'te başlığı ekran verir. Karar notu: TDT modunda eski SAT gönderilmez (`lmpDate: null`). Karar notu: seçicinin `initialDate` değeri aralığa sıkıştırılır.
- **Sıradaki:** BY1.2 (bağımsız, G1.1 main'de)

## 2026-10-19 · BY2.3 · docs/by2-esik-teyidi
- **Yapılan:** `docs/icerik/esik-teyidi.md` yazıldı: trimester sınırları ve beş ölçüm aralığı Sağlık Bakanlığı rehberiyle (PDF metni çıkarılıp tarandı) karşılaştırıldı. Rehber trimesterleri hafta numarasıyla tanımlamıyor, yalnızca izlem pencerelerini veriyor (ilk 14 hafta, 18–24, 24–28, 36–38); mevcut sınırlarla çelişki yok. Rehberdeki klinik değerlerin (140/90, 160/110, nabız 60/100, AKŞ 126, rastgele 200) hepsi mevcut giriş aralıklarının içinde.
- **Testler:** N/A (yalnızca belge; `lib/`, `test/`, `supabase/` değişmedi)
- **Sorun / karar:** Karar notu: Sınır ve aralıklarda değişiklik önerilmedi, bu yüzden issue açılmadı; G2.1/G3.1/BT3.1 etkilenmiyor. Açık nokta: 13+6/14+0/27+6/28+0 sınırlarını acog.org birincil kaynağından doğrulayamadım (ödeme duvarı), yalnızca ikincil sitelerden; NHS ve bazı kaynaklar 2. trimesteri 13. haftada başlatıyor. Karar notu: BY0.1 PR'ı henüz birleşmediği için bu dal `chore/busra-yasar-baslangic` üzerine açıldı; BY0.1 squash ile birleşince bu dal `origin/main` üzerine rebase edilmeli (günlük çakışması çıkabilir).
- **Sıradaki:** BY1.2 (G1.1 bekleniyor); G1.1 gelene kadar uygun iş yok

## 2026-10-18 · BY0.1 · chore/busra-yasar-baslangic
- **Yapılan:** Ortam kontrol edildi: Flutter 3.47.7 stable kurulu, `core.hooksPath = .github/hooks`, `.env.local.json` oluşturulmuş (commit'lenmedi), Android emülatörü (Pixel 7) hazır. `flutter pub get` sorunsuz.
- **Testler:** `dart format` → değişiklik yok; `flutter analyze` → No issues found!; `flutter test` → 1/1 geçti; `supabase test db` → N/A (supabase/ değişmedi)
- **Sorun / karar:** Karar notu: Kökteki izlenmeyen `supabase/` klasörü yalnızca Supabase CLI'nin yerel geçici dosyalarını (`.temp/`, `.branches/`, boş `snippets/`) içerdiği için bu PR'a eklenmedi; `supabase init` Büşra Tıraş'ın planında yapılacak.
- **Sıradaki:** BY1.2 (G1.1 bekleniyor); BY1.1 G1.1 ve GC1.2'yi bekliyor

---

## 2026-10-18 · — · —
- **Yapılan:** Plan oluşturuldu (2026-10-18): [plan.md](plan.md).
- **Testler:** —
- **Sorun / karar:** Yok
- **Sıradaki:** BY0.1
