# Yeni tasarım: devir notu ve karar araştırması

- **Yazan:** Claude (Meyrem Şenge adına), 2026-11-29
- **Devralacak:** frontend'de müsait olan kişi (`/durum <ad> <ID>`).
- **Önce oku:** [plan.md](plan.md) (§3 değişmeyecekler, §4 belirteçler, §5 tuzaklar), `docs/ui/tasarim-kurallari.md`, bu not.
- **Çalışma kuralı (Meyrem):** karar gerektiren işlerde **önce araştırma, sonra karar, sonra iş**. Karar bekleyen işlere başlama; aşağıdaki "Önerilen karar" Meyrem onaylayana kadar öneridir.

## 1. Ne bitti, ne kaldı

| Görev | Durum | Not |
|---|---|---|
| YT0, YT1, YT2.1, YT2.2, YT3, YT4, YT5.1, YT5.2 | **Bitti, main'de** | Her görevin ATDD'si `atdd/` altında; karar notları orada |
| YT6.1 Araçlar sekmesi ve doğuma hazırlık araçları | **Sırada (ilk iş)** | Araçlar listesi bu aşamada yalnızca **geçici** yeniden düzenlendi (aşağıda §2) |
| YT6.2 Yerel araçlar | Bekliyor | YT6.1'den sonra |
| YT6.3 Doğum planı raporda | Bekliyor | YT6.2'den sonra |
| YT7 Takip (ölçümler, belirtiler) | Bağımsız, hazır | |
| YT8 Randevular | Bağımsız, hazır | |
| YT9 Profil, gebelik bilgileri, rapor | Bağımsız, hazır | `OnboardingView` zaten gömülü takvimli; `/profil/gebelik` bunu kullanıyor |
| YT10 Su ve vitamin hatırlatıcıları | YT6.2'ye bağlı | |
| YT11 Son cila | Hepsinden sonra | |
| YT12 Health Connect ekranları | **BT7.H4'e bağlı** (Büşra Tıraş) | |
| YT.K Kontrol | Sonda | |
| YT-S0…S4 Yakınına haber ver | **Karar bekliyor** (§3.1) | |

Önerilen sıra: YT6.1 → YT7 ∥ YT8 ∥ YT9 → YT6.2 → YT6.3 → YT10 → YT11 → YT12 → YT.K.

## 2. Bilinmesi gerekenler (kod durumu)

1. **Ana sayfadan çıkanlar** (YT5.1): hazırlık listesi, doktor raporu, "Ne zaman hemen yardım almalısın?" kartı ve 112 / yakın arama. **Geçici çözüm:** `ToolsView` (Araçlar sekmesi) en üstte 112 ve "<Ad> kişisini ara" alanını, altta "Hastane çantası", "Doktor için rapor", "Ne zaman hemen yardım almalısın?" satırlarını gösteriyor (`toolInfoItems`). YT6.1 bunu PNG 29'a göre yeniden çizerken **bu girişlerin hiçbirini kaybetmemeli** (özellikle 112).
2. **Testlerde yazı tipi:** `test/flutter_test_config.dart` DM Sans ve Fraunces'ı yükler. Yoksa düzen gerçekte olduğundan geniş çıkar.
3. **Metin alanı testleri:** `AppTextField` etiketi alanın üstünde ayrı `Text`; `find.widgetWithText(TextFormField, …)` yerine `labeledField(…)` (`test/helpers/finders.dart`). Selamlama için `greetingText(ad)`.
4. **Yükleniyor testleri:** `AsyncValueView` iskelet gösterir; `find.bySemanticsLabel('Yükleniyor')`.
5. **Tarih seçimi:** başlangıç ve gebelik düzenleme formu gömülü `CalendarDatePicker` kullanır; testlerde `pickCalendarDay(tester, gün)` (`test/helpers/calendar.dart`).
6. **Yapılmayanlar (bilerek):** açılışta üç nokta nabzı; şifre "E-postanı kontrol et" ekranı (akış kod tabanlı); hafta detayında "bu hafta" kil noktası (ekran `currentWeek` almıyor); ana sayfada "3 soru hazır"; çantada "yalnızca eksikleri göster"; takvimde özet kartı ve randevu noktası; kayıt ekle düğmelerinde ölçüm türü. Hangisinin yapılacağı §3'te.
7. **CI:** `flutter` ve `database` kontrolleri çalışıyor; docs-only PR'lar da kontrolden geçiyor. Birleşme için yeşil gerekir.

