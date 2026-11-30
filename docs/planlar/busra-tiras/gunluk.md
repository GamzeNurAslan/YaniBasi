# Büşra Tıraş — Günlük

En yeni girdi en üstte. Biçim:

```markdown
## YYYY-AA-GG · <ID> · <dal>
- **Yapılan:** …
- **Testler:** `flutter test` → N/N geçti; `supabase test db` → …
- **Sorun / karar:** … (yoksa "Yok")
- **Sıradaki:** <ID>
```

## 2026-11-30 · YT-S4 2. deneme · docs/yts4-sonuc
- **Yapılan:** #225 sonrası telefonda 2. deneme (Büşra Tıraş; release, `HEALTH_SOURCE=fake`, `HEALTH_FAKE_HR=130`, 60 atım/dk, 5 dk): 14 adımın hepsi oldu (anahtar açılınca uyarı, deneme açıkken gerçek uyarı yok, iptal, SMS açılması, soğuma "Son uyarı 18:59 · yeni uyarı en erken 19:29", kapat-aç sıfırlama). `docs/test-kayitlari/uyari.md` "Geçti" olarak dolduruldu, planda YT-S4 `[x]`, `devir-ve-kararlar §5`'e sonuç yazıldı. Sunum slayt 13 (HTML, PDF, PPTX, metin): "Telefonda sahte nabız verisiyle denendi."
- **Testler:** Yalnızca belge ve sunum; kod değişmedi (`flutter test` gerekmedi). PPTX slayt 13 PowerPoint ile PNG'ye aktarılıp kontrol edildi.
- **Sorun / karar:** Yok. Gerçek nabız sensörüyle deneme yapılmadı (cihazda sensör yok; karar `devir-ve-kararlar §5`).
- **Sıradaki:** Yok (YT görevleri bitti)

## 2026-11-30 · YT-S4 1. deneme ve düzeltme · fix/yts4-uyari-tetikleme
- **Yapılan:** Telefon denemesi (Büşra Tıraş; release, `HEALTH_SOURCE=fake`, `HEALTH_FAKE_HR=130`, 60 atım/dk, 5 dk): adım 1–3 geçti (mesajda 130 ve konum yok; deneme SMS açmadı), adım 4 kaldı (gerçek uyarı açılmadı), 5–13 yapılamadı. Bulunan hatalar düzeltildi: (1) anahtar açılınca kontrol kuralı `.future`'dan eski değerle okuyup "etkin değil" diyordu → güncel değer önce okunur, izleyici kontrolü bildirimden sonra (`scheduleMicrotask`) başlatır; (2) uyarı ekranı (deneme dahil) açıkken kontrol tetikleyip soğumayı başlatıyor ve ikinci ekran açıyordu → `openAlertScreensProvider`, ekran açıkken `AlertDecision.screenOpen`, soğuma yazılmaz; (3) soğuma görünmüyordu → ayar ekranında "Son uyarı … · yeni uyarı en erken …", anahtar kapalıdan açığa alınınca soğuma sıfırlanır. Deneme kaydı (`docs/test-kayitlari/uyari.md`) 1. deneme sonuçları ve 2. deneme adımlarıyla güncellendi.
- **Testler:** Yeni `yts4_bulgu_test.dart` (7): telefondaki değerlerle canlı nabız tetikler; deneme ekranı soğuma başlatmaz; ekran açıkken kontrol yok, kapanınca tetikler; anahtar açılınca uyarı açılır; dönüşte kontrol çalışır; kapat-aç soğumayı sıfırlar; soğuma metni. Uyarı testleri 35/35; tam test PR açıklamasında.
- **Sorun / karar:** Karar notu: anahtar kapalıdan açığa alınınca 30 dk soğuma sıfırlanır (kullanıcının bilerek yaptığı işlem; telefonda denemeyi de 30 dk beklemeden mümkün kılar). Karar notu: uyarı ekranı açıkken (deneme dahil) değerlendirme yapılmaz. Hata 2'nin telefondaki zamanlaması kayıtla kanıtlanamadı; kod bu davranışa izin veriyordu ve gözlemle uyuşuyor; hata 1 testte yeniden üretildi.
- **Sıradaki:** YT-S4 2. deneme (telefonda)

