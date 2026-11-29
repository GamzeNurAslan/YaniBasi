# Karar Kaydı (eski adıyla: Açık Sorular)

- **İlk sürüm:** 2026-10-17 (açık sorular olarak yazıldı)
- **Karara bağlandı:** 2026-10-18. Ekip ilk toplantıda itiraz ederse ilgili madde güncellenir ve değişiklik PR ile yapılır.
- 🔒 = sonradan değiştirmesi pahalı karar (veri sahipliği, ilişkiler, RLS, tarih hesabı, içerik saklama)
- **Uygulayan görev** sütunundaki kimlikler kişisel planlardadır: `G` Gamze, `BT` Büşra Tıraş, `BY` Büşra Yaşar, `M` Meyrem; `GC` görevleri Gülbahar'dan devredildi ([ANA-PLAN §2.2](planlar/ANA-PLAN.md#22-gülbaharın-görevlerinin-dağılımı)).

## 1. Kararlar

### Q1 🔒: Mevcut Supabase şeması
- **Soru:** Bulut projesindeki tablolar, RLS, trigger'lar nedir? Önerilen modelle nasıl birleştirilir?
- **Karar:** Gamze, [data-model.md §2.2](data-model.md#22-salt-okunur-katalog-sorguları-sql-editor) sorgularını Dashboard SQL Editor'de çalıştırır, çıktıları `docs/mevcut-sema/katalog.md` dosyasına koyar ve [data-model.md §2.4](data-model.md#24-mevcut-ve-önerilen-şema-arasındaki-farklar) fark tablosunu doldurur. **Gerçek veri olmadığı için** önerilen modele birebir uymayan tablolar ilk migration'da kaldırılır ve şema migration'larla sıfırdan kurulur. Birebir uyan tablo korunur. Silme listesini Gamze onaylar.
- **Uygulayan:** G0.4, BT1.2

### Q2: Anahtar türü ve proje bölgesi
- **Karar:** Publishable key (`sb_publishable_…`) kullanılır. Projede yalnızca legacy `anon` anahtarı varsa Dashboard'da yeni publishable key oluşturulur. Bölge, anahtar türü ve Postgres sürümü `docs/ortam.md` dosyasına yazılır. URL ve anahtar **repoya yazılmaz**, ekibe özel kanaldan paylaşılır.
- **Uygulayan:** G0.3

### Q3: Flutter sürümü
- **Karar:** Herkes **Flutter 3.47.7 stable** (Dart 3.13) kullanır. Başka projeler için farklı sürüm gerekiyorsa FVM veya ayrı bir Flutter klasörü kullanılır. Proje boyunca 3.50'ye geçilmez. CI aynı sürümü kullanır.
- **Uygulayan:** G0.1, BT0.1, BY0.1, M0.1, GC0.1 (herkesin kurulum görevi)

### Q4: E-posta doğrulama ve şifre sıfırlama
- **Karar:**
  - **E-posta doğrulaması kapalı**: yerelde `supabase/config.toml` (`enable_confirmations = false`), bulutta Dashboard → Authentication → Sign In / Providers → Email → *Confirm email* kapalı.
  - Şifre sıfırlama **MVP'de**, e-postayla gelen **kod** ile yapılır: `resetPasswordForEmail(email)` → kullanıcı e-postadaki kodu girer → `verifyOTP(email:, token:, type: OtpType.recovery)` → `updateUser(UserAttributes(password: …))`.
  - Recovery e-posta şablonuna `{{ .Token }}` eklenir (yerelde `supabase/templates/recovery.html`, bulutta Dashboard → Email Templates → Reset Password).
  - Yerelde CLI'nin e-posta yakalayıcısıyla (`http://127.0.0.1:54324`) test edilir.
  - Bulutta varsayılan SMTP yalnızca Supabase organizasyon üyelerine (saatte 2 e-posta) gönderir; bu yüzden ekip üyeleri organizasyona eklenir. Özel SMTP yok. Derin bağlantı yok.
- **Uygulayan:** BT1.1, BT1.3, BT1.4, BT1.6, G0.3, GC1.2

### Q5: Gerçek kullanıcı ve veri sorumlusu
- **Karar:** **Gerçek kullanıcıya açılmaz.** Yalnızca sentetik veri kullanılır. Kayıt ekranında ve rıza ekranında *"Bu bir öğrenci projesidir. Gerçek sağlık bilgilerini girme."* uyarısı gösterilir. Açık rıza ekranı demo amaçlı kalır (`health_data_consent_at`, `consent_version = '2026-10-v1'`). Gerçek veri işlenmediği için hukuk değerlendirmesi gerekmez ([security-and-privacy.md §10](security-and-privacy.md#10-kvkk-ve-hukuki-değerlendirme-gerektiren-konular) sonundaki not).
- **Uygulayan:** M1.3, GC1.2, M7.3

### Q6: Hesap silme
- **Karar:** Uygulama içinden hesap silme **sonraki sürüm**. Cascade silme zinciri pgTAP R15 testiyle doğrulanır. Gerekirse kullanıcı Dashboard'dan silinir.
- **Uygulayan:** M6.1 (R15)

### Q7: PDF rapor
- **Karar:** **MVP, kapı koşullu.** Hafta 5'in ilk günü Gamze G5.0 kapı kontrolünü yapar: E1–E8 `main` dalında çalışıyor, bütün pgTAP testleri yeşil, CI yeşil. Geçerse PDF yapılır, geçmezse paket P `[-]` olur ve hafta 5 çekirdek akışın düzeltilmesine ayrılır. PDF cihazda `pdf` 3.13.1 ile üretilir, `share_plus` 13.3.1 ile paylaşılır. Türkçe karakter için Noto Sans TTF (SIL OFL lisanslı) `assets/fonts/` altına konur. Dosya sunucuya ve Storage'a **yüklenmez**.
- **Uygulayan:** G5.0, G5.1, BT5.1, BT5.2, BY5.1, BY5.2, GC5.1, GC5.2, M5.1, M5.2

### Q8: Belirti günlüğü
- **Karar:** **Koşullu paket S.** Hafta 3 çarşamba günü Gamze karar verir: çekirdek ölçüm işleri (BY3.1, BT3.2, M3.1) birleştiyse yapılır. Ayrı `symptom_logs` tablosu kullanılır; `health_measurements` tablosuna eklenmez.
- **Sonuç (2026-11-01):** **Yapılacak.** Karar Meyrem'in (proje yöneticisi); koşul sağlandığı için çarşamba beklenmedi. Tablo tasarımı: [data-model §5.8](data-model.md).
- **Uygulayan:** BY3.2, BT3.4, BT3.5, M3.3

### Q9: Alt sekmeler
- **Karar:** **Ana sayfa · Takip · Randevular · Profil.** "Rahatla" sekmesi sonraki sürüme kalır. Hastane çantası hazırlık listesine ana sayfadan girilir.
- **Uygulayan:** G1.1

### Q10 🔒: Tek aktif gebelik
- **Karar:** Önerildiği gibi. Model geçmişi destekler; kısmi unique indeksle kullanıcı başına en fazla bir aktif gebelik; arayüzde gebelik silme yok, yalnızca düzenleme ve sonlandırma var.
- **Uygulayan:** BT2.1, M2.1, BT2.3

### Q11 🔒: Ölçüm tablosu
- **Karar:** Önerildiği gibi. Türe özgü kolonları ve şekil `CHECK`'i olan tek `health_measurements` tablosu.
- **Uygulayan:** BT3.1, M3.1

### Q12: Migration ve ortak dosya sahipliği
- **Karar:**
  - Tablo migration'ı (`<zaman>_create_<tablo>.sql`): **Büşra Tıraş**. Tablo RLS açık ve **kilitli** oluşturulur: politika yok, `revoke all … from anon, authenticated`.
  - GRANT, politikalar ve pgTAP testleri (`<zaman>_rls_<tablo>.sql`, `supabase/tests/database/`): **Meyrem**, ayrı PR ile, tablo PR'ı birleştikten sonra.
  - Buluta `supabase db push`: yalnızca **Büşra Tıraş** (yedek: Gamze), yalnızca `main` dalından.
  - Diğer ortak dosyaların sahipleri: [ANA-PLAN §7](planlar/ANA-PLAN.md#7-ortak-dosya-sahipleri).
- **Uygulayan:** BT1.2, M1.2 ve her tablo çifti (BT2.1/M2.1, BT3.1/M3.1, BT4.1/M4.1, BT3.4/M3.3)

### Q13: Riverpod
- **Karar:** Riverpod 3.4, kod üretimi yok. Gamze G1.3 görevinde [kod-kaliplari.md](kod-kaliplari.md) içindeki kalıpları derleyerek doğrular ve gerekiyorsa belgeyi düzeltir. Kalıplar ekipçe benimsenmezse 1. hafta sonunda [ADR-002](adr/ADR-002-state-management-and-routing.md) yeniden değerlendirilir.
- **Uygulayan:** G1.3

### Q14: Sağlık içeriğini gözden geçiren
- **Karar:** Ekipte sağlık uzmanı yok. Gözden geçirici **Gamze** (2026-11-01 tarihine kadar Gülbahar): her metni kaynağıyla karşılaştırır. Uygulamada *"Metinler kaynaklardan özetlenmiştir, bir sağlık profesyoneli tarafından incelenmemiştir."* notu gösterilir. AI taslak yazabilir, ama metin kaynakla cümle cümle karşılaştırılmadan `published` yapılmaz.
- **Uygulayan:** BY2.1, BY2.4, BY3.3, BY2.2, G3.R

### Q15 🔒: Tarih ve ölçüm doğrulama eşikleri
- **Karar:** [data-model.md §4.4 ve §5.3](data-model.md#44-girdi-doğrulama-uygulama-tarafı) değerleri kabul edildi. Büşra Yaşar trimester sınırlarını kaynakla teyit eder. Dart sabitleri `lib/features/measurements/domain/measurement_limits.dart` içinde tek kaynaktır; SQL `CHECK` değerleri aynıdır ve bir birim testi ikisinin eşleştiğini kontrol eder.
- **Uygulayan:** BY2.3, G3.1, BT3.1

### Q16: Uygulama kimliği
- **Karar:** Android `applicationId` ve `namespace` = **`com.yanibasi.app`**, iOS bundle id = `com.yanibasi.app`, uygulama adı **"Yanıbaşı"**.
- **Uygulayan:** G1.2

### Q17: Health Connect'ten veri alma (2026-11-28)
- **Soru:** "Sağlık platformlarından otomatik veri alma" kapsam dışıydı ([mvp-scope.md](mvp-scope.md)). Ders hocası Health Connect özelliğini projeye istedi; kapsam değişir mi?
- **Karar:** **Evet, sınırlı.** Health Connect'ten uygulamada elle girilebilen dört tür okunur: **kilo, tansiyon, kan şekeri, nabız**. İzinler yalnızca okuma: `READ_WEIGHT`, `READ_BLOOD_PRESSURE`, `READ_BLOOD_GLUCOSE`, `READ_HEART_RATE`, `READ_RESTING_HEART_RATE`. Nabızda dinlenme nabzı ve tek örnekli ölçümler aktarılır, sürekli takip serileri aktarılmaz. Okuma yalnızca kullanıcı başlatınca; kaydedilenler yalnızca kullanıcının seçtikleri; elle girişteki doğrulama aralıkları geçerli. Adım, uyku ve diğer türler kapsam dışı kalır. Kararın kaynağı: ders hocası isteği (ilk hâli yalnızca kiloydu, aynı gün dört türe genişletildi). Migration, RLS, rıza ve gizlilik yetkisi: Meyrem → Büşra Tıraş (2026-11-28). Paket (`health` 13.3.2): Gamze (2026-11-28). Ayrıntı: [ADR-007](adr/ADR-007-external-integrations.md).
- **Uygulayan:** BT7.H0–BT7.HK

### Q18: Yeni tasarım kararları (2026-11-29)
- **Soru:** [devir-ve-kararlar.md §3](planlar/yeni-tasarim/devir-ve-kararlar.md): "yakınına haber ver" (A/B), ölçüm kaydında "doktoruna danış" notu, küçük tasarım kararları.
- **Karar:** Onaylandı: Meyrem + Gamze (Büşra Tıraş bildirdi, 2026-11-29). **"Yakınına haber ver": A** (uygulama açıkken; mesajı kullanıcı SMS uygulamasından gönderir; arka plan okuması ve `SEND_SMS` yok; eşik ve süreyi kullanıcı yazar, uygulama değer önermez). **Ölçüm notu: (a)** yorum yok (`content-strategy.md §5` değişmez). **Küçük kararlar:** tür ön seçimi, kalıcı olmayan "yalnızca eksikler" filtresi, hafta detayında kil nokta, takvim özet kartı ve randevu noktası, açılış rengi `#2F5D50`; ana sayfada "N soru hazır" ve ayrı şifre başarı ekranı yok; rıza düğmesi "Onayla".
- **Uygulayan:** YT5.F1, YT7, YT8, YT-S0…S4. YT-S0 belgeleri (2026-11-30): [ADR-007](adr/ADR-007-external-integrations.md) "Uyarı" bölümü, [mvp-scope.md](mvp-scope.md) satırı, [content-strategy.md §5](content-strategy.md) istisnası; hepsi seçenek A.

## 2. Ek kararlar (2026-10-18)

| Konu | Karar |
|---|---|
| Ortam dosyası | Kökte `.env.example.json` (commit'lenir); `.env.local.json` ve `.env.demo.json` (commit'lenmez). Çalıştırma: `flutter run --dart-define-from-file=.env.local.json`. Emülatör + yerel Supabase için URL `http://10.0.2.2:54321`. |
| Supabase CLI kurulumu | Windows: `scoop install supabase`. macOS: `brew install supabase/tap/supabase`. Kökte `package.json` olmaz. |
| Git kancası | `.github/hooks/pre-push`, kurulum: `git config core.hooksPath .github/hooks` |
| Proje kuralları dosyası | `.claude/CLAUDE.md` |
| İş işaretleri | `[ ]` yapılacak · `[~]` dalda/PR'da · `[x]` main'e birleşti · `[-]` iptal |
| Rotalar | Türkçe, ASCII yollar: `/giris`, `/kayit`, `/sifre-sifirla`, `/riza`, `/baslangic`, `/ana-sayfa`, `/takip`, `/randevular`, `/profil` ([architecture.md §3](architecture.md#3-navigasyon-akışı)) |
| Demo hesapları | E-posta biçimi `<ad>.demo@example.com`, yalnızca sentetik veri |
| Tasarım ve renkler | Yumuşak, sıcak palet: petrol `#407C87`, gül kurusu `#89687D`, şeftali `#FCD8CC`, açık su `#A7E0E9`, deniz köpüğü `#A5DBDD`, sis `#EEF1F6`; yumuşak tonlar açık bej `#F7F3EE`, tereyağı `#FBEBC0`, koyu başlık `#1F3A40` (2026-11-24, renkli kartlar), taş `#E1DDD2`, çakıl `#BFBBAF`, mürekkep `#555A54`. Mor/eflatun tonlar, degrade, cam/parlama efektleri ve yapay zekâ çağrıştıran ikon/ifadeler yasak. Sayfa zemini beyaz `#FFFFFF` (2026-11-22, Meyrem: krem `#FFF7EC` ve kâğıt `#F7F2EF` yerine beyaz zemin + bej kart). Tek kaynak: [ui/tasarim-kurallari.md](ui/tasarim-kurallari.md) |
| Platformlar | Yalnızca `android/` ve `ios/` tutulur; `linux/`, `macos/`, `windows/`, `web/` silindi (2026-10-18) |
| Demo ve gösterim | Telefonda `flutter run --release`, final için release APK ([ANA-PLAN §9](planlar/ANA-PLAN.md#9-uygulama-nasıl-çalıştırılır-ve-gösterilir)) |

## 3. Riskler

| Risk | Olasılık | Etki | Azaltma |
|---|---|---|---|
| Mevcut şemada RLS kapalı veya eksik | Bilinmiyor | Kritik | Q1 kararı: uymayan tablolar kaldırılır, şema migration'larla kurulur (G0.4, BT1.2) |
| Release APK'da INTERNET izni eksik | **Giderildi** (2026-10-18) | Yüksek | Ana manifeste izin eklendi; G1.2'de release APK ile duman testi |
| SDK sürüm farkı | Yüksek | Yüksek | Q3: herkes 3.47.7; CI aynı sürüm |
| SMTP kısıtı nedeniyle auth akışlarının takılması | Orta | Orta | Q4: doğrulama kapalı, sıfırlama kodla, yerelde e-posta yakalayıcı |
| Bulut projesinin hareketsizlikte duraklaması / yedek olmaması | Orta | Orta | Demodan önce kontrol; `seed.sql` ve demo hesap prosedürü (BT7.2) |
| 30 Ekim 2026'dan sonra oluşturulan tabloların Data API'de görünmemesi | Yüksek | Orta | Her `rls_` migration'ında açık GRANT (Q12) |
| Kapsam şişmesi (PDF + grafik + bildirim + belirti) | Yüksek | Yüksek | Kapı koşulu G5.0 (Q7) ve paket S kararı (Q8) |
| Riverpod öğrenme maliyeti | Orta | Orta | Q13: G1.3 kalıp doğrulaması; `kod-kaliplari.md` |
| Bildirimlerin cihaz üreticisine göre gecikmesi | Orta | Düşük | Kesin zamanlı alarm vaat edilmez; izin reddinde uygulama çalışır (GC4.2, M4.2) |
| Sağlık içeriğinde yanlış bilgi | Orta | Yüksek | Kaynak zorunluluğu, yazandan farklı kişinin incelemesi, uygulama içi not (Q14) |
| Ortak dosyalarda (router, migration) çakışma | Orta | Orta | Sahiplik tablosu (ANA-PLAN §7), küçük PR'lar, birleştirmeden önce rebase |

## 4. Brif ile görev dağılımı arasındaki notlar

| Konu | Brif | Görev dağılımı | Durum |
|---|---|---|---|
| Profil ve gebelik verisi | Ayrı kavramlar (§4.1) | Hafta 1, Büşra Yaşar: "anne adayı profil formu… gebelik başlangıç verileri" | Çelişki değil. Başlangıç formu iki tabloya yazar (BT2.3); veri modeli ayrı kalır. |
| Brif dosyası biçimi | Python betiği içindeydi | — | Temizlendi: `docs/arsiv/mimari-brif.md` |
| ADR numaraları | Brif §2 ile §25 farklı numaralandırıyor | — | Brif §25'teki liste kullanıldı |