## 3. Karar gerektirenler (araştırma + öneri)

### 3.1 "Yakınına haber ver": A mı B mı (YT-S0) — Meyrem + Gamze

Soru: Akıllı saat nabzı belirlenen sınırın üstünde kalırsa yakına nasıl haber verilsin?

| | A: uygulama açıkken, mesajı kullanıcı gönderir | B: arka planda otomatik SMS |
|---|---|---|
| Okuma | Uygulama ön plandayken periyodik | Uygulama kapalıyken de |
| Mesaj | SMS uygulaması mesaj yazılı açılır (`sms:` bağlantısı) | Uygulama kendisi SMS yollar |
| İzin | Ek izin yok | Health Connect arka plan okuma + `SEND_SMS` |
| Paket | Yok | WorkManager + SMS paketi |

**Araştırma bulguları**
- Health Connect'te arka planda okumak için `READ_HEALTH_DATA_IN_BACKGROUND` bildirilmeli, kullanıcı açıkça onaylamalı (istediği zaman geri alabilir); önce `FEATURE_READ_HEALTH_DATA_IN_BACKGROUND` kullanılabilirliği denetlenmeli, yoksa ön planda okumaya dönülmeli. Kaynak: [Health Connect: Read raw data](https://developer.android.com/health-and-fitness/health-connect/read-data).
- Google Play, `SEND_SMS` iznini kısıtlı izin grubunda tutuyor: uygulama varsayılan SMS/asistan uygulaması değilse manifestte bu izni bildirmesine bile izin vermiyor. Yani B, Play'e yüklenemez; yalnızca elle kurulan öğrenci APK'sında çalışır. Kaynak: [Play SMS ve Arama Kaydı izinleri politikası](https://support.google.com/googleplay/android-developer/answer/9047303), [Permissions used only in default handlers](https://developer.android.com/guide/topics/permissions/default-handlers).
- WorkManager'ın periyodik işi en az 15 dakikadır ve pil kısıtları (Doze) yüzünden zamanı garanti değildir. Kaynak: [PeriodicWorkRequest](https://developer.android.com/reference/androidx/work/PeriodicWorkRequest).
- Bilek nabzı hareketle bozulur; serbest yaşamda tek bir bileklik için ortalama mutlak yüzde hata %11,4 raporlanmış. Hamilelikte dinlenme nabzı artar (bir çalışmada 8. haftada ≈61 → 35. haftada ≈67 atım/dk) ve kişiden kişiye değişir. Bu yüzden sabit bir eşik anlamsız, eşiği kullanıcı kendi koymalı ve yanlış alarm olasılığı yüksektir. Kaynaklar: [PMC7414406](https://pmc.ncbi.nlm.nih.gov/articles/PMC7414406), [JMIR mHealth 2022;e33458](https://mhealth.jmir.org/2022/6/e33458/). Gebelerde saat alarmlarının yanlış alarm oranını ölçen bir çalışma **bulunamadı** (çıkarım, bulgu değil).

**Önerilen karar: A.** Gerekçe: ek izin ve paket yok, Q17'deki "arka plan okuması yok" kararı korunur, Play kısıtına takılmaz, yanlış alarmda gerçek kişiye otomatik SMS gitmez. B sunumda "sonraki adım" olarak anlatılır. Eşik ve süreyi kullanıcı yazar; uygulama değer önermez; mesajda değer ve konum yok.
**Karar sahibi onayı:** ☒ A ☐ B. Onaydan sonra plan §7.4'teki YT-S0 (belge görevi) → S1 → S2 → S3 → S4. YT-S0 olmadan kod yazılmaz.
**Onaylandı: Meyrem + Gamze (Büşra Tıraş bildirdi, 2026-11-29) → seçilen: A** (uygulama açıkken okuma, mesajı kullanıcı gönderir; ek izin ve paket yok).

### 3.2 Hocanın önerisi: "Riskli durumda doktora danış" (ölçüm kaydında)

Soru: Tansiyon gibi bir değer kaydedilince nötr bir "doktorunla paylaş" notu gösterilsin mi? Meyrem'in çekincesi: gebeyi endişelendirir mi?

**Araştırma bulguları**
- Gebelikte yüksek tansiyon tanımı sistolik ≥140 ve/veya diyastolik ≥90 mmHg (ACOG); ciddi aralık ≥160/110; tanı için genelde iki ayrı ölçüm gerekir (preeklampside ≥4 saat arayla). Genel erişkin eşiğini 130/80'e indiren 2017 ACC/AHA kılavuzu bile gebelikte 140/90'ı korumuş; düşük eşiğin gebelikte desteklenmediği çalışmalar var. Tek ölçüme dayalı bir not bu yüzden tanı koymaz. Kaynaklar: [PMC7096129](https://pmc.ncbi.nlm.nih.gov/articles/PMC7096129), [MSD Manual: Hypertension in Pregnancy](https://www.msdmanuals.com/professional/gynecology-and-obstetrics/pregnancy-complicated-by-disease/hypertension-in-pregnancy).
- Araştırmada Sağlık Bakanlığı Doğum Öncesi Bakım Yönetim Rehberi'ndeki eşik **doğrulanamadı**; uygulama kaynağı bu rehberdir (`danger_signs_screen.dart` zaten bunu kaynak gösteriyor). Eşiğin rehberden teyidi gerekir.

**Seçenekler:** (a) hiç yorum yok, jüriye "değerleri bilerek yorumlamıyoruz" denir; (b) tansiyon ≥140/90 iken tek nötr not; (c) tüm ölçüm kayıtlarında eşiksiz genel not ("Bu ölçümü doktorunla paylaşabilirsin").
**Önerilen karar:** şimdi (a) ya da (c); (b) yalnızca rehberden eşik doğrulanır ve içerik incelemesinden (`reviewed_by`) geçerse. Bu `content-strategy.md §5`'i değiştirir, ATDD + tehdit modeli gerekir. **Meyrem kararı:** ☒ a ☐ b ☐ c.
**Onaylandı: Meyrem + Gamze (Büşra Tıraş bildirdi, 2026-11-29) → seçilen: (a)** hiç yorum yok. Öneri "(a) ya da (c)" idi; (a) seçildi çünkü mevcut tıbbi sınır kuralıyla (`content-strategy.md §5`) aynı, içerik incelemesi ve yeni tehdit modeli gerektirmez. Jüriye: "değerleri bilerek yorumlamıyoruz; belirti formunda şiddetli belirtide tehlike işaretlerine yönlendiriyoruz."

### 3.3 Küçük tasarım kararları (YT6–YT9 öncesi, Meyrem onayı yeter)

| # | Konu | Seçenekler | Öneri |
|---|---|---|---|
| 1 | "Kayıt ekle"de Kilo/Tansiyon türü | Aynı form (şimdi) / forma `?tur=` ile tür ön seçimi (veri katmanı değişmez) | Tür ön seçimi ekle (YT7'de), küçük risk |
| 2 | Çantada "yalnızca eksikleri göster" | Atla / kalıcı olmayan filtre | Filtreyi ekle (YT11'de) |
| 3 | Ana sayfada "N soru hazır" | Atla / randevu başına soru sayısı için yeni sağlayıcı | Atla; YT8 randevu listesinde zaten soru sayısı varsa onu kullan |
| 4 | Hafta detayında "bu hafta" kil noktası | Atla / ekranda `pregnancySummaryProvider` oku | Ekle (YT11); testlerde sağlayıcı override'ı gerekir |
| 5 | Takvimde özet kartı ve randevu noktası | Atla / randevu verisini takvime bağla | YT5.2 sonrası ayrı iş (`YT5.F1`), randevu listesi sağlayıcısı kullanılır |
| 6 | Android yerel açılış rengi | Dokunma / `#2F5D50` yap | Yap (YT11, 5 dakika) |
| 7 | Rıza düğmesi "Onayla" mı "Onayla ve devam et" mi | Kod kazanır (Onayla) | Değiştirme |
| 8 | Şifre sıfırlama "E-postanı kontrol et" ekranı | Atla / ayrı başarı ekranı | Atla; akış kodla, ayrı ekran gereksiz |

**Onaylandı: Meyrem + Gamze (Büşra Tıraş bildirdi, 2026-11-29) → seçilen: her satırda "Öneri" sütunu.** 1 tür ön seçimi (`?tur=`) · 2 kalıcı olmayan "yalnızca eksikleri göster" · 3 ana sayfada atla, YT8 randevu listesinde soru sayısı · 4 hafta detayında kil nokta · 5 takvim özet kartı ve randevu noktası · 6 açılış rengi `#2F5D50` · 7 "Onayla" kalır · 8 ayrı ekran yok. 1, 2, 4, 5, 6 grup 2'de (YT5.F1 ve YT7 kalanları) yapıldı.

### 3.4 Karar sırası
1. §3.1 (YT-S0 için, Gamze ile) 2. §3.2 (hoca geri bildirimi) 3. §3.3'ten 1, 2, 4, 6 hızlı onay. Onaylananlar ilgili planın "Açık kararlar" tablosuna ve `docs/open-questions.md`'ye işlenir.

**Durum (2026-11-29):** §3'teki bütün kararlar onaylandı (Meyrem + Gamze; Büşra Tıraş bildirdi). Plan §9 ve `docs/open-questions.md` Q18'e işlendi. Bundan sonra "onay bekliyor" diye atlanan adım yok.

## 5. Devralma sonrası karar notları (Büşra Tıraş, 2026-11-29)

| Görev | Karar |
|---|---|
| YT5.F1 | Çanta: tek kategoride de bölümlü kontrol (kategori adı görünsün). |
| YT6.1 | Kasılmada "Sıfırla" liste altında ikincil düğme (durum görünümde); Araçlar listesi veri okumadığı için çanta satırında ilerleme ve doğum planında "N tercih" yok; uzun yakın adı düğmede kesilir, tam metin ipucunda. |
| YT7 | Belirti formu: uyarı metni her durumda görünür (BY3.2 AC-2), şiddet ≥ 4'te ten rengi kutu + "Tehlike işaretlerine bak ›". Ölçüm satırında değer başlığın altında (uzun değerler 360 dp / 1,3'te sağa sığmıyor); değer metni mevcut biçimiyle tek parça. Hizalı rakam (tabular) DM Sans'ta virgülü açtığı için ondalıklı değerlerde kullanılmaz. Boş listede FAB yalnızca ikon. |
| YT5.F1 (grup 2, #216) | Takvimde yalnızca yaklaşan **planlanmış** randevular nokta alır (geçmiş randevu sağlayıcısı yok; PNG'deki geçmiş noktalar çizilmedi). Randevunun haftası başlangıçtan gün farkı ÷ 7. 40. hafta düz kil kenar (kesik çizgi için özel çizim gerekir). "Yalnızca eksikler" kalıcı değil; kategoride eksik yoksa kısa metin. Açılış: `values/colors.xml` + Android 12+ için `values-v31` `windowSplashScreenBackground`. |
| YT6.1 (grup 2, #216) | Nefes ekranı açık kalır: paket yerine `MainActivity` yöntem kanalı (`yanibasi/screen`, `FLAG_KEEP_SCREEN_ON`); yeni izin yok. Tekme zaman şeridi `KickCounterState` değişikliği (veri katmanı) ister: kullanıcıya soruldu, yapılmadı. |
| YT7 (grup 2, #216) | Tür ön seçimi `?tur=<dbValue>`; bilinmeyen değer kiloya düşer. `BigValueField` yeni dosyada (`AppTextField` değişmedi); isteğe bağlı nabız ve not normal alan. `labeledField` yeni bileşeni de tanır. |
| YT8 (#217) | Koddaki metinler korundu ("İptal edildi", "Kaydet"). "Son geçenler" en çok 3 kayıt; "N soru hazır" yalnızca en yakın randevuda, sorulmamış sorular sayılır. Düzenle kalemde, İptal et/Sil "⋮" menüsünde. Detaydaki soru listesi mevcut düzende (iç kaydırmalı); kesikli "Yeni bir soru yaz" alanı YT11 cilasına. |
| YT9 (#217) | Koddaki metinler korundu ("Rapor oluştur", "Gebelik takibini sonlandır", "Son 30 gün / Gebelik başından beri"). Önizlemede "İndir" yok (indirme mekanizması yok; yeni paket/izin gerekir); ölçüm türü yanında "N kayıt" yok. Gebelik bilgilerinde "Takibi sonlandır" başlığı yazılmadı (alt sayfadaki düğmeyle karışır). Profilde ekranı olmayan satırlar (Hatırlatıcılar, Bağlı kaynaklar, Kaynaklar, Hakkında) yok. |
| YT6.1 tekme zaman şeridi | **Onaylandı: Büşra Tıraş (2026-11-29).** `KickCounterState`'e tekme saatleri eklenir; veri yalnızca telefonda (yerel depo), sunucu/migration/RLS yok. Eski kayıt (saatsiz) sorunsuz açılır: saat listesi boş başlar (birim testi). |
| YT6.1 tekme şeridi (#218) | Yapıldı: en çok 200 saat tutulur; eski kayıtta saatli tekme sayıdan azsa geri al listeyi değiştirmez. |
| YT6.2 (#218) | Acil kişi düğmesinde Türkçe ek yazılmaz (kod "kişisini ara"); yakınlık " · eşim" olarak eklenir, "Diğer" eklenmez; etiket tek yerde (`EmergencyContact.callLabel`). "Rehberden seç" yok (paket gerekir). Doğum planında "PDF olarak önizle" yok (rapor ekranı aynı işi yapar). Su kartında "Bir bardak geri al" metinli kaldı; bardaklar tek satıra sığacak boyutta. Gizlilik notları koddaki metin. |
| YT6.3 (#218) | Doğum planı rapora `ReportData.birthPlan` (soru, seçenek) + `birthPlanNote` olarak taşınır; tools domain'ine yalnızca rapor sağlayıcısında bağlanılır. Plan yüklenmediyse anahtar yok, boşsa pasif; varsayılanı "Doktor raporuna ekle". |
| YT10 (#219) | Randevu `rescheduleAll` artık `cancelAll()` değil, yalnızca günlük aralık (900000–900099) dışındaki bekleyen bildirimleri iptal eder; randevu kimliği aralığa düşerse kaydırılır. Çıkışta `cancelAll` aynen (kullanıcı değişince hepsi silinir). Zamanlayıcı `DailyNotificationPort` arayüzüyle; testler sahte port kullanır. Rota `/araclar/su` kaldı, başlık "Su takibi" koddan. Kesin alarm izni yok; bildirim yaklaşık zamanda. Cihazda bildirim denemesi elle bekliyor. |
| YT11 (#219) | `AppCard`/`IconBadge` `color` parametresi kaldırıldı; eski `color` testi plan gereği silindi. Taşma taraması 360×640 + 1,3'te 18 ekran (`yt11_tasma_test.dart`). |
| YT12 (#220) | `HealthConnectDataSource.grantedTypes()` veri katmanı eki önce soruldu, Büşra Tıraş onayladı (2026-11-30); izin istemez, yalnızca bakar. Nabızda anlık ya da dinlenme izninden biri yeter; tansiyonda iki değerin izni birlikte. "Son okuma" yalnızca an, yerel. |
| YT-S0 (#220) | Q18 zaten YT-S kararını içerdiği için yeni soru numarası açılmadı; ADR-007 "Uyarı", `mvp-scope`, `content-strategy §5` istisnası Q18'den bağlandı. |
| YT-S1…S3 (#221) | SMS adresi `encodeComponent` ile (plandaki `queryParameters` boşluğu `+` yapar). Kilit ekranında tam ekran açılış yok (`USE_FULL_SCREEN_INTENT` yeni izin). Mesaj ve düğmelerde Türkçe ek yok ("Şimdi yaz: Mehmet", "(Yanıbaşı, Ayşe)"). İzleyici `MaterialApp.router` `builder`'ında; uyarı `pendingAlertProvider` üzerinden açılır. Anahtar ve "Deneme uyarısı" yalnızca iki değer geçerli ve kişi varken etkin. Yalnızca son tetikleme anı yerelde; nabız değeri saklanmaz. |
| YT-S4 | Telefonda (SM-A245F) nabız sensörü yok ve Samsung Health'e nabız elle girilemiyor (BT7.H5'te de görüldü). Deneme gerçek nabız yerine sahte kaynakla yapılır: `HEALTH_SOURCE=fake` + `HEALTH_FAKE_HR=<bpm>` (yalnızca bu tanım verilince sahte kaynak son 15 dakikaya dakikada bir nabız örneği ekler; varsayılan kapalı, testler etkilenmez). Mesaj kendi numarasına (Büşra Tıraş, 2026-11-30). |
| YT.K, YT.F1 (#222) | Fark listesi test ortamında 360 dp çizimlerle (`docs/ui/yeni-tasarim/fark-listesi.md`); 01, 03, 04, 07, 08, 28, 35 karşılaştırılmadı (başkasının görevi ya da cihaz gerekir). YT.F1: tehlike işaretleri kartı. |
| YT.F2 | Soru listesi sayfayla birlikte kayar (iç kaydırma ve sabit yükseklik kaldırıldı); kesikli ekleme alanı (`CustomPaint`, paket yok); tek kartta ayırıcılı satırlar. Davranış ve test seçicileri aynı ("Yeni soru", "Ekle", ipuçları, onay kutusu, "Soruldu"); düzenle/sil satırın altında. Soru görünümü testinin ortamı kaydırılan sayfaya alındı (gerçek kullanım). |
| YT-S4 1. deneme (düzeltme) | Anahtar açılınca kontrol eski kuralı okuyordu (güncel değer önce okunur, kontrol bildirimden sonra başlar). Uyarı ekranı (deneme dahil) açıkken değerlendirme yapılmaz, soğuma başlamaz, ikinci ekran açılmaz. Anahtar kapalıdan açığa alınınca 30 dk soğuma sıfırlanır; soğuma ayar ekranında yazılır. |
| YT-S4 sonuç | #225 sonrası 2. deneme telefonda sahte nabız verisiyle (`HEALTH_FAKE_HR=130`, 60 atım/dk, 5 dk) 14/14 geçti (Büşra Tıraş, 2026-11-30); kayıt `docs/test-kayitlari/uyari.md`. Gerçek nabız sensörüyle denenmedi. |
| Görsel karşılaştırma | Emülatör yok: ekranlar test ortamında 360 dp ve gerçek yazı tipleriyle çizilip PNG'lerle karşılaştırılıyor (yerel, commit'lenmeyen `test/_gorsel/`). |

## 4. Doğrulama komutları (her görev sonunda)
`dart format lib test`, `flutter analyze`, `flutter test -j 12`; tasarım yasakları: `grep -rnE "Colors\.(purple|deepPurple|indigo|pink)|fromSeed|Gradient\(|BackdropFilter|ImageFilter\.blur|Icons\.(auto_awesome|smart_toy|psychology)|withOpacity" lib` ve `git grep -n "Color(0x" -- lib ':!lib/app/theme.dart'` boş olmalı.