## 2026-11-30 · YT.F2 · feature/yt-f2-sorular
- **Yapılan:** YT.K, YT.F1 planda `[x] (#222)`. YT.F2: randevu detayındaki soru listesi PNG 18'e göre: kesikli kenarlıklı ekleme alanı ("Yeni bir soru yaz" ipucu, küçük "Ekle"), sorular tek kartta ayırıcılı kompakt satırlar (onay kutusu + "Soruldu", soru metni, sürükleme tutamacı; altında cevap notu, düzenle, sil), "Soruldu olarak işaretlediğinde…" notu; liste sayfayla birlikte kayar (sabit yükseklik ve iç kaydırma kaldırıldı). `fark-listesi.md` 18 "Düzeltildi".
- **Testler:** Randevu testleri 69/69; yeni: "yeni görünüm" (ipucu ve not, iç kaydırma yok, salt okunurda yok). Test güncellemesi: soru görünümü testinin ortamı `SingleChildScrollView` içine alındı (görünüm artık kendi kaydırmaz; detay sayfasındaki gerçek kullanım). Tam test PR açıklamasında. Görsel: PNG 18 ile 360 dp'de.
- **Sorun / karar:** Karar notu: düzenle/sil ikonları PNG'de yok; davranış ve ipuçları değişmesin diye satırın altına alındı (metin dar kalmasın). Karar notu: YT.F2 plan işareti bu PR'da (son görev; ayrı işaret PR'ı açılmadı).
- **Sıradaki:** YT-S4 (telefonda)

## 2026-11-30 · YT.K, YT.F1, YT-S4 hazırlığı · feature/yt-grup8
- **Yapılan:** Grup 7 (#221) plan işaretleri ve `devir-ve-kararlar §5` karar notları. YT.K: 42 ekranın fark listesi `docs/ui/yeni-tasarim/fark-listesi.md` (360 dp test çizimleri; karşılaştırılamayanlar nedeniyle yazılı), `tasarim-kurallari.md` "Son hâl" bölümü, plan'a YT.F1 (yapıldı) ve YT.F2 (açık: randevu detayı soru listesi). YT.F1: tehlike işaretleri kartında 112 beyaz düğme, yakın kişi çerçeveli, liste satırları ayırıcılı. YT-S4: telefonda nabız verisi oluşturulamadığı için sahte kaynağa `HEALTH_FAKE_HR` eklendi (yalnızca tanım verilince son 15 dk'ya dakikada bir nabız; varsayılan kapalı) ve `docs/test-kayitlari/uyari.md` PowerShell adımlarıyla yeniden yazıldı.
- **Testler:** `/verify` kapıları: format (commit'lenen dosyalarda 0 değişiklik), analyze temiz, `flutter test -j 12` → 1022/1022, gizli bilgi taraması (yalnızca rol adları, anahtar yok), log ve kod kalıbı taraması (yeni bulgu yok), tasarım yasakları temiz, `supabase/` değişmedi (N/A). Yeni: canlı nabız tetikler / kapalıyken tetiklemez, canlı seri aktarım listesinde görünmez.
- **Sorun / karar:** Karar notu: YT-S4 gerçek nabız verisi yerine sahte kaynakla denenecek (cihazda nabız sensörü yok, Samsung Health'e nabız elle girilemiyor; Büşra Tıraş, 2026-11-30); `devir-ve-kararlar §5`'e yazıldı. Karar notu: YT.K karşılaştırması emülatör olmadan test ortamında yapıldı; 01, 03, 04, 07, 08, 28, 35 karşılaştırılmadı (başkasının görevi ya da cihaz gerekir), listede yazılı. YT.F2 açık bırakıldı (davranış değişmeden yeniden çizim; ayrı PR). Gamze'ye yeni APK için haber verilecek (G7.3).
- **Sıradaki:** YT-S4 (telefonda, sabah), YT.F2

## 2026-11-30 · YT-S1, YT-S2, YT-S3 · feature/yt-grup7
- **Yapılan:** Grup 6 (#220) plan işaretleri ve `devir-ve-kararlar §5` karar notları (YT12, YT-S0). YT-S1: `HeartRateAlertRule` (yerel, boş başlar, doğrulama), sabit mesaj, ayar ekranı `/profil/baglantilar/uyari` (PNG 41), "Bağlı kaynaklar"da "Yakınına haber ver" satırı. YT-S2: `evaluateHeartRateAlert` (saf; ≥3 örnek, hepsi `>` sınır, %80 kapsam, 30 dk soğuma). YT-S3: `HeartRateAlertChecker` (izin istemez; yalnızca son tetikleme anı yerelde), `HeartRateAlertWatcher` (yalnızca ön planda ve kural etkinken 5 dk), "Kayıtları oku" sonrası kontrol, `/uyari` tam ekran (PNG 42; 60 sn, iptal, şimdi yaz, 112, deneme kipi), SMS uygulaması mesaj yazılı açılır (gönderen kullanıcı), `AndroidManifest` `<queries>` sms/smsto. ATDD `YT-S1-S3.md` (tehdit modeli dahil). YT-S4 için deneme kaydı şablonu `docs/test-kayitlari/uyari.md`.
- **Testler:** `heart_rate_alert_test.dart` (14: sözleşme tablosu, doğrulama sınırları, JSON, mesaj), `alert_flow_test.dart` (12: geri sayım, iptal, deneme, SMS adresi, açılamazsa, sahte kaynakla tetikleme, kural kapalıyken okuma yok, arka planda kontrol yok, ayar ekranı), "uyarı satırı". Tam test grup sonunda (PR açıklamasında). Görsel: PNG 41, 42 ile 360 dp'de.
- **Sorun / karar:** Karar notu: SMS adresi `encodeComponent` ile (plandaki `queryParameters` boşluğu `+` yapar). Karar notu: kilit ekranında tam ekran açılış yok (`USE_FULL_SCREEN_INTENT` yeni izin). Karar notu: mesaj ve düğmelerde Türkçe ek yok ("Şimdi yaz: Mehmet", "(Yanıbaşı, Ayşe)"). Karar notu: izleyici `MaterialApp.router` `builder`'ında; uyarıyı `pendingAlertProvider` üzerinden açar (aktarım sonrası kontrol bağlamsız çalışır). Karar notu: "Deneme uyarısı" ve anahtar yalnızca iki değer geçerli ve kişi varken etkin. YT-S4 cihaz denemesi Büşra Tıraş'ta (gerçek kişiye mesaj yok). Karar notları birleşmeden sonra `devir-ve-kararlar §5`'e taşınacak.
- **Sıradaki:** YT-S4 (cihaz), YT.K

## 2026-11-30 · YT12, YT-S0 · feature/yt-grup6
- **Yapılan:** Grup 5 (#219) plan işaretleri ve `devir-ve-kararlar §5` karar notları (YT10, YT11). YT12: `HealthConnectDataSource.grantedTypes()` (izin istemez; gerçek ve sahte kaynak), "Son okuma" yerel (`connected_sources_providers.dart`), "Bağlı kaynaklar" ekranı (`/profil/baglantilar`, durum rozeti, dört izin çipi, Şimdi oku, İzinler, yazanlar listesi, notlar), aktarım ekranında yön çizimi ve "Tümünü seç", profilde "Bağlı kaynaklar"; test yardımcısında günlük zamanlayıcı sahtesi. YT-S0: ADR-007 "Uyarı" bölümü (seçenek A), `mvp-scope.md` satırı, `content-strategy.md §5` istisnası ve tablo satırı, Q18'den bağlantı. ATDD `YT12.md`.
- **Testler:** `connected_sources_test.dart` (5), `health_import_route_test.dart` (+2: son okuma, tümünü seç), `profile_view_test.dart` (+1). Tam test grup sonunda (PR açıklamasında). Görsel: PNG 40 ile 360 dp'de.
- **Sorun / karar:** Karar notu: `grantedTypes()` veri katmanı değişikliği önce soruldu, Büşra Tıraş onayladı (2026-11-30). Karar notu: nabızda anlık ya da dinlenme izninden biri "izin var" sayılır; tansiyonda iki değerin izni birlikte gerekir. Karar notu: "Yakınına haber ver" satırı plan gereği YT-S2 ile eklenecek; YT-S1…S3 sonraki grupta (YT-S1 bu rotaya bağlı). Karar notu: Q18 zaten YT-S kararını içerdiği için yeni soru numarası açılmadı; YT-S0 belgeleri Q18'den bağlandı. Karar notları birleşmeden sonra `devir-ve-kararlar §5`'e taşınacak.
- **Sıradaki:** YT-S1

## 2026-11-30 · YT10, YT11 · feature/yt-grup5
- **Yapılan:** Grup 4 (#218) plan işaretleri ve `devir-ve-kararlar §5` karar notları (YT6.1 şerit, YT6.2, YT6.3). YT10: `DailyReminderSettings`, `waterReminderTimes`, `VitaminLog` (saf, `tools/domain/daily_reminders.dart`); `DailyReminderScheduler` + `PluginDailyNotificationPort` (kanal `daily_reminders`, kimlik 900000–900099, `DateTimeComponents.time`); `core/notifications/notification_ids.dart`; randevu senkronu artık yalnızca aralık dışı bildirimleri iptal ediyor ve randevu kimliği aralığa düşerse kaydırılıyor; su ekranında anahtar + "Hatırlat / Sonraki", vitamin kartı (Bugün aldım, 7 gün şeridi), sessiz saatler; oturum açılınca kurulum (`dailyReminderSyncProvider`); profilde "Hatırlatıcılar"; `security-and-privacy §6.5`'e günlük hatırlatma metinleri. YT11: `AppCard`/`IconBadge` `color` parametresi kaldırıldı, 360×640 + 1,3 taşma taraması (`yt11_tasma_test.dart`), `architecture.md` ağacı. ATDD `YT10.md` (tehdit modeli dahil), `YT11.md`.
- **Testler:** `daily_reminders_test.dart` (saat listesi, sessiz saat sınırları, JSON geri uyumu, kimlik aralığı, sahte port ile kurulum/iptal), `daily_reminders_view_test.dart`, `yt11_tasma_test.dart`. Tam test grup sonunda (PR açıklamasında). Görsel: PNG 34 ile 360 dp'de. **Elle bekleyen:** telefonda/emülatörde bildirim denemesi (saati 2 dk sonraya kur) — bu ortamda emülatör yok.
- **Sorun / karar:** Karar notu: randevu `rescheduleAll` eskiden `cancelAll()` çağırıyordu; günlük hatırlatmaları silerdi. Artık bekleyen bildirimlerden yalnızca günlük aralık dışındakiler iptal ediliyor (veri katmanı; YT10 plan izni). Çıkışta `cancelAll` aynen duruyor (kullanıcı değişince hepsi silinir). Karar notu: zamanlayıcı ince bir arayüzle (`DailyNotificationPort`) yazıldı; testler eklentiyi değil bu arayüzün sahtesini kullanıyor. Karar notu: rota `/araclar/su` kaldı (router yalnızca YT3/YT12/YT-S'de değişir); başlık "Su takibi" koddan. Karar notu: kesin alarm izni istenmez (yeni izin yok); bildirim yaklaşık zamanda gelir. Karar notu (YT11): `yt2_components_test` içindeki eski `color` testi plan gereği kaldırıldı. `security-and-privacy.md` Meyrem'in belgesi: PR'da Meyrem'e haber verilmeli. YT10/YT11 karar notları birleşmeden sonra `devir-ve-kararlar §5`'e taşınacak.
- **Sıradaki:** YT12

## 2026-11-29 · YT6.1 (tekme şeridi), YT6.2, YT6.3 · feature/yt-grup4
- **Yapılan:** Grup 3 (#217) plan işaretleri ve `devir-ve-kararlar §5` karar notları (YT8, YT9) eklendi. YT6.1: tekme saatleri `KickCounterState.kicks` (yalnızca telefonda), süre kartında zaman şeridi + "Son tekme … önce". YT6.2: doğum planı (ten kart, "Tercihlerin", "Doktor raporuna ekle"), su kartı (büyük serif sayı, bardak simgeleri), rutin (bal kart + ilerleme), isimler (Favoriler / Diğer adaylar, yıldız), acil kişi (yakınlık çipleri, ikonlu alanlar, "Böyle görünecek" önizlemesi; `EmergencyContact.relation`, `callLabel`). YT6.3: `ReportOptions.includeBirthPlan`, rapor seçeneklerinde "Doğum planı · N tercih", önizleme ve PDF'te "Doğum planı" bölümü (`reportBirthPlanLines`), `BirthPlan.includeInReport` varsayılanı. ATDD `YT6.1.md` (grup 4), `YT6.2.md`, `YT6.3.md`.
- **Testler:** İlgili testler yeşil; yeni: tekme saatleri (eski kayıt saatsiz açılır, gidip gelme, bozuk/başka gün, geri al), zaman şeridi, acil kişi yakınlığı (eski/yeni/boş/bilinmeyen JSON, etiket), yakınlık seçimi, `report_birth_plan_test.dart`, rapor doğum planı anahtarı (yok/pasif/varsayılan), doğum planı rapor anahtarı. Tam test grup sonunda (PR açıklamasında). Görsel: PNG 31, 33, 34, 36, 38 ile 360 dp'de.
- **Sorun / karar:** Karar notu: tekme zaman şeridi onaylandı (Büşra Tıraş, 2026-11-29), `devir-ve-kararlar §5`'e yazıldı; eski kayıtta saat listesi boş başlar, en çok 200 saat tutulur. Karar notu: acil kişi düğmesinde Türkçe ek yazılmadı (kod "kişisini ara" kullanıyor; plan "ek çözülmüyorsa ek yazma"); yakınlık " · eşim" olarak eklenir, "Diğer" eklenmez; gizlilik notu koddaki metin. Karar notu: "Rehberden seç" yok (paket gerekir); doğum planında "PDF olarak önizle" düğmesi yok (rapor ekranı aynı işi yapıyor). Karar notu: su kartında "Bir bardak geri al" metinli kaldı (testler ve erişilebilirlik); bardaklar hedef kadar, tek satıra sığacak boyutta. Karar notu: doğum planı rapor verisi `ReportData.birthPlan` (soru, seçenek) olarak taşınır; rapor alanı tools domain'ine yalnızca sağlayıcıda bağlanır. YT6.2/YT6.3 karar notları birleşmeden sonra `devir-ve-kararlar §5`'e taşınacak.
- **Sıradaki:** YT10

## 2026-11-29 · YT8, YT9 · feature/yt-grup3
- **Yapılan:** Grup 2 (#216) plan işaretleri ve `devir-ve-kararlar §5` satırlarına PR numarası eklendi. YT8 (17, 18, 19, 26): randevu listesinde başlık ("KASIM – ARALIK" + "Randevular"), iki haftalık mini takvim (`appointment_mini_calendar.dart`), "Yaklaşan N / Geçmiş N" bölümlü kontrol, en yakın randevu gök kartta ("4 gün sonra", "N soru hazır ›"), "Son geçenler"; yeni durum rozeti (ikon + kelime); detayda cümle gibi tarih, "4 gün sonra · 25. hafta", bilgi listesi, "N / M soruldu", Notlar kartı, alt çubukta "Tamamlandı olarak işaretle"; Düzenle/İptal et/Sil AppBar'da (`AppointmentDetailActions`); formda hazır başlık çipleri, yan yana tarih/saat, hatırlatma çipleri + "Bildirim: …" satırı, alt çubukta "Kaydet". YT9 (20–25): profil kimlik satırı + maskeli e-posta (`profile/domain/mask_email.dart`), gebelik özeti kartı, gruplu listeler; gebelik bilgilerinde sonlandırma bölümü kaydırılan alanda (`OnboardingView.footer`); sonlandırma alt sayfa; rıza geri alma düğmeleri alt alta; rapor seçenekleri "Doktoruna götür" + dönem yardım metni + kartlar + alt çubuk; önizleme kum zeminde beyaz kâğıt. ATDD `atdd/YT8.md`, `atdd/YT9.md`.
- **Testler:** İlgili testler yeşil; yeni: YT8 grubu (göreli gün, mini takvim, soru sayısı, Geçmiş sekmesi, rozet), form (bildirim zamanı sabit saatle, hazır başlık), `mask_email_test.dart`, sonlandırma alt sayfası, rıza düğme sırası, rapor dönem metni. Tam test grup sonunda (PR açıklamasında). Görsel: PNG 17–20, 24 ile 360 dp'de karşılaştırıldı.
- **Sorun / karar:** Karar notu: koddaki metinler korundu ("İptal edildi", "Kaydet", "Rapor oluştur", "Gebelik takibini sonlandır", "Son 30 gün / Gebelik başından beri"); PNG'deki farklı metinler kullanılmadı. Karar notu: detaydaki soru listesi mevcut düzende (iç kaydırmalı, satırlar büyük); kesikli "Yeni bir soru yaz" alanı yapılmadı, YT11 cilasına. Karar notu: "Son geçenler" en çok 3 kayıt; "N soru hazır" yalnızca en yakın randevu için ve sorulmamış sorular sayılır. Karar notu: önizlemede "İndir" yok (indirme mekanizması yok; yeni paket/izin gerekir), ölçüm türü yanında "N kayıt" yok (veri kolay gelmiyor), "Doğum planı" anahtarı YT6.3'te. Karar notu: gebelik bilgilerinde "Takibi sonlandır" başlığı yazılmadı (alt sayfadaki "Takibi sonlandır" düğmesiyle karışır); açıklama + düğme var. Karar notu: profilde Hatırlatıcılar/Bağlı kaynaklar/Kaynaklar/Hakkında satırları yok (ekranları henüz yok). Test güncellemeleri ATDD dosyalarında listelendi (sayılı bölüm başlıkları, menüdeki eylemler, maskeli e-posta). Bu notlar birleşmeden sonra `devir-ve-kararlar §5`'e taşınacak.
- **Sıradaki:** YT6.2

## 2026-11-29 · YT5.F1, YT6.1, YT7 (kalanlar) · feature/yt-grup2
- **Yapılan:** Kararlar onaylandı (Q18, §3 → Öneri). YT5.F1: hafta detayında kullanıcının haftası kil nokta (`WeekDetailScreen` → `currentWeek`); takvim (10) özet kartı (hafta + gün, ilerleme, başlangıç, tahmini doğum), açıklama satırı, trimester aralıkları, yaklaşan randevunun haftasında kil nokta, "Sırada" listesi; çantada kalıcı olmayan "Yalnızca eksikleri göster"; Android açılış rengi `#2F5D50`. YT6.1: nefes ekranı açıkken ekran kararmaz (`MainActivity` yöntem kanalı, `lib/core/platform/screen_awake.dart`). YT7: "Ölçüm ekle" listede seçili türü `?tur=` ile forma taşır; değer alanları yeni `BigValueField` (Fraunces 48). ATDD grup 2 bölümleri YT5.F1/YT6.1/YT7'ye eklendi.
- **Testler:** İlgili testler yeşil (takvim, çanta, ölçüm, hafta detayı; yeni testler eklendi). `flutter build apk --debug` → derlendi (Kotlin + açılış kaynakları). Tam test: grup sonunda (PR açıklamasında). Görsel: PNG 10 ve 14 ile 360 dp'de karşılaştırıldı.
- **Sorun / karar:** Karar notları `devir-ve-kararlar.md §5`'te (geçmiş randevu noktası yok, 40. hafta düz kenar, kanal yöntemi, `?tur` düşüşü). Tekme zaman şeridi veri katmanı (`KickCounterState`) değişikliği ister; talimat gereği önce soruldu, yapılmadı.
- **Sıradaki:** YT8

## 2026-11-29 · YT7 · feature/yt7-takip
- **Yapılan:** Takip (13, 15): ortak `TrackingHeader` (hafta + "Takip", rapor kısayolu, Health Connect aktarımı, "Ölçümler / Belirti günlüğü" bölümlü kontrol); AppBar yok; yükleniyor/hata durumunda başlık yerinde (27). Ölçümler: yatay çipler, gün grupları ("Bugün", "Dün · 28 Kasım", tarih; `day_label.dart`), tür ikonu + tür adı + saat + değer, geniş FAB. Belirtiler: "Son 7 gün" şeridi, gün grupları, `SeverityBars`, kum zeminli not. Ölçüm formu (14): dört kare tür kutusu, yan yana tansiyon, aralık yardım metni, yan yana tarih/saat, `BottomActionBar('Kaydet')`. Belirti formu (16): beş kare şiddet seçici, şiddet ≥ 4'te uyarı kutusu + "Tehlike işaretlerine bak ›" (router `context.go('/ana-sayfa/tehlike-isaretleri')`), `BottomActionBar`. Router: `MeasurementListScreen.onOpenReport`, `SymptomsScreen.onOpenMeasurements/onOpenReport`, `SymptomFormScreen.onOpenDangerSigns`. ATDD `docs/planlar/yeni-tasarim/atdd/YT7.md`.
- **Testler:** İlgili testler → 70/70 (yeni: `symptom_form_severity_test.dart`, gün grupları testi). Görsel: PNG 13–16 ile 360 dp'de karşılaştırıldı.
- **Sorun / karar:** Karar notu: plan "şiddet ≥ 4'te uyarı" diyor, BY3.2 AC-2 "uyarı metni her durumda görünür" diyor; ikisi birlikte: ≤ 3'te metin altta `DisclaimerText`, ≥ 4'te aynı metin ten rengi kutuda + bağlantı. Karar notu: ölçüm satırında değer başlığın altında (uzun değerler 360 dp / 1,3'te sağa sığmıyor); değer metni mevcut biçimiyle tek parça (testler ve ekran okuyucu). Hizalı rakam (tabular) virgülü "64 , 2" diye açtığı için değerde kullanılmadı. Boş listede FAB yalnızca ikon (boş durum düğmesiyle aynı yazı iki kez çıkmasın). Test güncellemesi: tür çipine `find.widgetWithText(ChoiceChip, 'Tansiyon')` (satırlarda da tür adı var). Atlananlar: tür ön seçimi (§3.3-1 onay bekliyor), büyük serif değer alanı (`AppTextField` stil almıyor; ortak bileşen ayrı PR), "Ne zaman?" çipleri, grafik başlığındaki büyük son değer. `router.dart` yeni tasarım planında YT3/YT12/YT-S'ye ayrılmış; burada yalnızca mevcut ekranlara geri çağırma eklendi.
- **Sıradaki:** YT8

## 2026-11-29 · YT6.1 · feature/yt6-araclar-1
- **Yapılan:** Araçlar (29): AppBar yerine hafta etiketi + "Araçlar"; koyu acil kartı (`ToolsEmergencyCard`: "112'yi ara" + "<Ad> kişisini ara" ya da "Yakınını ekle"); gruplar "Doğuma yaklaşırken / Hazırlık / Her gün / Kendin için / Bilgi"; bütün araçlar ve geçici girişler (çanta, rapor, tehlike işaretleri) duruyor. Kasılma (30): üç istatistik, `BigCircleButton`, "Kasılmalar" listesi (süren kil nokta). Tekme (31): 128 punto sayı (ölçek 1,15'te sınırlı), süre kartı, 168'lik düğme, soluk "Sıfırla". Nefes (32): çam zemin, açık durum çubuğu, kesikli halka içinde ten daire (0,56–1,0), geri sayım, 4:4:6 çubuklar. Metinler ve `Key`'ler korundu. ATDD `docs/planlar/yeni-tasarim/atdd/YT6.1.md`.
- **Testler:** `test/widget/tools`, `test/unit/tools`, `test/widget/content/yt52_icerik_test.dart`, `app_smoke_test.dart` → yeşil (tam test grup sonunda). Görsel: 360 dp'de test ortamında çizilip PNG 29–32 ile karşılaştırıldı; acil karttaki yakın düğmesinin metni beyaz zeminde görünmüyordu (temada ikincil düğme zemini beyaz), saydam yapıldı.
- **Sorun / karar:** Karar notu: tekme zaman şeridi çizilmedi (model tekme zamanlarını tutmuyor; plan "model değiştirme" diyor). Karar notu: kasılmada "Sıfırla" AppBar yerine liste altında ikincil düğme (durum görünümde). Karar notu: çanta satırında ilerleme ve doğum planında "N tercih" yok (liste veri okumuyor). Uzun yakın adı ("Mehmet kişisini ara") düğmede kesiliyor; metin koddan geldiği için kısaltılmadı, ipucunda tam.
- **Sıradaki:** YT7

## 2026-11-29 · YT5.F1 · feature/yt5-f1-eksikler
- **Yapılan:** Yeni tasarım işleri Meyrem'den devralındı (2026-11-29). Çanta (PNG 11): kategoriler `AppSegmented` ile, her biri kendi sayacıyla ("Senin için 9/14"); altta yalnızca seçili kategorinin maddeleri tek beyaz kartta, aralarında çizgi. Üst kart ve metinler aynı. ATDD `docs/planlar/yeni-tasarim/atdd/YT5.F1.md`.
- **Testler:** `test/widget/checklist`, `test/widget/content` → 51/51 (yalnızca ilgili dosyalar; tam test birkaç görev sonra tek sefer).
- **Sorun / karar:** Atlanan adımlar (devir-ve-kararlar §3.3 onay bekliyor): hafta çipinde kil nokta (§3.3-4), takvim özet kartı ve randevu noktası (§3.3-5), "yalnızca eksikleri göster" (§3.3-2), Android açılış rengi (§3.3-6). Karar notu: tek kategoride de bölümlü kontrol gösteriliyor (kategori adı görünsün; gerçek veride üç kategori var). Test güncellemesi: kategori adları artık sayaçla birlikte ("Belgeler 1/1"); başka kategorideki maddeye dokunmadan önce o kategori seçiliyor. Görsel karşılaştırma emülatörde yapılmadı.
- **Sıradaki:** YT6.1

## 2026-11-29 · BT7.R (anlatıcı) · docs/bt7-hafta-raporu
- **Yapılan:** Sunumu baştan sona Büşra Tıraş anlatıyor ve bu son hafta ekibi o yönetiyor. Slayt 2 konuşmacı notu: kendi işleri birinci şahıs ("Ben randevu ve hastane çantası kayıtlarını kurdum … Bu son haftada ekip yönetimini ben devraldım."), Meyrem üçüncü şahıs ("Meyrem … sorumluydu; önceki haftalarda projeyi de o yönetti."). Slayt 2'de koyu (öne çıkan) kart Meyrem'den Büşra Tıraş'a geçti: HTML'de `me` sınıfı, PPTX'te iki kartın altı şeklinin renkleri karşılıklı değişti, `pptx-uret.js` `me = i === 1`. PPTX dipnotu "Toplam 58 iş" → 65 (önceki rakam güncellemesinde atlanmıştı). Metin, HTML kaynağı, PPTX slayt ve notu güncellendi; HTML yeniden derlendi, PDF güncel HTML'den yeniden basıldı (14 sayfa); slayt 2 ekran görüntüsüyle kontrol edildi. Güncel `main` (#213, BT7.HK) birleştirildi.
- **Testler:** `main` (`60e1c15`) birleştirildikten sonra tek sefer: `dart format` 0 değişiklik, `flutter analyze` temiz, `flutter test -j 12` → 916/916. Sonrasında yalnızca sunum dosyaları ve günlük değişti.
- **Sorun / karar:** Karar notu (Büşra Tıraş): koyu kart sunan ve son hafta ekibi yöneten kişide; Meyrem'in görev etiketi "Güvenlik, proje yönetimi" önceki haftalar için kaldı. Diğer slayt notları zaten "biz" diliyle. Not: istenen düzeltmenin ilk metni bana ulaşmadı; kapsam Büşra Tıraş'la soru-cevapla belirlendi (önce yalnızca not seçildi, sonra koyu kart da istendi).
- **Sıradaki:** Meyrem'e sunum düzeltmelerini bildir; hafta raporu

## 2026-11-29 · BT7.R · docs/bt7-hafta-raporu
- **Yapılan:** Final sunumu güncellendi (`docs/sunum/final/`). Health Connect: slayt 2 (görev listesi ve not), 9 (başlık, adımlar, telefon görseli dört tür, dipnot, konuşmacı notu), 13 ("Health Connect: bağlı kaynaklar"); metin ve ilk PDF Büşra Tıraş'ın, HTML/PPTX aynı metne getirildi. Yanlış bilgi kaldırıldı: "Aktarılan kayıtta 'Health Connect'ten aktarıldı' yazar". Rakamlar (29 Kasım, `main` `c468fed`): 200 → 205 birleşmiş PR (`gh pr list --state merged`), 818 → 916 otomatik test, 224 → 245 güvenlik testi (slayt 3 ve 11); slayt 2 Büşra Tıraş 12 → 18 (H0–H5), Meyrem 17 → 18 (M7.12 dahil), toplam 58 → 65; sayım yöntemi slayttaki gibi: işi kim yaptıysa, K işleri hariç (GC7.1 Büşra Yaşar'da). "67/67" güncel: `test-matrisi.md` R1–R16 dolu kare 67, H1'in testleri yeni R senaryosu değil.
- **Nasıl üretildi:** HTML `kaynak/derle.sh`. PPTX: bu bilgisayarda Node.js yok, `pptx-uret.js` çalıştırılamadı; metinler PPTX içindeki XML'de doğrudan değiştirildi (her eski metin tam bir kez bulunarak, şekiller aynı). `pptx-uret.js` de aynı metin ve rakamlarla güncellendi, Node ile yeniden üretilince aynı sonuç çıkar. Telefon görseli PPTX'teki yedi öğelik yapıda tutuldu (başlık, tür satırı, üç kart, düğme, not); HTML de buna uyduruldu. PDF: güncel HTML'den Edge headless "print to PDF" (14 sayfa); slayt 2, 3, 9, 11, 13 ekran görüntüsüyle kontrol edildi.
- **Testler:** Push öncesi tek sefer (`main` `c468fed` dalın içinde): `dart format` 0 değişiklik, `flutter analyze` temiz, `flutter test -j 12` → 916/916. Kod değişmedi; yalnızca sunum dosyaları, plan ve günlük.
- **Sorun / karar:** Karar notu: Meyrem'in sayısı 18 (M7.12 sayıldı), toplam 65 (Büşra Tıraş kararı). Slayt 3 PR sayısı 205; HK birleşince 206 olacak ama şimdiden yazılmadı. Not: BT7.HK commit'i yanlışlıkla yerel `main`'e düşmüştü (push edilmeden); `chore/bt7hk-kontrol`'e taşındı, yerel `main` `origin/main`'e döndü. Bu dal HK'nin üstünde.
- **Sıradaki:** Meyrem'e sunum düzeltmelerini bildir; hafta raporu

## 2026-11-29 · BT7.HK · chore/bt7hk-kontrol
- **Yapılan:** `main` (`c468fed`, #212) üzerinde `/verify`. BT7.H4 ve BT7.H5 `[x]` (#212). Bulut: `supabase migration list --linked` 17/17, `20261128120000` yerelde ve bulutta (Büşra Tıraş çalıştırdı).
- **Testler:** `flutter pub get`; `dart format --set-exit-if-changed lib test integration_test` 0 değişiklik; `flutter analyze` temiz; `flutter test -j 12` → 916/916; `supabase db reset` + `supabase test db` → 245/245. Gizli bilgi taraması temiz (eşleşmeler yalnızca `service_role` rol adı geçen yorumlar ve test yardımcıları; gitleaks kurulu değil), log kuralı temiz (tek `log(` hata türü + SQL kodu), kod kalıpları ve tasarım yasakları temiz.
- **Sorun / karar:** "İlgili belgeler güncel" ölçütü açık: bu görevin kendi belgeleri güncel; kullanıcı rehberi (Büşra Yaşar), mimari (Gamze) ve güvenlik raporu (Meyrem) başkalarının dosyası, sahiplerine haber verilecek. BT7.H3'ün "gizlilik bağlantısı telefonda" ölçütü açık (denenmedi). Yeni APK ve sürüm kararı Gamze'de (v1.0.0 Health Connect'siz).
- **Sıradaki:** belge sahiplerine haber; BT7.R

## 2026-11-29 · BT7.H5 · feature/bt7-health-connect
- **Yapılan:** Gerçek telefon denemesi (Büşra Tıraş): Samsung SM-A245F, Android 16, release derleme, yerel Supabase (`adb reverse`), gerçek Health Connect kaynağı. Samsung Health'e uydurma kilo (67,3 kg) → okuma izni → listede 67,3 kg / Samsung Health ("Prototip" notu yok) → eklendi → ölçüm listesinde → tekrar okumada "Zaten eklendi" → izin geri alınınca izin ekranı ve ret mesajı, çökme yok. `FlutterFragmentActivity` sonrası bildirim, rapor paylaşımı ve 112 arama ekranı çalıştı. Kayıt: `docs/test-kayitlari/health-connect.md`.
- **Testler:** Yalnızca belge değişti; push öncesi doğrulama aşağıda (PR yorumu).
- **Sorun / karar:** Karar notu: tansiyon, kan şekeri ve nabız telefonda denenemedi; Samsung Health bu cihazda yalnızca kilo ve boy için elle girişe izin veriyor (cihazda nabız sensörü de yok). Bu üç tür otomatik testlerle ve `health` 13.3.2 kaynak koduyla doğrulandı; ölçüt `[-]`, sunumda sınır olarak söylenecek. Karar notu: H5 kaydı plandaki `test/bt7-health-connect-cihaz` dalı yerine H4'ün dalında (aynı PR), yalnızca belge. Bilinen konu: derlemede `health` için KGP uyarısı; derlemeyi etkilemedi. Açık: Health Connect izin ekranındaki gizlilik bağlantısı (BT7.H3) denenmedi. Not: bilgisayarın IP'si değiştiği için `.env.telefon.json` yerine `.env.local.json` + `adb reverse` kullanıldı.
- **Sıradaki:** H4/H5 PR'ı; BT7.HK; BT7.R

## 2026-11-29 · BT7.H4 · feature/bt7-health-connect
- **Yapılan:** Health Connect aktarımı dört türe genişletildi ve ekran doğrudan yeni tasarımla (YT12 "Aktarım (37)") kuruldu. `domain/health_point.dart`, `health_reading.dart`, `health_import.dart` (saf eşleme: tansiyon kayıt kimliğiyle, kan şekeri mg/dL tam sayı, nabız dinlenme + tek örnekli, aralıklar `MeasurementLimits`), `data/` dört türü okuyor (`health` 13.3.2 kodunda doğrulandı: tansiyon iki noktaya bölünüyor, nabız her örneği ayrı nokta yapıyor, eşitlik zaman ve değeri de karşılaştırdığı için örnekler korunuyor), `MeasurementRepository.importedExternalIds` ("Zaten eklendi" için yalnızca kimlik okur), `HealthImportController`/`View`/`Screen` (`AppCard`, `ValueText`, `FilterChip`, `ChoiceChip`, `BottomActionBar`, `EmptyState`, `DisclaimerText`, `InfoBanner`). Rota `/takip/kilo-aktar` → `/takip/aktar`; `measurement_list_screen.dart`'ta yalnızca düğme ipucu ve yorum. Manifeste dört okuma izni. Eski yalnızca-kilo dosyaları ve testleri silindi. `docs/prototip-health-connect.md` yeniden yazıldı, `security-and-privacy.md` §9.2.
- **Testler:** Yeni: `health_import_test.dart`, `health_import_controller_test.dart`, `health_permissions_test.dart`, `health_import_route_test.dart` (360 dp, 1.3). `origin/main` (#211) birleştirildikten sonra tek sefer: `dart format` 0 değişiklik, `flutter analyze` temiz, `flutter test -j 12` → 916/916, `flutter build apk --debug` başarılı. `supabase/` değişmedi. Tasarım ve log taraması temiz. Dal squash sonrası tek commit olarak `main`in üstüne kuruldu (eski hâli yerelde `backup/bt7-h4-oncesi-squash`).
- **Sorun / karar:** Karar notu: varsayılan kaynak gerçek Health Connect; uydurma kaynak `HEALTH_SOURCE=fake` (plan BT7.H4). Karar notu: izinlerin bir kısmı verilirse "izin verilmedi" sayılır (hepsi birlikte istenir). Karar notu: aktarılan kayda not yazılmıyor (prototipte "Health Connect'ten aktarıldı" notu vardı); kaynak artık `source` kolonunda. Karar notu: `pageBack()` Türkçe arayüzde geri tuşunu bulmuyor; testte `BackButton` dokunuşu. Kural notu: `router.dart` yeni tasarım planında YT3/YT12/YT-S'ye ayrılmış; BT7.H3/H4 yalnızca kendi rotalarını değiştirdi.
- **Sıradaki:** `origin/main` birleştirme, tam doğrulama; BT7.H5 telefon denemesi; YT12'ye haber (aktarım ekranı hazır, kalan "Bağlı kaynaklar")

## 2026-11-29 · BT7.H1–H3 güncel main ile · feature/bt7-hc-gizlilik
- **Yapılan:** H0 (#198) `main`'e nabız kararı commit'i olmadan girmişti; bu yığınla birlikte geliyor. Güncel `main` (#206 M7.11 Health Connect prototipi, YT1–YT5.2 yeni tasarım) birleştirildi. Çakışmalar: manifest (#206 aynı izin gerekçesi bağlantılarını eklemişti; tek kopya kaldı), `MainActivity` (`FlutterFragmentActivity` + BT7.H3 yönlendirmesi), ADR-007/Q17 (nabız kararı), plan (Meyrem'in eklediği BT7.R korundu). Yeni tasarım: gizlilik ekranındaki öğrenci notu `InfoBanner(note)`. Rıza ekranındaki yeni özet (`consentSummary`, YT4) "Ne işlenir?" cevabına Health Connect eklendi; test eklendi.
- **Testler:** `dart format` 0 değişiklik, `flutter analyze` temiz, `flutter test -j 12` → 904/904 (`main` ile birlikte); `supabase db reset` + `supabase test db` → 245/245; `flutter build apk --debug` başarılı (`FlutterFragmentActivity` + `getInitialRoute`/`onNewIntent`). Tasarım yasakları taraması temiz.
- **Sorun / karar:** Karar notu: `health` paketi BT7.H4 yerine M7.11'de (#206, Meyrem) eklendi; kural 10'un "paketi ekleyen görev" maddesi bu yüzden BT7.H4'te `flutter pub add` gerektirmiyor, sürüm aynı (13.3.2). Karar notu: CLAUDE.md kural 1 ve `.github/hooks/pre-push` hâlâ main'e doğrudan push'u yasaklıyor; ekipteki "PR zorunluluğu kalktı" kararı repoya yazılmadı. Kanca atlatılmadı (`--no-verify` yok); Meyrem'in kararı repoya işlenene kadar dallar PR ile.
- **Sıradaki:** BT7.H4

## 2026-11-28 · BT7.H3 · feature/bt7-hc-gizlilik
- **Yapılan:** Gizlilik ekranı `/gizlilik/health-connect` (`health_import/domain/health_connect_privacy.dart` metin, `presentation/health_connect_privacy_view.dart` + `_screen.dart`): ne okunur (dört tür; adım/uyku yok; nabızda tek ölçüm ve dinlenme nabzı, sürekli takip yok), ne zaman, nereye, izin nasıl geri alınır. Oturum, rıza ve gebelik durumundan bağımsız açılır (`redirect.dart` `_publicLocations`); Health Connect doğrudan açtığında "Kapat" ana sayfaya (oturum yoksa girişe) götürür. Android: `MainActivity.getInitialRoute` ve `onNewIntent` (`ACTION_SHOW_PERMISSIONS_RATIONALE`, `VIEW_PERMISSION_USAGE`), manifestte intent-filter ve `ViewPermissionUsageActivity` takma adı (yalnızca sistem açabilir: `START_VIEW_PERMISSION_USAGE`). `go_router` 18.1.1 kaynağında doğrulandı: platform başlangıç adresi `/` değilse `initialLocation`'ın yerine geçer. Dal H2'nin üstünde (H0 → H1 → H2 → H3).
- **Testler:** `dart format` 0 değişiklik, `flutter analyze` temiz, `flutter test -j 12` → 764/764 (4 yeni); `flutter build apk --debug` başarılı (Kotlin ve manifest derleniyor). Tasarım ve log taraması temiz.
- **Sorun / karar:** Karar notu: adres `/takip/aktar/gizlilik` yerine `/gizlilik/health-connect`: Takip altı oturum ister, Health Connect ise bağlantıyı uygulama kapalıyken ve oturumsuz da açabilir. Ekran kişisel veri göstermediği için herkese açık olması güvenli. `router.dart` Gamze'nin (rota eklemek serbest). Telefondaki bağlantı denemesi BT7.H5'te (izinler BT7.H4'te gelince).
- **Sıradaki:** BT7.H4

## 2026-11-28 · BT7.H2 · feature/bt7-riza-v2
- **Yapılan:** Rıza sürümü `2026-12-v2`; metne Health Connect paragrafı (dört tür, yalnızca kullanıcı başlatınca ve seçtikleri, adım/uyku okunmaz, iznin geri alınma yolu). `supabase/seed.sql` v2 (yerel demo hesapları rıza ekranına düşmesin; `demo_seed_sync_test` bunu denetliyor). Sürüm geçen belgeler: `.claude/rules/guvenlik.md`, `docs/data-model.md`, `docs/architecture.md` (Gamze), `docs/guvenlik/guvenlik-raporu.md` (Meyrem; yetki 2026-11-28). `docs/demo-senaryosu.md` (Gamze, G7.2): demo öncesi yeniden onay maddesi. ATDD `atdd/BT7.H2.md`. Dal H1'in üstünde (H0 → H1 → H2).
- **Testler:** `dart format` 0 değişiklik, `flutter analyze` temiz, `flutter test -j 12` → 760/760 (5 yeni); `supabase db reset` (seed v2) hatasız, `supabase test db` PASS.
- **Sorun / karar:** Karar notu: rıza v2 kabul edildi (Büşra Tıraş, 2026-11-28); bulut demo hesapları (Ayşe, Elif) sunumdan önce bir kez yeniden onay verecek. Profil testlerindeki `2026-10-v1` değerleri olduğu gibi kaldı: onlar sürüme bağlı değil, kaydetme ve geri alma mekanizmasını sınıyor.
- **Sıradaki:** BT7.H3

## 2026-11-28 · BT7.H1 · feature/bt7-olcum-kaynagi
- **Yapılan:** Yeni migration `20261128120000_alter_health_measurements_source.sql`: `source` (`manual`/`health_connect`, varsayılan `manual`), `external_id` (1–200 karakter), kaynak/kimlik tutarlılık kısıtı, `unique (user_id, source, external_id)`. `MeasurementRepository.importFromHealthConnect` (eklendi → `true`, aynı kayıt → `23505` → `false`); `update` kaynağı değiştirmez. `docs/data-model.md` §5.3, ATDD `atdd/BT7.H1.md`. BT7.F2 `[x]` (#197). Dal H0'ın üstüne kuruldu (H0 → H1).
- **Testler:** `dart format` 0 değişiklik, `flutter analyze` temiz, `flutter test -j 12` → 755/755 (4 yeni); `supabase db reset` hatasız, `supabase test db` → 245/245 (21 yeni, `045-health-measurements-source.test.sql`; dört türün her biri için ekleme ve tekrar reddi, bağlamsız kan şekeri reddi). Gerçek yerel Supabase (Ayşe demo hesabı): ilk aktarma `true`, ikincisi `false`, tabloda tek satır; seed'deki 13 ölçüm `manual`. Deneme dosyası ve satırı silindi.
- **Sorun / karar:** Karar notu: migration adı `*_alter_*` (kural 9 yalnızca `create`/`rls` adlarını tanımlıyor); tablo değişikliği olduğu için Büşra Tıraş'ın. `supabase/tests/` Meyrem'in; yetki Meyrem'den (2026-11-28). Karar notu: modele `source` alanı eklenmedi, şu an okuyan ekran yok; plan adımındaki "Model" bu yüzden yalnızca repository oldu. Yeni RLS gerekmedi: yetki tablo düzeyinde, politikalar `user_id` üzerinden. Bulut: birleşince `supabase db push` (Büşra Tıraş).
- **Sıradaki:** `supabase db push` (birleşince); BT7.H2

## 2026-11-28 · BT7.H0 (nabız kararı) · docs/bt7-health-connect-kapsam
- **Yapılan:** Nabız yöntemi ADR-007, Q17 ve BT7.H4'e işlendi; `READ_RESTING_HEART_RATE` kesinleşti. Güncel `main` (#199, #200) birleştirildi.
- **Testler:** Yalnızca belge değişti.
- **Sorun / karar:** Karar notu: nabızda dinlenme nabzı ve tek örnekli `HeartRateRecord`'lar aktarılır, çok örnekli seriler aktarılmaz, ekranda tek cümlelik not (Büşra Tıraş onayı, 2026-11-28). #198, `main`'e eklenen zorunlu CI kuralı ve CI ödeme sorunu yüzünden birleşemedi; çözüm Gamze'de. Dallar H0 → H1 → H2 → H3 sırasıyla üst üste kuruluyor, toplu birleştirilecek.
- **Sıradaki:** BT7.H1

## 2026-11-28 · BT7.H0 (kapsam düzeltmesi) · docs/bt7-health-connect-kapsam
- **Yapılan:** Kapsam kilo dışında tansiyon, kan şekeri ve nabzı da kapsayacak şekilde güncellendi: mvp-scope, ADR-007 (izinler ve yeni "Health Connect davranışı" eşleme tablosu), Q17, README, planda BT7.H0–BT7.HK. `health` 13.3.2 Android kodu okundu: dört tür destekleniyor; tansiyon tek kayıttan iki noktaya bölünüyor (ortak kimlik), kan şekeri mg/dL'ye çevriliyor ama öğün ilişkisi verilmiyor, `HeartRateRecord` çok örnekli.
- **Testler:** Yalnızca belge değişti.
- **Sorun / karar:** Karar notu: ders hocası yalnızca kiloyu değil, uygulamada elle girilen dört değeri (kilo, tansiyon, kan şekeri, nabız) istedi (Büşra Tıraş, 2026-11-28); adım ve uyku kapsam dışı. Karar notu: kan şekerinde ölçüm bağlamını kullanıcı seçer (paket vermiyor). Nabız yöntemi BT7.H4'te Büşra Tıraş'ın onayıyla. Plandaki hedef tarih düzeltildi: pazar 2026-11-29.
- **Sıradaki:** BT7.H0 birleşmesi; BT7.H1 plan ölçütleri

## 2026-11-28 · BT7.H0 · docs/bt7-health-connect-kapsam
- **Yapılan:** Health Connect işi plana alındı (BT7.H0–BT7.HK, planın sonunda). Kapsam kararı belgelere işlendi: `mvp-scope.md` (MVP'ye "Health Connect'ten kilo aktarma"; adım/uyku kapsam dışı), ADR-007 (Health Connect satırı, `health` paket notu, "Sonuç (2026-11-28)"), `open-questions.md` Q17, README "MVP özellikleri".
- **Testler:** Yalnızca belge değişti. `flutter test -j 12` ve gizli bilgi taraması aşağıda (PR açıklamasında).
- **Sorun / karar:** Karar notu: ders hocası Health Connect özelliğini projeye istedi; "sağlık platformlarından otomatik veri alma" kararı yalnızca kilo okuma için değişti (Q17). Karar notu: Meyrem, bu iş için migration, RLS, rıza ve gizlilik konularında Büşra Tıraş'a yetki verdi (2026-11-28); ayrı onay beklenmiyor. Karar notu: `health` 13.3.2 paket kararı Gamze, 2026-11-28 (WhatsApp). Karar notu: rıza v2 kabul (Büşra Tıraş, 2026-11-28); bulut demo hesapları bir kez yeniden onay verecek, not demo senaryosuna BT7.H2'de eklenecek. Karar notu: görevler BT7.K'den sonra eklendi; PR #197 BT7.F2'yi BT7.K'nin önüne eklediği için çakışma olmasın diye. BT7.H1 ve sonrası #197 birleşince başlar.
- **Sıradaki:** #197 → BT7.H1

## 2026-11-28 · BT7.F2 (#130) · fix/130-ag-yok-bekleme
- **Yapılan:** Bekleme iki katmandan geliyordu. (1) postgrest okuma isteklerini 3 kez daha deniyor (1 + 2 + 4 sn); `Supabase.initialize(postgrestOptions: …)` eklendi ama supabase 2.16.5'te `client.from()` bu ayarı sorguya aktarmıyor (ölçüldü: `retryEnabled: false` iken de 4 istek). Bu yüzden 7 repository'de 28 çağrı `_client.rest.from(...)` yapıldı; `kod-kaliplari.md` örneği güncellendi, `postgrest_options_test.dart` eski kullanımı yakalıyor. (2) Riverpod hatalı sağlayıcıyı 10 kez daha deniyor ve bu sırada `AsyncValueView` gösterge gösteriyordu (ölçüm: anında başarısız olan istekte bile mesaj 39. saniyede). `AsyncValueView` artık hatayı hemen gösteriyor; "Tekrar dene"ye basınca yeni sonuç gelene kadar gösterge (elle yenilemede Riverpod durumu değişmediği ölçüldü).
- **Testler:** `dart format` 0 değişiklik, `flutter analyze` temiz, `flutter test -j 12` → 751/751 (10 yeni). Eski kodla yeni testlerin 4'ü kırılıyor, ayar testi derlenmiyor. Gerçek soketle: bağlantı reddinde 15,2 sn → 2,0 sn (Windows'ta tek red ~2 sn); yanıt vermeyen sunucuda 10 sn'de `NetworkFailure`. Yerel Supabase'de gerçek CRUD 7/7. Deneme dosyaları silindi.
- **Sorun / karar:** Karar notu: `requestTimeout` kaydetme isteklerini de kapsar; çok yavaş ağda kayıt sunucuda oluşup uygulama hata gösterebilir (yinelenen kayıt riski, 10 sn ile düşük). Bilinen sınırlama: oturumun süresi dolmuşken ağ yoksa gotrue oturum yenilemesini ~50 sn deniyor; kapsam dışı. `bootstrap.dart` (Gamze) ve `async_value_view.dart` (Büşra Yaşar) başkalarının dosyası. Gerçek telefonda denenmedi.
- **Sıradaki:** Büşra Tıraş push ve PR; cihaz denemesi

## 2026-11-25 · BT7.F1 (#178) · fix/bt7-acilis-ag-hatasi
- **Yapılan:** Kök neden: Riverpod hatalı sağlayıcıyı 10 kez yeniden deniyor, bu sırada `isLoading && !hasValue` doğru kaldığı için kapı `loading`; denemeler bitince kapı `missing`/`none` olup rıza vermiş kullanıcıyı rıza ekranına (gebelikte başlangıca) düşürüyordu. Kapılara `error` eklendi; `SplashScreen` hata gelince ya da 20 sn dolunca mesaj ve "Tekrar dene" gösteriyor, otomatik denemeler sürüyor.
- **Testler:** `flutter analyze` temiz, `flutter test -j 12` → 741/741 (12 yeni). Düzeltme geri alınınca 6 yeni test kırılıyor. Gerçek Supabase istemcisiyle çevrimdışı: kapı geçerli oturumda 15,3 sn, süresi dolmuş oturumda 50,9 sn'de `error`. Deneme dosyaları silindi.
- **Sorun / karar:** Karar notu: G2'deki "ilk yüklemede hata `none` sayılır" kararı değişti; gebeliği olan kullanıcıya başlangıç formu göstermek yanıltıcıydı. `pregnancy_flow_test` "gönderim ... hatada form açık kalır" testi hatayı ilk yüklemede de açıyordu; hata gönderime taşındı. ~15 sn bekleme #130 (ayrı).
- **Cihaz denemesi (Büşra Tıraş, release APK, Wi-Fi üzerinden yerel Supabase):** giriş ve ana sayfa ✓; uçak modunda açılışta mesaj 6 sn'de ✓; "Tekrar dene" sonrası mesaj 5 sn'de geri geldi ✓; ağ gelince dokunmadan ana sayfa ✓. Yapılmadı: 3–4 dk bekleme (kısa beklendi, mesaj kaldı), ağ geldikten sonra "Tekrar dene"ye basma, süresi dolmuş oturum, bulut yapılandırması; ilk üçünün karşılığı otomatik testlerde ya da gerçek istemci denemesinde var. Telefon modeli kaydedilmedi.
- **Sıradaki:** BT7.F1 `[x]` (birleşince); BT7.K

## 2026-11-25 · BT7.K · chore/bt7k-kontrol
- **Yapılan:** Final kontrolü `main` (`c7e00c1`) üzerinde. M7.1 (#189) `[x]`; GC7.1 ölçütü Büşra Yaşar'ın cihaz kanıtıyla işaretlendi. BT7.K `[~]`.
- **Testler:** `dart format` 0 değişiklik, `flutter analyze` temiz, `flutter test -j 12` → 729/729; `supabase db reset` hatasız, `supabase test db` → 224/224; `supabase migration list --linked` 16/16 aynı, `supabase db diff --linked --schema public` → "No schema changes found".
- **Sorun / karar:** "Plan kapandı" ölçütü işaretlenmedi: BT7.1'in "bir başkası rehberle kurulumu tamamladı" ölçütü için deneme bekleniyor. GitHub Actions ödeme sorunu sürüyor (kural 1 istisnası).
- **Sıradaki:** Kurulum denemesi → BT7.1 ölçütü → BT7.K `[x]`

### Proje özeti (Büşra Tıraş)
- **Görevler:** 33 görev `[x]`, 2 görev `[-]` (BT3.M, BT4.3), BT7.K `[~]`. Devralınanlar: GC6.1, M7.1; GC7.1 Büşra Yaşar'a geçti.
- **Veritabanı:** 7 tablo, 16 migration; bulut ve yerel aynı, 7 tabloda RLS açık, `anon` yetkisi yok (M7.1).
- **Uygulama:** auth ve profil, gebelik, ölçümler, belirti günlüğü, randevular ve sorular, rapor seçimi ve önizlemesi; arayüz cilası (GC6.1).
- **Belgeler:** `docs/kurulum.md`, `docs/test-kayitlari/veri-hafta6.md`, `docs/guvenlik/test-sonuclari.md` (M7.1).
- **Açık / sonraya kalan:**
  - #130 (ağ yokken ~15 sn bekleme) ve #178 (ağ yokken açılışta sonsuz yükleme): orta öncelik, düzeltilmedi.
  - BT6.1'de bulutta CRUD ve emülatörde uçak modu yapılmadı (neden: kayıt dosyası).
  - `feat/health-connect-prototype` dalı yalnızca denemedir, `main`'e birleşmedi; kapsam kararı gerekir.
  - #143 yanlışlıkla `pubspec.lock` satırlarını silmişti, #144 ile geri alındı.

## 2026-11-25 · BT7.1 (son kontrol) · docs/bt7-kurulum-son-kontrol
- **Yapılan:** `docs/kurulum.md` gerçek komut çıktılarıyla karşılaştırıldı. Eklenen/düzeltilen: özel repo erişimi (`gh auth login`), Flutter 3.47.7'yi etiketle klonlama, FVM'in dosya yan etkileri, Android Command-line Tools, JDK notu, `sb_publishable_` anahtarı, USB telefon komutları, `.env.demo.json` açıklaması, PowerShell `&&` sorunu, `flutter test -j 12`, eskimiş pgTAP sayısı, 8 yeni hata satırı.
- **Testler:** Yalnızca belge. Etiket klonlama komutu denendi; PowerShell 5.1'de `&&` hatası ve bu makinede `cmdline-tools` eksikliği doğrulandı. macOS ve FVM adımları denenmedi.
- **Sorun / karar:** "Bir başkası rehberle kurulumu tamamladı" ölçütü açık; ekip arkadaşı deneyecek.
- **Sıradaki:** Deneme sonucu → BT7.K

## 2026-11-25 · M7.1 · chore/m7-rls-son-kontrol
- **Yapılan:** Bulut ile yerelin RLS son karşılaştırması (salt okunur; buluta yazılmadı). Sonuç `docs/guvenlik/test-sonuclari.md` "M7.1". BT5.K (#188) `[x]`.
- **Testler:** `supabase db diff --linked --schema public` → "No schema changes found"; katalog karşılaştırması 102/102 satır aynı; `anon` etkin tablo yetkisi 49 kontrolün hepsinde yok; migration 16/16; `supabase test db` 224/224.
- **Sorun / karar:** Fark yok, bu yüzden `guvenlik-raporu.md` §6'ya dokunulmadı; maddeyi Meyrem kapatır. Gözlem: `public` şemasının varsayılan yetkileri yeni tabloda `anon`'a yetki veriyor (Supabase varsayılanı, yerelde de aynı); yeni tablo migration'ında `revoke all` şart.
- **Sıradaki:** BT7.K (M7.1 birleşince)

## 2026-11-25 · BT5.K · chore/bt5k-kontrol
- **Yapılan:** Hafta 5 kontrolü: BT5.1 (#129) ve BT5.2 (#141) `[x]`; PDF ve paylaşım Meyrem'de bağlandı (GC5.2 #151). Eksik yok, F görevi gerekmedi.
- **Testler (`main` @ `14d5a9e`):** `flutter analyze` temiz, `flutter test -j 12` → 729/729; `supabase db reset` hatasız, `supabase test db` → 224/224; `supabase migration list --linked` 16/16 aynı.
- **Sorun / karar:** GitHub Actions ödeme sorunu yüzünden başlamıyor; CLAUDE.md kural 1 istisnası (M7.7).
- **Sıradaki:** M7.1

## 2026-11-18 · BT7.1 (taslak) · docs/bt7-kurulum
- **Yapılan:** `docs/kurulum.md`: Windows ve macOS için sıfırdan kurulum (Git, Flutter 3.47.7 + FVM seçeneği, Android Studio/emülatör, Docker Desktop, Supabase CLI), klonlama, kanca, `.env.local.json` (yalnızca publishable key), `supabase start`/`db reset`/`test db`, `flutter run` (emülatör, USB'li telefon `adb reverse`, `baslat.bat`), testler, kontrol listesi. "Sık hatalar" tablosu bu projede gerçekten yaşananlardan: SDK sürümü, emülatörde `127.0.0.1`, Docker kapalı, bulut projesi `INACTIVE`, emülatör RAM çökmesi, kendiliğinden değişen `pubspec.lock`, push kancası, #130.
- **Testler:** Yalnızca belge; komutlar ve iddialar repo dosyalarıyla (`.gitignore`, `pre-push`, `baslat.bat`, `seed.sql`, CI) karşılaştırıldı.
- **Sorun / karar:** Kabul ölçütü "bir başkası rehberle kurulumu tamamladı" ekipten birinin denemesini gerektiriyor; görev `[~]`. README'nin kurulum bölümüne bağlantı README sahibine bırakıldı.
- **Sıradaki:** Ekipten biri rehberi denesin → düzelt → BT7.1 `[x]`; BT5.K (GC5.2 bekleniyor)

## 2026-11-18 · Plan işaretleri · chore/bt-plan-isaretleri-7
- **Yapılan:** BT6.K (#147) birleşti, `[x]`. Hafta 6'daki görevlerim kapandı.
- **Testler:** Yalnızca plan/günlük; CI kod denetimi atlanır.
- **Sorun / karar:** Yok.
- **Sıradaki:** BT5.K (GC5.2 Meyrem'de); BT7.1

## 2026-11-18 · BT6.K · chore/bt6k-kontrol
- **Yapılan:** Hafta 6 kontrolü. BT6.1 (#131) ve GC6.1 (#138) `[x]`. Issue'lar: tek açık issue #130 (BT6.1 B1, ağ yokken ~15 sn; öncelik orta, karar `bootstrap.dart` sahibi Gamze'de, yorum yok); kritik/yüksek issue yok. BT6.1 bulguları: B1 → #130 açık (orta), B2 → GC6.1'de düzeltildi. GC6.1 kontrol listesi `docs/ui/ekran-akislari.md` §6'da 22/22 ✓ (rapor ekranları BT5.2'de). Açık PR'ım yok. Plan: BT6.K `[~]`.
- **Testler (`main`, `1bb15ba`):** `supabase db reset` hatasız, `supabase test db` → 208/208; `flutter analyze` temiz; `flutter test` → 701/701. `supabase migration list --linked` 16/16 aynı (hafta 6'da yeni migration yok).
- **Sorun / karar:** Öncelik ve modül etiketleri (G6.2, Gamze) henüz kurulmadı; #130'un önceliği metinde. Başkalarının açık hafta 6 işleri benim ölçütümü etkilemiyor.
- **Sıradaki:** BT5.K (GC5.2 Meyrem'de); BT7.1

## 2026-11-18 · Plan işaretleri · chore/bt-plan-isaretleri-6
- **Yapılan:** BT5.2 (#141) birleşti, `[x]`.
- **Testler:** Yalnızca plan/günlük; CI kod denetimi atlanır.
- **Sorun / karar:** Yok.
- **Sıradaki:** BT5.K (GC5.2 Meyrem'de); BT6.K

## 2026-11-18 · BT5.2 (P) · feature/bt5-rapor-ekranlari
- **Yapılan:** `report_options_screen.dart` (`/ana-sayfa/rapor`: BY5.3 görünümü, bugün `clockProvider`'dan, gebelik başlangıcı TDT − 280), `report_preview_screen.dart` (`/ana-sayfa/rapor/onizleme`: `reportDataProvider(options)`; yükleniyor "Rapor hazırlanıyor.", hata `ErrorState` + "Tekrar dene", veri GC5.1 görünümü). Seçenekler `extra` ile taşınır; `extra` yoksa seçime yönlenir. Ana sayfaya "Doktor için rapor" kartı (`HomeView.reportSection`). `ReportPreviewView.onShare` isteğe bağlı: GC5.2 bağlanana kadar "Paylaş" devre dışı. Seçim başlığı belgeye göre "Rapor oluştur"; ekran-akislari §6'da rapor ekranları ✓. ATDD `atdd/BT5.2.md`.
- **Testler:** `flutter test` → 684/684 (yeni: seçim ekranı 3, önizleme ekranı 4, router akışı 3); `flutter analyze` temiz.
- **Sorun / karar:** Karar notu: çalışmayan düğme ya da "yakında" mesajı yerine "Paylaş" GC5.2'ye kadar devre dışı. Başkalarının dosyaları (BY5.3 seçim görünümü başlığı, GC5.1 önizleme `onShare`, G4.2 `HomeView`) küçük değişikliklerle; sahipleri PR'a eklendi.
- **Sıradaki:** BT5.K; BT6.K

## 2026-11-18 · Plan işaretleri · chore/bt-plan-isaretleri-5
- **Yapılan:** GC6.1 (#138) birleşti, `[x]`.
- **Testler:** Yalnızca plan/günlük; CI kod denetimi atlanır.
- **Sorun / karar:** BY5.3 (#135) birleşti; BT5.2 başlayabilir.
- **Sıradaki:** BT5.2; BT6.K

## 2026-11-18 · GC6.1 · feature/gc6-arayuz-cilasi
- **Yapılan:** Her ekran GC1.0 (`docs/ui/ekran-akislari.md`) ile karşılaştırıldı; sonuç belgenin yeni §6 bölümünde (20 ekran ✓, rapor ekranları BT5.2'de). Geçici tarama: 22 rota 360×800 dp, yazı ölçeği 1,3; taşma, 48 dp dokunma alanı, etiketli dokunma alanı, `tooltip`. Düzeltmeler: `/takip` 1,3'te 123 px taşma (çipler ve grafik `CustomScrollView` ile listeyle kayar); `UnsavedChangesScope` (core/widgets) + ölçüm, randevu, belirti, gebelik formlarında "Değişiklikler kaydedilmesin mi?"; §2.3 diyalog metinleri (ölçüm/randevu/soru/belirti silme, randevu iptali, tamamlama); §3.2 boş metinler, "Bu aralıkta ölçüm yok.", "Geçmiş randevun yok.", "Bu ölçüm/randevu bulunamadı.", "İçerik yüklenemedi. Tekrar dene.", "Randevu notu ekle"; BT6.1 B2 (`/profil/gebelik` ilk yükleme hatası → `ErrorState`). ATDD `atdd/GC6.1.md`.
- **Testler:** `flutter test` → 667/667 (yeni: kaydedilmemiş değişiklik 4 + rota 3, filtreli boş liste, geçmiş boş, randevu notu, B2; metni değişen 20 test güncellendi); `flutter analyze` temiz. Tarama: 21/22 rota temiz; `/ana-sayfa/hafta/24` yalnızca toplu taramada bir önceki testten sızan hata yüzünden zaman aşımı, tek başına temiz.
- **Sorun / karar:** Karar notu: kaydedilmemiş değişiklik diyaloğu ("Yaptığın değişiklikler kaybolacak.", "Kaydetmeden çık") ve tamamlama diyaloğu belgede yoktu, §2.3 biçiminde belirlenip belgeye yazıldı. Belirti uyarısı: kod BY3.2 planındaki 112 metnini kullanıyor, belge güncellendi. Başkalarının dosyaları GC6.1 adımı gereği düzeltildi; sahipleri (Gamze, Büşra Yaşar) PR'a gözden geçirici olarak eklendi.
- **Sıradaki:** BT6.K; BT5.2 (BY5.3 bekleniyor)

## 2026-11-18 · Plan işaretleri · chore/bt-plan-isaretleri-4
- **Yapılan:** BT6.1 (#131) birleşti, `[x]`.
- **Testler:** Yalnızca plan/günlük; CI kod denetimi atlanır.
- **Sorun / karar:** Yok.
- **Sıradaki:** BT5.2 (BY5.3 bekleniyor); GC6.1

## 2026-11-18 · BT6.1 (bulut) · test/bt6-regresyon
- **Yapılan:** GitHub Actions düzeldi (Gamze faturalandırma kilidini açtı); BT5.1 (#129) main ile güncellendi, CI yeşil, birleştirildi → plan `[x]`. Bulut projesi `ACTIVE_HEALTHY`: `supabase migration list --linked` 16/16 aynı, `supabase db diff --linked` → "No schema changes found". Kayıt dosyası ve "fark yok" ölçütü güncellendi.
- **Testler:** `flutter test` → 656/656 (main + BT5.1), `flutter analyze` temiz.
- **Sorun / karar:** Bulutta CRUD (3b) yapılmadı: repoda bulut giriş bilgisi yok, demo şifreleri özel kanalda; bulutta yeni test kullanıcısı açmak silinemeyen kayıt bırakırdı. Şema/yetki eşitliği 2. adımda kanıtlandı; elle deneme GC6.2'de demo hesabıyla yapılabilir.
- **Sıradaki:** BT6.1 `[x]` (birleşince); BT5.2 (BY5.3 bekleniyor); GC6.1

## 2026-11-17 · BT6.1 (kısmi) · test/bt6-regresyon
- **Yapılan:** Temiz klonda (`git clone --no-hardlinks`) `supabase db reset` hatasız, `supabase test db` → 208/208. Yerel CRUD 7/7 (profil, gebelik, ölçüm, belirti, randevu, soru, hazırlık listesi; gerçek repository'ler, test kullanıcısı). Ağ kesintisi veri katmanında: bütün okumalar `NetworkFailure`, çökme yok, ama her biri ~15 sn (postgrest otomatik yeniden deneme) → issue #130. Ekranlarda hata + "Tekrar dene" 12 widget test dosyasında sınanıyor. Kayıt: `docs/test-kayitlari/veri-hafta6.md`.
- **Testler:** yukarıda; deneme dosyası commit'lenmedi.
- **Sorun / karar:** Bulut projesi `INACTIVE` (ücretsiz planda duraklatılmış): `supabase db diff --linked` bağlantı zaman aşımı; bulut CRUD ve fark kontrolü proje yeniden başlatılınca yapılacak. Emülatörde uçak modu denemesi atlandı: yerel Android emülatörü açılırken çöktü (düşük RAM, OpenGL); aynı davranış 12/12 otomatik ekran testinde sınanıyor. B2 (`PregnancyEditScreen` sürekli yükleniyor) pratikte ulaşılamaz, issue açılmadı, GC6.1'e bırakıldı (plana not düşüldü). GitHub Actions 16 Kasım'dan beri `startup_failure` (depo sahibi Gamze bakmalı).
- **Sıradaki:** bulut yeniden başlatılınca BT6.1 adım 2–3; BT5.1 (#129) CI düzelince birleştir
## 2026-11-17 · BT5.1 (P) · feature/bt5-rapor-saglayicisi
- **Yapılan:** `lib/features/report/presentation/report_provider.dart`: `reportDataProvider` (`FutureProvider.autoDispose.family<ReportData, ReportOptions>`): `currentUserIdProvider`'ı izler; ad `profileControllerProvider`'dan, gebelik özeti `activePregnancyProvider` + `clockProvider` bugününden (`calculateGestationalAge`); ölçümler tek sorgu (`from`, `to`, `limit: 500`; tek türde tür de sorguda, tür yoksa sorgu yok); randevular aralıkla tek sorgu; sorular randevu başına 1 sorgu (paralel; iptal randevu için yok; kapalıysa hiç yok); G5.1 `buildReportData` çağrılır. `AppointmentRepository.listInRange({from, to, limit = 100})` (`scheduled_at` iki uç dahil, artan) ve fake karşılığı eklendi. ATDD `atdd/BT5.1.md`.
- **Testler:** `flutter test` → 654/654 (yeni: sağlayıcı 11); `flutter analyze` temiz. `supabase/` değişmedi. Gerçek istek denemesi (yerel Supabase, iki kullanıcı, gerçek repository + sağlayıcı) 1/1: A'nın raporunda adı, 26. hafta, yalnızca aralıktaki kilo (31 Ekim 23:59 dışarıda), 30 Kasım 23:00 randevusu ve sorusu; iptal ve 1 Aralık randevusu yok; B'nin ölçüm ve randevusu A'nın raporunda yok, B'nin raporunda yalnızca kendi verisi. Deneme dosyası silindi.
- **Sorun / karar:** Karar notu: plan "aralıktaki randevular" diyordu, mevcut sorgular "şimdi"ye göre böldüğü için `listInRange` eklendi. `to`'nun gün sonu olması BT5.2 seçim ekranının işi. Docker kapalıydı, deneme için başlatıldı.
- **Sıradaki:** BT5.2 (BY5.3 bekleniyor); bu arada BT6.1

## 2026-11-02 · Plan işaretleri · chore/bt-plan-isaretleri-3
- **Yapılan:** BT4.K (#116) birleşti, `[x]`. Hafta 4'teki görevlerim kapandı.
- **Testler:** Yalnızca plan/günlük; CI kod denetimi atlanır.
- **Sorun / karar:** Yok.
- **Sıradaki:** BT5.1 (G5.1 bekleniyor)

## 2026-11-02 · BT4.K · chore/bt4k-kontrol
- **Yapılan:** Hafta 4 kapanışı. Durum: BT4.1 (#67), BT4.2 (#107), BT4.4 (#109) `[x]`; BT4.3 `[-]` (Büşra Yaşar'a devredildi, #83 ile bitti; ekranı GC4.3 #106). Kabul ölçütleri `main` üzerinde yeniden denendi: randevu ve sorular BT4.4 gerçek istek denemesiyle (yeniden açılınca yerinde). GC4.3'te "gerçek Supabase denemesi yapılmadı" notu vardı; hazırlık listesi için ayrıca denendi. Plan: BT4.K `[~]`.
- **Testler (`main`, `6e3acbf`):** `supabase db reset` hatasız, `supabase test db` → 208/208; `flutter analyze` temiz; `flutter test` → 620/620, hit-test uyarısı yok. `supabase migration list --linked`: 16/16 aynı. Hazırlık listesi gerçek istek denemesi (yerel Supabase, iki kullanıcı, `ChecklistRepository`) 1/1: başta satır yok (şablon kopyalanmıyor); aynı madde iki kez işaretlenince hata yok; yeni istemciyle okununca işaretler yerinde; kaldırma tekrarlanabilir; B, A'nın işaretlerini görmez, kaldıramaz, A'nın gebeliğine işaret koyamaz; geçersiz anahtar `ValidationFailure`. Deneme dosyası silindi.
- **Sorun / karar:** Benim hafta 4 görevlerimde eksik yok, F görevi gerekmedi. Başkalarının açık hafta 4 işleri: G4.2, G4.K (Gamze), GC4.2, M4.2, M4.K (Meyrem), BY4.K (Büşra Yaşar). `ANA-PLAN.md` kilometre taşı Gamze'de.
- **Sıradaki:** BT5.1 (G5.1 bekleniyor)

## 2026-11-02 · BY3.2 test düzeltmesi · fix/by3-belirti-form-testi
- **Yapılan:** Büşra Yaşar'ın `test/widget/symptoms/symptom_form_view_test.dart` "isSubmitting iken Kaydet çağrılmaz" testi düzeltildi (Meyrem onayıyla devralma, ANA-PLAN §2.1; not BY3.2 satırında). Test, 360×800 görünümde y=1436'daki düğmeye kaydırmadan dokunuyordu: hit-test uyarısı veriyordu ve dokunuş düğmeye ulaşmadığı için düğme etkin olsa da geçecekti. `ensureVisible` eklendi, düğmenin devre dışı olduğu (`onPressed == null`) doğrulanıyor.
- **Testler:** dosya 9/9, uyarı yok; `flutter test` → 620/620; `flutter analyze` temiz.
- **Sorun / karar:** Uygulama kodu değişmedi.
- **Sıradaki:** BT4.K

## 2026-11-01 · Plan işaretleri · chore/bt-plan-isaretleri-2
- **Yapılan:** BT3.K (#113) birleşti, `[x]`. Hafta 3 kapandı.
- **Testler:** Yalnızca plan/günlük; CI kod denetimi atlanır.
- **Sorun / karar:** Yok.
- **Sıradaki:** BT4.K (BT4.3 Büşra Yaşar'da)

## 2026-11-01 · BT3.K · chore/bt3k-kontrol
- **Yapılan:** Hafta 3 kapanışı. Durum: BT3.1 (#65), BT3.2 (#76), BT3.3 (#89), BT3.4 (#93), BT3.5 (#112) `[x]`; BT3.M `[-]` (#76 içinde). BT3.2'nin gerçek istek ölçütü BT3.3'te kapandı (9/9). Paket S (BT3.4/BT3.5) Meyrem kararıyla yapıldı, `main`'de. Plan: BT3.5 `[x]`, BT3.K `[~]`.
- **Testler (`main`, `dcea2b0`):** `supabase db reset` hatasız, `supabase test db` → 208/208; `flutter analyze` temiz; `flutter test` → 620/620. `supabase migration list --linked`: Local ve Remote 16/16 aynı (`create_symptom_logs`, `rls_symptom_logs` dahil; Büşra Tıraş `db push` yaptı).
- **Sorun / karar:** Eksik yok, F görevi gerekmedi. Not: BY3.2 `symptom_form_view_test.dart` bir testte hit-test uyarısı yazıyor (test geçiyor); Büşra Yaşar'a iletilecek. `ANA-PLAN.md` hafta 3 kilometre taşını Gamze işaretler.
- **Sıradaki:** BT4.K (BT4.3 Büşra Yaşar'da); BT5.1 (G5.1 bekleniyor)

## 2026-11-01 · BT3.5 (S) · feature/bt3-belirti-verisi
- **Yapılan:** BY3.2 (#108) ve M3.3 `main`'de; belirti günlüğü bağlandı. `SymptomLog.fromJson` (bilinmeyen anahtar `ArgumentError`, `logged_at` yerel). `data/symptom_repository.dart`: `list(limit 100)` en yeni önce, `create({pregnancyId, input})`, `delete` (RLS'nin gizlediği satırda `UnauthorizedFailure`), `toWriteJson` (UTC, boş not `null`). `symptoms_controller.dart`: `symptomsProvider` (`currentUserIdProvider`'ı izler), `SymptomActionsController` (aktif gebeliğe ekle, sil, listeyi yenile). Ekranlar: `symptoms_screen.dart` (`/takip/belirti`, silme hatasında SnackBar), `symptom_form_screen.dart` (`/takip/belirti/yeni`). `MeasurementListScreen` üst çubuğuna "Belirti günlüğü" girişi; router'da `belirti` rotası `:id`'den önce. Fake `test/fake/fake_symptom_repository.dart`. ATDD `atdd/BT3.5.md`. Plan: BT4.4 (#109) `[x]`.
- **Testler:** `flutter test` → 620/620 (yeni: model/yazma gövdesi 4, liste ekranı 7, form ekranı 3, rota 1, ölçüm ekranı girişi 1); `flutter analyze` temiz. `supabase/` değişmedi. Gerçek istek denemesi (yerel Supabase, iki kullanıcı) 4/4: ekleme, en yeni önce, `limit`, 08:30 yerel geri 08:30; 10 belirti anahtarının hepsi DB kısıtıyla uyumlu; B, A'nın kaydını görmez, silemez (`UnauthorizedFailure`), A'nın gebeliğine ekleyemez; A siler; şiddet 6 ve 501 karakter not `ValidationFailure`. Deneme dosyası silindi.
- **Sorun / karar:** Karar notu: liste tüm gebelikleri kapsar (RLS kullanıcıya sınırlar), ekleme aktif gebeliğe; düzenleme yok (plan: liste + sil). Not: BY3.2'nin `symptom_form_view_test.dart` "isSubmitting iken Kaydet çağrılmaz" testi ekran dışı bir düğmeye dokunduğu için hit-test uyarısı yazıyor (test geçiyor); başkasının dosyası olduğu için dokunulmadı, Büşra Yaşar'a iletilecek.
- **Sıradaki:** BT3.K (hafta 3 kapanışı); BT4.K (BT4.3 Büşra Yaşar'da)

## 2026-11-01 · BT4.4 · feature/bt4-randevu-ekranlari
- **Yapılan:** GC4.1 ve BY4.1 görünümleri BT4.2 sağlayıcılarına bağlandı. `appointment_actions_controller.dart`: `save` → yeni/güncel `id`, `setStatus`, `delete`; başarıda yaklaşan, geçmiş ve `appointmentProvider` geçersiz kılınır (`nextAppointmentProvider` da yenilenir). `appointment_questions_controller.dart` (parametreli Notifier): ekle, düzenle, işaretle, sil, sırala; sıralama iyimser; her işlemden sonra repository'den yeniden okur, hata `SnackBar` olur. Ekranlar: `appointments_screen.dart` (`/randevular`), `appointment_form_screen.dart` (`/randevular/yeni`: aktif gebeliğe; `/randevular/:id/duzenle`: durum korunur; kayıt yoksa "Randevu bulunamadı."), `appointment_detail_screen.dart` (`/randevular/:id`: iptal edilmiş randevuda sorular salt okunur; durum ve silme onaylı). Router'a rotalar eklendi, kullanılmayan `PlaceholderScreen` silindi. ATDD `atdd/BT4.4.md`. Plan: BT4.2 (#107) `[x]`.
- **Testler:** `flutter test` → 587/587 (yeni: liste ekranı 5, form ekranı 5, detay ekranı W6 12; smoke testi Randevular sekmesi gerçek ekran); `flutter analyze` temiz. `supabase/` değişmedi. Gerçek istek denemesi (yerel Supabase, iki kullanıcı, gerçek repository + controller) 1/1: randevu ekle, iki soru ekle (position 0, 1), birini işaretle, sırala; kapsam kapatılıp yeniden açılınca randevu 14:00, sorular yeni sırada ve işaret yerinde; iptal → durum `cancelled`; B, A'nın randevusunu `null` görür ve silemez; A silince sorular da gider. Deneme dosyası silindi.
- **Sorun / karar:** Karar notu: kayıttan sonra yeni randevunun detayına gidilir (sorular orada eklenir). Soru bölümü sınırlı yükseklik istediği için ekran yüksekliğinin %70'i (en az 360) verildi. Bildirim izni uyarısı M5.x'te bağlanacak.
- **Sıradaki:** BY3.2 birleşince BT3.5; BT4.K (BT4.3 Büşra Yaşar'da)

## 2026-11-01 · BT4.2 · feature/bt4-randevu-verisi
- **Yapılan:** `data/appointment_repository.dart` (`listUpcoming` `>= now` artan, `listPast` `< now` azalan limit 50, `fetch`, `create` → yeni `id`, `update`, `setStatus`, `delete`; RLS'nin gizlediği satırda `UnauthorizedFailure`), `data/appointment_question_repository.dart` (`list` position artan, `add` position = en büyük + 1, `updateText`, `updateAnswerNote`, `setAsked`, `reorder`, `delete`), `presentation/appointments_providers.dart` (`upcoming`, `past`, `appointmentProvider(id)`, `appointmentQuestionsProvider(id)`, `nextAppointmentProvider`; hepsi `currentUserIdProvider`, `now` `clockProvider`'dan). Fake'ler `test/fake/`. ATDD `atdd/BT4.2.md`.
- **Testler:** `flutter test` → 565/565 (yeni: sağlayıcılar 10, fake davranışı 7); `flutter analyze` temiz; `supabase db reset` + `supabase test db` → 208/208. Gerçek istek denemesi (yerel Supabase, iki kullanıcı) 7/7: 14:00 yerel kaydedilen randevu DB'de aynı an (UTC), geri 14:00 yerel; yaklaşan/geçmiş sıra ve limit; B, A'nın randevusunu görmez, `update`/`setStatus`/`delete` `UnauthorizedFailure`, A'nın gebeliğine ekleyemez; boş başlık ve 501 karakter soru `ValidationFailure`; soru position 0,1,2, `reorder` → C,A,B, sonraki ekleme 3; `answer_note` `null` ile temizlenir; randevu silinince sorular cascade. Deneme dosyası silindi.
- **Sorun / karar:** Karar notu: plan `create({pregnancyId, input})` diyordu; BT4.M'deki `AppointmentInput` `pregnancyId`'yi zaten taşıdığı için imza `create(AppointmentInput input)` oldu (tek kaynak). Fake'ler plandaki `test/fakes/` yerine repodaki `test/fake/` klasöründe. Bu dosyanın başındaki "Plan işaretleri" girdisi yanlışlıkla biçim örneğinin içine düşmüştü, dışarı alındı.
- **Sıradaki:** BT4.3 (BY4.1, GC4.1 `main`'de); BY3.2 birleşince BT3.5

## 2026-11-01 · Plan işaretleri · chore/bt-plan-isaretleri
- **Yapılan:** BT3.4 (#93) ve BT7.2 (#88, Meyrem birleştirdi) `[x]`; BT7.2'nin "seed'de gerçek veri yok" ölçütü Meyrem'in onayıyla `[x]`.
- **Testler:** Yalnızca plan/günlük; CI kod denetimi atlanır.
- **Sorun / karar:** BT3.K'nin "hafta 3 maddeleri" ölçütü BT3.5'i bekliyor (M3.3 + BY3.2).
- **Sıradaki:** BT7.1 kurulum rehberi; M3.3 sonrası BT3.5

## 2026-11-01 · BT3.4 (S) · feature/bt3-belirti-tablosu
- **Karar notu (paket S):** Meyrem (proje yöneticisi) 4 Kasım'ı beklemeden **yapılacak** kararını verdi; Q8'in koşulu (BY3.1, BT3.2, M3.1 `main`'de) zaten sağlanmıştı. Karar Meyrem adına `ANA-PLAN.md` hafta 3 satırına, `open-questions.md` Q8'e ve `mvp-scope.md`'ye yazıldı (kural 11 istisnası). İlk yazımda karar yanlışlıkla Büşra Tıraş'a atfedilmişti, düzeltildi.
- **Yapılan:** `20261101125713_create_symptom_logs.sql`: plandaki kolonlar; `symptom` 10 anahtar (BY3.2 `SymptomType` ile aynı), `severity` 1–5 zorunlu, `note` ≤ 500, bileşik FK + cascade, `set_updated_at` trigger, indeksler `(user_id, logged_at desc)` ve (plana ek, `health_measurements` ile aynı) `(pregnancy_id, user_id)`; RLS açık, politika yok, `revoke all`. `data-model.md`: §7'deki taslak §5.8'e taşındı. ATDD `atdd/BT3.4.md`.
- **Testler:** `supabase db reset` hatasız; `supabase test db` → 176/176; geçici kısıt denemesi (işlem geri alındı) → 21/21: 10 anahtar geçerli, severity 0/6 `23514`, null `23502`, bilinmeyen/büyük harf anahtar `23514`, not 501 `23514` (500 Türkçe karakter geçer), A → B gebeliği ve olmayan gebelik `23503`, `user_id` B'ye çevrilemez `23503`, trigger, cascade, RLS açık, politika yok, `anon`/`authenticated` yetkisiz, 3 indeks.
- **Sorun / karar:** Tasarım: satır başına tek belirti (dizi kolonu yok); `other` için zorunlu not ve gelecek tarih kısıtı bilinçli olarak yok (gerekçe ATDD'de). PR'da Meyrem etiketlenir (M3.3).
- **Sıradaki:** M3.3 (Meyrem) → BT3.5

## 2026-11-01 · BT7.2 · feature/bt7-demo-verisi
- **Yapılan:** `supabase/seed.sql`: iki sentetik hesap (`ayse.demo@example.com`, `elif.demo@example.com`, yerel şifre `Demo1234!`), `auth.users` (`extensions.crypt`, `email_confirmed_at`, boş token alanları) + `auth.identities`, sabit UUID'ler. Ayşe: rıza (`2026-10-v1`), gebelik `current_date - 168` (24+0), son 10 haftada haftalık kilo 62,0 → 66,5, 3 tansiyon (biri nabızsız), geçmiş `completed` ve bir hafta sonraki `planned` randevu (14:00 TR, hatırlatma 1 gün önce), 3 soru, 5 çanta işareti. Elif: rıza, 10+0 hafta, 2 kilo. `supabase/README.md` "Demo hesapları" (yerel seed, bulutta seed yok, bulut şifreleri özel kanalda). `test/unit/seed/demo_seed_sync_test.dart`: rıza sürümü `currentConsentVersion` ile, çanta anahtarları şablonla aynı; seed'de yalnızca iki `@example.com` adresi. ATDD: `atdd/BT7.2.md`.
- **Testler:** Eşleşme testi seed yokken 3 kırmızı, sonra 3/3. `supabase db reset` hatasız (iki kez), `supabase test db` → 176/176 (seed sayımları bozmuyor). Gerçek istek (yerel Auth + REST) iki reset'te de 15/15: yanlış şifre `invalid_credentials`, iki hesap giriş yapıyor, Ayşe'nin profil/rıza, 24+0 hafta, 10+3 ölçüm, geçmiş/yaklaşan randevu, 3 soru, 5 işaret; Elif beş tabloda yalnızca kendi satırını görüyor. `flutter analyze` temiz, `flutter test` → 445/445.
- **Sorun / karar:** Karar notu: plan BT7.2'yi BT6.1'e bağlıyor; gerekli bütün tablolar ve politikalar `main`'de olduğu için erken yapıldı (başkasının görevi devralınmadı). Şema hafta 6'ya kadar değişirse seed BT6.1'de yeniden denenir. "Seed'de gerçek veri yok" ölçütü Meyrem'in onayını bekliyor; PR onaydan önce birleştirilmez.
- **Sıradaki:** Meyrem onayı → PR birleştir; BT7.1 kurulum rehberi taslağı
## 2026-11-01 · BT3.K (hazırlık) · chore/bt3k-kontrol
- **Yapılan:** BT3.3 (#89) birleşti, `[x]`. Hafta 3 özeti: BT3.1, BT3.2, BT3.3 `[x]`; BT3.M `[-]` (#76 içinde). `main` üzerinde `supabase db reset` + `supabase test db` → 176/176; `flutter analyze` temiz, `flutter test` → 475/475. `supabase migration list --linked`: bulutta 6 migration var, 8'i eksik (`create_health_measurements`, `create_appointments`, `create_appointment_questions`, `create_checklist_progress`, `rls_health_measurements`, `rls_appointments`, `rls_appointment_questions`, `rls_checklist_progress`); hafta 4 tabloları da `main`'de olduğu için birlikte uygulanacak.
- **Testler:** yukarıda.
- **Sorun / karar:** Bulut `db push` kural gereği Büşra Tıraş'ın elle, `main`'den, önce `--dry-run` ile yaptığı adım; yapılınca "bulut güncel" ölçütü işaretlenir. BT3.4/BT3.5 (paket S) kararı 4 Kasım'da (Gamze); karar gelene kadar "hafta 3 maddeleri" ölçütü açık.
- **Bulut:** Büşra Tıraş `main`'den `--dry-run` sonrası `db push` yaptı; `supabase migration list --linked` → Local ve Remote 14/14 aynı.
- **Sıradaki:** S kararı (4 Kasım) sonrası BT3.K'yi kapat; BT4.2 (BT4.M bekleniyor)

## 2026-11-01 · BT3.3 · feature/bt3-olcum-ekranlari
- **Yapılan:** GC3.1 (#87) birleşti; ölçüm ekranları bağlandı. `measurement_filter.dart` (`MeasurementFilter`, `==`/`hashCode`, varsayılan "Son 30 gün"); `measurements_controller.dart` (`measurementsProvider` family: aktif gebelik yoksa boş, `rangeBounds` ile gebelik başı = TDT − 280 gün; `measurementProvider(id)`); `measurement_form_controller.dart` (`save` create/update, `delete`, başarıda listeyi yeniler); `measurement_list_screen.dart` (`/takip`, silme hatasında SnackBar) ve `measurement_form_screen.dart` (`/takip/yeni`, `/takip/:id`, kayıt yoksa "Ölçüm bulunamadı."); router'da `/takip` alt rotaları. Repository'ye `fetch(id)` (`maybeSingle`, yoksa `null`) ve fake'e karşılığı eklendi. ATDD `atdd/BT3.3.md`.
- **Testler:** `measurements_controller_test.dart` (9), `measurement_list_screen_test.dart` (8), `measurement_form_screen_test.dart` (5), `measurement_route_test.dart` (2); `flutter analyze` temiz, `flutter test` → 475/475; format, log, `DateTime.now()`, Supabase import, tasarım kapıları temiz. Gerçek istek (geçici dosya, commit'lenmedi, iki `@test.com` kullanıcı): `fetch` kendi kaydını yerel saatle döner, B için ve olmayan id için `null`; kilo 500 → `23514` → `ValidationFailure` ve kullanıcı mesajı; oturumsuz `fetch` veri döndürmez → 3/3.
- **Sorun / karar:** Karar notu: düzenlemede kayıt her zaman `fetch(id)` ile getirilir (plan "listeden bul, yoksa fetch"); tek yol daha basit ve derin bağlantıda da çalışır. Ekranlar yönlendirmeyi router callback'leriyle yapar (`PregnancyEditScreen` kalıbı). `app_smoke_test.dart` "Takip → Yakında" bekliyordu; Takip artık gerçek ekran olduğu için yer tutucu denetimi Randevular sekmesine alındı (test amacı aynı).
- **Sıradaki:** BT3.K

## 2026-11-01 · Gerçek istek denemesi: BT3.3 ölçütü + BT4.3 · feature/bt4-hazirlik-verisi
- **Yapılan:** M3.1 (#79) ve M4.1 (#82) birleşti; `main` dala alındı. `supabase db reset` sonrası uygulamanın kendi repository sınıfları (`MeasurementRepository`, `ChecklistRepository`, `PregnancyRepository`) geçici bir test dosyasıyla yerel Supabase'e (127.0.0.1) iki sentetik `@test.com` kullanıcıyla çalıştırıldı; dosya commit'lenmedi, sonra `db reset`. Ölçüm (9/9): dört tür eklenir ve `measured_at` azalan döner, yerel saat korunur; tür ve tarih filtresi; 104 satırda varsayılan limit 100, `limit: 3` → 3; tür değişince eski değer `null`; B, A'nın kaydını göremez, güncelleyemez ve silemez (`UnauthorizedFailure`, A'nın satırı yerinde); A → B'nin gebeliği `ValidationFailure` (`23503`); kilo 19 `ValidationFailure` (`23514`); kendi kaydı silinir, ikinci silme `UnauthorizedFailure`; oturumsuz `UnauthorizedFailure` (`42501`). Hazırlık listesi (6/6): şablon yüklenir; aynı madde iki kez işaretlenir, hata yok, tek satır; iki kez kaldırma hata vermez; B, A'nın işaretlerini göremez, kaldırma denemesi A'nın satırını silmez; A → B'nin gebeliği `23503`, geçersiz anahtar `23514`; oturumsuz `42501`. BT3.3'ün veritabanı ölçütü ve BT4.3'ün "aynı madde iki kez" ölçütü `[x]` yapıldı.
- **Testler:** `supabase test db` → 176/176; gerçek istek denemesi 15/15.
- **Sorun / karar:** `flutter_test` bağlaması HTTP isteklerine sahte 400 döndürüyor; deneme dosyasında `HttpOverrides.global = null` ile kapatıldı (yalnızca geçici dosyada). BT3.3'ün ekranları GC3.1'i (Gamze, açık) bekliyor; diğer üç ölçüt açık.
- **Sıradaki:** #83 (BT4.3) birleştir; GC3.1 birleşince BT3.3 ekranları

## 2026-11-01 · BT4.3 (devralındı) · feature/bt4-hazirlik-verisi
- **Yapılan:** BT4.3 #75 ile Büşra Yaşar'a geçmişti; o başlamadığı ve görev M4.1'i beklerken ANA-PLAN §2.1'e göre devralındı. Dal #75 öncesinde yazılmıştı (`50ca69a`): `lib/features/checklist/domain/checklist.dart` (`ChecklistTemplate.fromJson`, `mergeChecklist`, `progressOf`), `data/checklist_repository.dart` (`loadTemplate`, `fetchCompletedKeys` yalnızca `item_key` + `limit(200)`, `mark` `23505`'i yutar, `unmark` tekrarlanabilir; `guardSupabase`, `user_id` yok), `presentation/checklist_providers.dart` (`checklistTemplateProvider`, `checklistProvider`, `checklistProgressProvider`), `test/fake/fake_checklist_repository.dart`. `main` dala birleştirildi; ATDD kural gereği `busra-yasar/atdd/BT4.3.md`'ye taşındı; Büşra Yaşar'ın planında satıra devralma notu yazıldı, `[~]`, "şablon kopyalanmıyor" ölçütü `[x]`.
- **Testler:** `merge_checklist_test.dart` (5), `checklist_template_test.dart` (2, gerçek şablon), `checklist_providers_test.dart` (4); kod yokken kırmızı (dosya yok), sonra yeşil. `main` birleştirildikten sonra `flutter analyze` temiz, `flutter test` → 442/442; log, `select('*')`, `DateTime.now()`, tasarım kapıları temiz.
- **Sorun / karar:** Karar notu: `unmark` 0 satırda hata vermez (istenen durum "işaretsiz" zaten sağlanmış). "Aynı madde iki kez" ölçütü gerçek istekle (`23505`) M4.1 birleşince denenecek; PR o zamana kadar birleştirilmez.
- **Sıradaki:** M3.1 (#79) birleşince BT3.3 veritabanı denemeleri; M4.1 sonrası BT4.3 gerçek istek denemesi

## 2026-11-01 · BT3.M kapanışı · feature/bt3-olcum-modeli
- **Yapılan:** Model ve testi (`measurement.dart`, `measurement_test.dart`) BT3.2 ile (#76) `main`'e girdi; Meyrem #78'de BT3.M'yi `[-]` yaptı ve `atdd/BT3.M.md`'yi `main`'e aldı. #80 dalına `main` birleştirildi; plan ve ATDD `main`'deki hâliyle bırakıldı, kod farkı yok. Bu PR yalnızca bu günlük girdisini getirir.
- **Testler:** `flutter analyze` temiz; `flutter test` → 423/423.
- **Sorun / karar:** Karar notu: `feature/bt4-hazirlik-verisi` (BT4.3) dalı #75 öncesinde, görev hâlâ bende görünürken yazıldı (`50ca69a`); görev artık Büşra Yaşar'ın. Dal o cevap verene kadar olduğu gibi bekliyor. #76 M3.1'den önce birleşti; repository'nin gerçek istek denemesi BT3.3 ölçütü oldu.
- **Sıradaki:** M3.1 (#79) birleşince gerçek istek denemesi; BT3.3

## 2026-11-01 · BT3.2 sadeleştirme · feature/bt3-olcum-verisi
- **Yapılan:** `main` (#75) dala birleştirildi; plan çakışmasında `main`'in yeni yapısı (BT3.M ayrı, BT3.2 bağımlılığı BT3.M + M3.1 + BY3.1) korundu, BT3.2 `[~]` ve iki ölçüt `[x]` kaldı. ATDD BT3.2 yalnızca repository, yazma gövdesi ve fake'e daraltıldı; model ölçütleri `atdd/BT3.M.md`'ye yönlendirildi. Model dosyası ve testi bu dalda BT3.M dalıyla birebir aynı; BT3.M birleşince PR farkından kendiliğinden düşer.
- **Testler:** Kod değişmedi; `flutter analyze` temiz, `flutter test` → 423/423. Dalın BT3.M dalına göre kod farkı yalnızca `measurement_repository.dart`, `fake_measurement_repository.dart`, `measurement_write_json_test.dart`.
- **Sorun / karar:** PR sırası: önce BT3.M, sonra (M3.1 ve gerçek istek denemesinden sonra) BT3.2.
- **Sıradaki:** BT3.M birleşince bu dala `main` birleştir; M3.1 sonrası gerçek istek denemesi

## 2026-11-01 · BT3.2 · feature/bt3-olcum-verisi
- **Yapılan:** `lib/features/measurements/domain/measurement.dart` (`fromJson`: `measured_at` → `toLocal`, `weight_kg` `num` → `double`, tür ve kan şekeri bağlamı `fromDb` ile; bilinmeyen değer `ArgumentError`). `data/measurement_repository.dart`: kolonlar açık; `list` (tür, `from`/`to` UTC ISO, `measured_at` azalan, varsayılan 100), `create` (`user_id` yok, `pregnancy_id` gövdede), `update`/`delete` (`.select('id')`; 0 satır → `UnauthorizedFailure`), hepsi `guardSupabase` içinde; `@visibleForTesting static toWriteJson` (türe ait olmayan kolonlar açıkça `null`, tansiyonda isteğe bağlı nabız). `measurementRepositoryProvider`; `test/fake/fake_measurement_repository.dart` (`implements`, `errorToThrow`, `gate`, aynı yazma gövdesiyle). `main` dala birleştirildi (günlük çakışması iki girdi korunarak çözüldü). ATDD güncellendi.
- **Testler:** Yeni `measurement_test.dart` (8) ve `measurement_write_json_test.dart` (8), kod yazılmadan önce kırmızıydı (dosya yok), sonra yeşil; `flutter analyze` temiz; `flutter test` → 423/423; log, `select('*')`, `DateTime.now()`, Supabase import kapıları temiz.
- **Sorun / karar:** M3.1 (GRANT ve politikalar) birleşmedi; `authenticated` için tablo hâlâ kilitli olduğundan gerçek istek denemesi (list/sıra/limit/filtre, update 0 satır, B'nin gebeliği → `23503`) yapılamadı. PR açılır ama M3.1 birleşip gerçek istek denemesi geçene kadar birleştirilmez.
- **Sıradaki:** M3.1 sonrası gerçek istek denemesi ve birleştirme; ardından BT4.2/BT4.3 model hazırlığı

## 2026-11-01 · Plan: Gülbahar devri · docs/bt-gulbahar-devri
- **Yapılan:** Gülbahar gruptan ayrıldı; 15 açık görevi için dağıtım önerisi hazırlandı ve Meyrem onayladı (Gamze: GC3.2, GC4.2, GC7.2 · Büşra Tıraş: GC6.1 · Büşra Yaşar: GC3.1, GC4.1, GC5.1, GC6.2, GC7.1 · Meyrem: GC4.3, GC5.2, GC7.3; GC3.K, GC4.K, GC5.K, GC6.K, GC7.K `[-]`). Planıma GC6.1 (Arayüz cilası) aynı kimlik ve dal adıyla hafta 6'ya eklendi; BT6.K'nin bağımlılığına GC6.1 eklendi.
- **Testler:** Yok (yalnızca plan).
- **Sorun / karar:** Karar notu: görev kimlikleri değiştirilmedi, çünkü diğer planlar GC kimliklerine bağımlılık olarak bakıyor. Diğer planlar, Gülbahar'ın planı ve ANA-PLAN §7–§8 (tema/ortak bileşen sahibi Büşra Yaşar, içerik ve BY gözden geçiricisi Meyrem) kural 11 gereği Meyrem tarafından güncellenecek.
- **Sıradaki:** BT3.2 (M3.1 birleşince)

## 2026-10-29 · BT3.2 hazırlık · feature/bt3-olcum-verisi
- **Yapılan:** Planda BT4.1 `[x]` (#67 birleşti). M3.1 ve BY3.1 beklenirken `atdd/BT3.2.md` taslağı yazıldı: model `fromJson` (`toLocal`, `num` → `double`, bilinmeyen tür/bağlam → `ArgumentError`), yazma gövdesi (türe ait olmayan kolonlar açıkça `null`, UTC ISO, `user_id` yok), `list` (≤ 100, `measured_at` azalan, filtreler), `update`/`delete` 0 satır → `UnauthorizedFailure`, hata eşlemesi ve test eşlemesi. Kod yazılmadı.
- **Testler:** Yok (yalnızca belge).
- **Sorun / karar:** Karar notu: yazma gövdesi testten erişilebilsin diye `@visibleForTesting static toWriteJson` olacak (plan `_toWriteJson` diyor). `MeasurementInput` (BY3.1) ve M3.1 GRANT'ları birleşince ATDD kontrol edilip gerekirse güncellenecek.
- **Sıradaki:** BT3.2 (M3.1, BY3.1 birleşince)

## 2026-10-29 · BT4.1 · feature/bt4-randevu-tablolari
- **Yapılan:** Üç migration (data-model §5.4–5.6 ile birebir): `20261029201244_create_appointments.sql` (bileşik FK → `pregnancies`, `appointments_id_user_unique`, indeks `(user_id, scheduled_at)`, `updated_at` trigger'ı), `20261029201246_create_appointment_questions.sql` (bileşik FK `(appointment_id, user_id) → appointments`, indeks `(appointment_id, position)`, trigger), `20261029201248_create_checklist_progress.sql` (yalnızca `id`, `created_at`; `unique (pregnancy_id, list_key, item_key)`; trigger yok). Üçünde RLS açık ve kilitli (GRANT yok). Planda BT2.K `[x]` yapıldı (#66 birleşti). ATDD: `atdd/BT4.1.md`.
- **Testler:** `supabase db reset` hatasız; `supabase test db` → 42/42 (`010-rls-enabled` yeni tabloları da kapsıyor); `flutter analyze` temiz; `flutter test` → 362/362. Yerelde geri alınan işlemle elle denendi, 35/35: RLS açık, `anon`/`authenticated` yetkisi 0, `authenticated`/`anon` → `42501`; yalnız boşluk/121 karakter başlık, sınır aşan `doctor_name`/`location`/`notes`/soru/`answer_note`, geçersiz `status`, hatırlatma -1 ve 10081, geçersiz `list_key`/`item_key`, 65 karakter `item_key` → `23514`; 120 karakter başlık ve 10080 dakika geçer; A'nın randevusu/işareti B'nin gebeliğine, B'nin sorusu A'nın randevusuna → `23503`; aynı madde iki kez → `23505`; varsayılanlar (`planned`, `false`, `0`, `completed_at`) doğru; iki trigger çalışıyor; randevu silinince sorular, gebelik silinince randevu ve işaretler siliniyor.
- **Sorun / karar:** Karar notu: `checklist_progress` için plan ve data-model ek indeks istemiyor; `unique (pregnancy_id, list_key, item_key)` kısıtının indeksi gebeliğe göre okumayı karşılıyor. Buluta uygulama BT4.K'de, M4.1 politikalarıyla birlikte.
- **Sıradaki:** PR'da Meyrem'i etiketle (M4.1); BT3.2 (M3.1, BY3.1 bekleniyor)

## 2026-10-29 · BT2.K elle deneme · chore/bt2k-kontrol
- **Yapılan:** Hafta 1'den açık kalan üç arayüz ölçütü gerçek Android cihazda, yerel Supabase'e karşı elle denendi ve hepsi geçti: sentetik `ayse.demo@example.com` ile kayıt → rıza → başlangıç formu → ana sayfada gebelik haftası; profilde ad "Ayşe Demo" yapılıp kaydedildi, çıkış ve tekrar girişten sonra ad korundu; yanlış şifrede "E-posta veya şifre hatalı." göründü; şifremi unuttum akışında kod Mailpit'ten (127.0.0.1:54324) alındı, şifre yenilendi, yeni şifreyle giriş yapıldı. BT1.4'teki iki ölçüt ve BT1.5'teki ad kalıcılığı ölçütü `[x]` yapıldı.
- **Testler:** Elle deneme (gerçek cihaz); kod değişmedi, otomatik test sonuçları bir önceki girdideki gibi.
- **Sorun / karar:** Yok. `.env.local.json` cihaz için yerelde değiştirildi; dosya commit'lenmez.
- **Sıradaki:** BT2.K PR'ını birleştir, BT3.1 PR'ı

## 2026-10-29 · BT2.K · chore/bt2k-kontrol
- **Yapılan:** Hafta 2 özeti: BT2.1–BT2.3 `main`'de `[x]`; F görevi gerekmedi. Bulut: `supabase migration list --linked` → 6/6 yerel = uzak (`create_pregnancies`, `rls_pregnancies` BT1.6'da uygulanmıştı). Hafta 1'den açık kalan elle denemeler için yerel Supabase'e, uygulamanın kullandığı Auth/REST uç noktalarıyla gerçek istek atıldı (sentetik `@test.com` kullanıcı, sonra `db reset`): 20/20 geçti — kayıt oturum açar; yanlış şifre `invalid_credentials`; giriş; çıkış ve çıkış sonrası eski oturum yenilenemez; kayıtta profil ve ad oluşur; ad güncellemesi yeni oturumda kalıcı; 51 karakter `23514`; gebelik `user_id` gönderilmeden oluşur; ikinci aktif `23505`; tarih düzenleme kalıcı; sonlandırınca aktif gebelik kalmaz; Mailpit'te "Yanıbaşı şifre sıfırlama kodun" konulu e-postada 6 haneli kod; hatalı kod `403`; doğru kodla oturum, yeni şifre kaydı, eski şifre reddedilir, yeni şifreyle giriş. BT2.3 "düzenleme kalıcı" ölçütündeki "gerçek veritabanında denenmedi" notu güncellendi.
- **Testler:** `supabase db reset && supabase test db` → 42/42; `flutter analyze` temiz; `flutter test` → 354/354.
- **Sorun / karar:** Bu makinede Android emülatörü (AVD) yok; `flutter devices` yalnızca Chrome/Edge. `.env.local.json` `127.0.0.1` gösteriyor (emülatör için `10.0.2.2` gerekir). Bu yüzden BT1.4 (kayıt/giriş/çıkış, kodla sıfırlama) ve BT1.5 (ad kalıcı) ölçütleri veri katmanında doğrulandı ama arayüzde elle denenmedi; kutular arayüz denemesine kadar açık.
- **Sıradaki:** Arayüzde elle deneme (cihaz veya emülatör), sonra BT3.K hazırlığı

## 2026-10-29 · BT3.1 · feature/bt3-olcum-tablosu
- **Yapılan:** `supabase/migrations/20261029173051_create_health_measurements.sql`: plandaki tablo aynen (data-model §5.3 ile birebir; tansiyonda `pulse_bpm` isteğe bağlı), iki indeks, `updated_at` trigger'ı, RLS açık ve kilitli (GRANT yok). `test/unit/measurements/measurement_limits_sync_test.dart`: beş aralık ve not sınırı `MeasurementLimits` (G3.1) ile aynı mı. ATDD: `atdd/BT3.1.md`.
- **Testler:** `supabase db reset` hatasız; `supabase test db` → 42/42; eşleşme testi migration yokken 7 kırmızı, varken 8/8; `flutter test` → 362/362; `flutter analyze` temiz. Yerelde geri alınan işlemle elle denendi: RLS açık, `anon`/`authenticated` yetkisi 0; geçerli kilo, tansiyon+nabız, kan şekeri girildi; kilo 19, sistolik = diyastolik, kilo+nabız, bağlamsız şeker, 501 karakter not → `23514`; A'nın ölçümü B'nin gebeliğine → `23503`; gebelik silinince ölçümler silindi.
- **Sorun / karar:** Yok. M3.1 (Meyrem) bu PR birleşince başlar; BT3.2 M3.1'i bekler. Buluta uygulama BT3.K'de.
- **Sıradaki:** BT2.K

## 2026-10-29 · Plan durum denetimi · feature/bt1-f1-router-ekranlari
- **Yapılan:** BT0.1–BT2.3 alt kabul ölçütleri gözden geçirildi; üst maddesi `[x]` olup kutusu boş kalan ve komutla kanıtlanan 12 ölçüt işaretlendi: BT0.1 (Flutter 3.47.7, `core.hooksPath`, Docker 29.9.1 / Supabase CLI 2.122.0, PR #4), BT1.1 (`supabase start`/`db reset` hatasız, `config.toml` `enable_confirmations = false`, README'de bütün komutlar, `.env.local.json` izlenmiyor), BT1.3 (`auth/presentation`'da `supabase_flutter` yok, `e.message`/`toString()` kullanıcıya gitmiyor), BT1.4 (yanlış şifre mesajı `sign_in_screen_test`), BT1.5 (51 karakter: `profile_screen_test` + pgTAP `23514`).
- **Testler:** `main` (cf94059) üzerinde `flutter analyze` temiz, `flutter test` → 352/352; `supabase db reset && supabase test db` → 42/42; `supabase migration list --linked` → 6/6 yerel = uzak.
- **Sorun / karar:** Açık bırakılanlar (elle deneme gerekir): BT1.4 "yerel Supabase'e karşı kayıt/giriş/çıkış" ve "şifre sıfırlama kodla"; BT1.5 "ad değişikliği kalıcı" (BT1.F1 birleşince gerçek veritabanında denenecek). Üçü BT2.K'de emülatörde denenecek.
- **Sıradaki:** BT1.F1 birleştir, BT2.K

## 2026-10-29 · BT1.F1 · feature/bt1-f1-router-ekranlari
- **Yapılan:** `router.dart`: `/giris`, `/kayit`, `/sifre-sifirla`, `/profil` artık `SignInScreen`, `SignUpScreen`, `ResetPasswordScreen`, `ProfileScreen` kullanıyor; özel kopyalar (`_SignInRoute`, `_SignUpRoute`, `_ResetPasswordRoute`, `_ProfileRoute`) ve kullanılmayan import'lar silindi. `ProfileScreen`'e `onEditPregnancy` → `/profil/gebelik` eklendi (kopyada vardı, ekranda yoktu). Böylece profilde ad kaydı ve rızayı geri alma uygulamada çalışıyor; şifre sıfırlamada `codeSent` plandaki gibi `step != enterEmail`. ATDD: `atdd/BT1.F1.md`.
- **Testler:** Yeni `test/widget/app/profile_route_test.dart` (2; ad kaydı testi değişiklikten önce kırmızıydı); `flutter test` → 354/354 geçti; `flutter analyze` temiz; `supabase/` değişmedi.
- **Sorun / karar:** Karar notu: giriş ve kayıt ekranları başarıda `context.go('/ana-sayfa')` da çağırıyor; yönlendirme (G1.4/G2.2) gerekirse `/riza` veya `/baslangic`'a çevirir, akış testleri bunu doğruluyor. `router.dart` Gamze'nin dosyası; PR'da Gamze gözden geçirsin.
- **Sıradaki:** BT2.K

## 2026-10-29 · BT1.K · chore/bt1k-kontrol
- **Yapılan:** Hafta 1 özeti: BT0.1, BT1.1–BT1.6 `main`'de. BT1.6 bulut adımlarını Büşra elle yaptı (`supabase db push`); `supabase migration list --linked` → 6/6 migration yerel = uzak (Hafta 2'nin `create_pregnancies` ve `rls_pregnancies` dahil). BT1.6 `[x]`. Eksik için `BT1.F1 — Router'ı ekran dosyalarına bağlama` eklendi.
- **Testler:** `supabase db reset && supabase test db` → 42/42; `flutter analyze` temiz; `flutter test` → 352/352 geçti.
- **Sorun / karar:** `/giris`, `/kayit`, `/sifre-sifirla`, `/profil` rotaları BT1.4/BT1.5 ekranlarını değil `router.dart` içindeki kopyaları kullanıyor; profilde ad kaydı çalışmıyor (BT1.5 ölçütü "ad değişikliği kalıcı" uygulamada karşılanmıyor). BT1.F1'de düzeltilecek.
- **Sıradaki:** BT1.F1

## 2026-10-29 · BT1.6 · docs/bt1-bulut-proseduru
- **Yapılan:** `supabase/README.md` → "Buluta gönderme" bölümü: kurallar (yalnızca Büşra Tıraş / yedek Gamze, yalnızca `main`'den, önce `--dry-run`, bulutta elle şema değişikliği yok, şifre ve `.env.demo.json` repoya girmez), adımlar (`login`, `link`, `migration list --linked`, `db push --dry-run`, `db push`, Dashboard kontrolü, `.env.demo.json` ile kayıt denemesi), ne zaman uygulanacağı.
- **Testler:** Yalnızca belge değişti; `lib/`, `test/`, `supabase/migrations/` değişmedi.
- **Sorun / karar:** Buluta uygulama (adım 2–6) henüz yapılmadı: `supabase login` tarayıcı ister, veritabanı şifresi Gamze'den alınacak. `migration list --linked` kabul ölçütü açık; push sonrası işaretlenecek.
- **Sıradaki:** BT1.6 adım 2–6 (bulut), sonra BT1.K

## 2026-10-27 · BT2.3 · feature/bt2-baslangic-formu
- **Yapılan:** `OnboardingScreen` (ad değiştiyse `updateDisplayName`, sonra `create`), `PregnancyEditScreen` (`showNameField: false`, "Kaydet" → `updateDates` → `/profil`; "Gebelik takibini sonlandır" → `end_pregnancy_dialog.dart`: Doğum gerçekleşti / Takibi sonlandır / Vazgeç), router'da `/baslangic` ve `/profil/gebelik`, profilden "Gebelik bilgilerini düzenle" bağlantısı. Demo galerisine başlangıç formu, gebelik düzenleme ve sonlandırma eklendi. ATDD: `atdd/BT2.3.md`. Meyrem'in isteğiyle Claude Code yaptı.
- **Testler:** `flutter test` → 343/343 geçti (yeni: `onboarding_screen_test.dart` 6, `pregnancy_edit_screen_test.dart` 7, `pregnancy_flow_test.dart` 5 — gerçek `pregnancyGateProvider` ile uçtan uca; galeri testleri); `flutter analyze` temiz; `supabase/` değişmedi.
- **Sorun / karar:** Karar notu: ad kaydı başarılıysa ama gebelik kaydı başarısızsa form açık kalır ve hata görünür (ad kalıcı). Karar notu: düzenleme ekranı gönderim sırasında formu korumak için son bilinen gebeliği tutar. Açılışta gebelik yüklenirken konum `/acilis`'a düştüğü için derin bağlantı `/ana-sayfa`'ya döner (G2.2 davranışı). Bilinen eksik: `_ProfileRoute.onSaveDisplayName` router'da hâlâ boş (profildeki ad kaydı çalışmıyor, BT1.5 `ProfileScreen` router'a bağlanmamış). Gerçek Supabase'e karşı ve cihazda elle denenmedi.
- **Sıradaki:** BT2.K

---

## 2026-10-26 · BT2.2 · feature/bt2-gebelik-verisi
- **Yapılan:** `Pregnancy` modeli, `PregnancyRepository` (`fetchActive`, `create`, `updateDates`, `end`), `ActivePregnancyController` ve `FakePregnancyRepository`; ATDD `atdd/BT2.2.md`. Büşra Tıraş'ın yerine Meyrem'in isteğiyle yapıldı.
- **Testler:** `flutter test` → 201/201 geçti (yeni: `pregnancy_test.dart` 5, `active_pregnancy_controller_test.dart` 9); `flutter analyze` → No issues found; `dart format` temiz. `supabase/` değişmedi.
- **Sorun / karar:** Karar notu: sahte repository planda `test/fakes/` yazıyor ama mevcut klasör `test/fake/`; ona uyuldu. Karar notu: oturum yoksa controller `null` döner (`ProfileController` gibi). Karar notu: testte `ProviderContainer(retry: (_, _) => null)`; Riverpod 3 hatalı sağlayıcıyı varsayılan olarak yeniden denediği için hata testi zaman aşımına düşüyordu. Gerçek `PregnancyRepository` Supabase ister, `end(status: active)` → `ArgumentError` dalı yalnızca kodla doğrulandı.
- **Sıradaki:** BT2.3 (BY1.1, G2.2 bekliyor)

## 2026-10-26 · BT2.1 · feature/bt2-pregnancies-tablosu
- **Yapılan:** `create_pregnancies` migration'ı kod-kaliplari §9'dan aynen (kısıt adları dahil). Büşra Tıraş'ın yerine Meyrem'in isteğiyle yapıldı.
- **Testler:** `supabase db reset` temiz; `supabase test db` → 24/24 geçti; katalog sorgusu: RLS açık, `anon`/`authenticated` için GRANT yok.
- **Sorun / karar:** Yok. Buluta uygulama BT2.K'de.
- **Sıradaki:** BT2.2 (M2.1 bekliyor)

---
## 2026-10-26 · BT1.3 · feature/bt1-auth-testleri
- **Yapılan:** BT1.3 kodu 23 Ekim'de yazılıp #8 ile birleşmişti ama görev dosyasındaki üç test dosyası eksikti. Eksik testler eklendi (`auth_error_mapper_test.dart`, `auth_controller_test.dart`, `password_reset_controller_test.dart`). Testleri yazarken bulunan hatalar düzeltildi: mapper'daki kopya `AppFailure` sınıfları kaldırıldı, "veyaşifre" yazım hatası düzeltildi, repository metotları `guardSupabase` kullanıyor, `resendCode()` eklendi, fake repository genişletildi. PR #12 açıldı. PR #7 `main` ile güncellendi.
- **Testler:** `flutter test` → 85/85 geçti; `supabase test db` → bu görevde veritabanı değişikliği yok
- **Sorun / karar:** Kod testsiz birleştiği için testler ayrı PR ile eklendi. Plan fake dosyası için `test/fakes/` diyor, repoda `test/fake/` kullanılıyor; repodaki klasör korundu.
- **Sıradaki:** BT1.4

## 2026-10-23 · BT1.2 · feature/bt1-profiles-tablosu
- **Yapılan:** `set_updated_at` ortak fonksiyonu ve `profiles` tablosu migration olarak yazıldı; kayıt anında profil oluşturan `handle_new_user` trigger'ı eklendi; tablo RLS açık ve anon/authenticated yetkisi kapalı bırakıldı. PR #7 açıldı, Meyrem etiketlendi.
- **Testler:** `flutter test` → 1/1 geçti; `supabase db reset` → hatasız; `supabase test db` → henüz test yok (pgTAP testlerini Meyrem M1.2'de yazıyor)
- **Sorun / karar:** BT1.2, BT1.1'e bağlı olduğu için BT1.2 dalı BT1.1 dalından açıldı; PR #7 iki görevin kayıtlarını birlikte içeriyor.
- **Sıradaki:** BT1.3

## 2026-10-20 · BT1.1 · feature/bt1-supabase-yerel
- **Yapılan:** `supabase init` yapıldı; `config.toml` düzenlendi (project_id, Postgres 17, şifre uzunluğu 8, e-posta doğrulaması kapalı, 6 haneli kod); `recovery.html` şablonu ve `seed.sql` eklendi; yerel Supabase çalıştırıldı.
- **Testler:** `flutter test` → 1/1 geçti; `supabase db reset` → hatasız; `supabase test db` → henüz test yok
- **Sorun / karar:** Karar notu: `supabase/README.md` 25 Ekim'de, görev tarihinden sonra eklendi.
- **Sıradaki:** BT1.2

## 2026-10-19 · BT0.1 · chore/busra-tiras-baslangic
- **Yapılan:** Git, Flutter 3.47.6, Docker Desktop ve Supabase CLI 2.121.0 kuruldu. Repo klonlandı, `core.hooksPath` ayarlandı, `.env.local.json` oluşturuldu.
- **Testler:** `flutter test` → 1/1 geçti; `supabase test db` → henüz test yok; `docker info` ve `supabase --version` çalışıyor.
- **Sorun / karar:** Flutter sürümüm 3.47.6, planda 3.47.7 yazıyor; testler geçiyor, sürüm geçişi için Gamze'ye soracağım.
- **Sıradaki:** BT1.1

## 2026-10-23 · BT1.2 · feature/bt1-profiles-tablosu
- **Yapılan:** `set_updated_at` ortak fonksiyonu ve `profiles` tablosu migration olarak yazıldı; kayıt anında profil oluşturan `handle_new_user` trigger'ı eklendi; tablo RLS açık ve anon/authenticated yetkisi kapalı bırakıldı. PR #7 açıldı, Meyrem etiketlendi.
- **Testler:** `flutter test` → 1/1 geçti; `supabase db reset` → hatasız; `supabase test db` → henüz test yok (pgTAP testlerini Meyrem M1.2'de yazıyor)
- **Sorun / karar:** BT1.2, BT1.1'e bağlı olduğu için BT1.2 dalı BT1.1 dalından açıldı; PR #7 iki görevin kayıtlarını birlikte içeriyor. Karar notu: G0.4 listesindeki `profiles` için `drop_legacy_tables` eklendi (gözden geçirme düzeltmesi, Meyrem ile birlikte).
- **Sıradaki:** BT1.3

## 2026-10-20 · BT1.1 · feature/bt1-supabase-yerel
- **Yapılan:** `supabase init` yapıldı; `config.toml` düzenlendi (project_id, Postgres 17, şifre uzunluğu 8, e-posta doğrulaması kapalı, 6 haneli kod); `recovery.html` şablonu ve `seed.sql` eklendi; yerel Supabase çalıştırıldı. `supabase/README.md` 25 Ekim'de eklendi.
- **Testler:** `flutter test` → 1/1 geçti; `supabase db reset` → hatasız; `supabase test db` → henüz test yok
- **Sorun / karar:** Yok
- **Sıradaki:** BT1.2

## 2026-10-19 · BT0.1 · chore/busra-tiras-baslangic
- **Yapılan:** Git, Flutter 3.47.6, Docker Desktop ve Supabase CLI 2.121.0 kuruldu. Repo klonlandı, `core.hooksPath` ayarlandı, `.env.local.json` oluşturuldu.
- **Testler:** `flutter test` → 1/1 geçti; `supabase test db` → henüz test yok; `docker info` ve `supabase --version` çalışıyor.
- **Sorun / karar:** Flutter sürümüm 3.47.6, planda 3.47.7 yazıyor; testler geçiyor, sürüm geçişi için Gamze'ye soracağım.
- **Sıradaki:** BT1.1

## 2026-10-18 · — · —
- **Yapılan:** Plan oluşturuldu (2026-10-18): [plan.md](plan.md).
- **Testler:** —
- **Sorun / karar:** Yok
- **Sıradaki:** BT0.1