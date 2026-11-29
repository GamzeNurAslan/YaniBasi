# Meyrem Şenge — Günlük

En yeni girdi en üstte. Biçim:

```markdown
## YYYY-AA-GG · <ID> · <dal>
- **Yapılan:** …
- **Testler:** `flutter test` → N/N geçti; `supabase test db` → …
- **Sorun / karar:** … (yoksa "Yok")
- **Sıradaki:** <ID>
```

## 2026-11-29 · YT5.2 · feature/yt5-icerik-ekranlari
- **Yapılan:** Hafta detayı (çipler, kartlar, numaralı öneriler, önceki/sonraki), takvim (7 sütun), çanta (bal sayaç), tehlike (koyu kart, numaralı liste, yakın arama). Araçlar sekmesine ana sayfadan çıkan girişler (112, çanta, rapor, tehlike) geçici eklendi. Devir ve karar araştırması: `docs/planlar/yeni-tasarim/devir-ve-kararlar.md`.
- **Testler:** `flutter test -j 12` tam koşu: 886 geçti, 4 hata (rapor yolu artık Araçlar'dan, klavyede marka paneli, takvim günü çakışması, çip kaydırma) düzeltildi; ilgili testler yeniden koşuldu.
- **Sorun / karar:** Klavye algısı `viewInsets` yerine gövde yüksekliğiyle (Scaffold `viewInsets`i tüketiyor). Karar notları ATDD'de.
- **Sıradaki:** YT6.1 (başka kişi devralır)

## 2026-11-29 · YT5.1 · feature/yt5-ana-sayfa
- **Yapılan:** Ana sayfa yeni tasarım: tarih + selamlama + profil kısayolu, halkalı gebelik kartı, sıradaki randevu kartı, haftalık içerik kartı, "Kayıt ekle". Hazırlık/rapor/tehlike/112 ana sayfadan çıktı (Araçlar'a, YT6.1).
- **Testler:** Kullanıcı isteğiyle koşulmadı; ana sayfa, gebelik kartı, haftalık içerik kartı, oturum değişimi, açılış ve galeri testleri güncellendi; selamlama için birim testi eklendi.
- **Sorun / karar:** Karar notları ATDD dosyasında. **YT6.1'den önce tek başına birleştirme** (112 girişi geçici kaybolur).
- **Sıradaki:** YT6.1

## 2026-11-29 · YT4 · feature/yt4-giris-akisi
- **Yapılan:** Açılış, giriş (marka paneli), kayıt (adım çubuğu, alt çubuk), şifre sıfırlama iskeleti, rıza (4 soru-cevap, tam metin açılır panel), başlangıç (radyo kartları, gömülü takvim, sonuç kartı); `BrandMark`.
- **Testler:** Kullanıcı isteğiyle koşulmadı; yeni test dosyası yazıldı, tarih seçici testleri takvime uyarlandı.
- **Sorun / karar:** Karar notları ATDD dosyasında (açılışta çark korundu, şifre başarı ekranı çizilmedi, "Onayla" etiketi kaldı, takvim).
- **Sıradaki:** YT5.1

## 2026-11-29 · YT3 · feature/yt3-araclar-sekmesi
- **Yapılan:** Araçlar beşinci sekme (indeks 2): rotalar `/araclar/...`, `AppShell` 5 hedef + üst kenarlık, etiketler hep görünür; mimari belge güncellendi.
- **Testler:** Kullanıcı isteğiyle koşulmadı; redirect ve kabuk testleri güncellendi.
- **Sorun / karar:** Karar notu: `redirect.dart` değişmedi (korunan yol listesi yok). `integration_test` sekme metinle bulunuyor, değişiklik gerekmedi (çalıştırılmadı).
- **Sıradaki:** YT4, YT5.1, YT6.1, YT7, YT8, YT9 (bağımsız)

## 2026-11-29 · YT2.2 · feature/yt2-bilesenler-2
- **Yapılan:** WeekRing (+ `tickColors`), ValueText, SeverityBars, DateBox, StepProgress, BigCircleButton; örnek sayfasına eklendi.
- **Testler:** Kullanıcı isteğiyle koşulmadı; yeni testler yazıldı.
- **Sorun / karar:** Karar notu: SeverityBars etiketi `semanticLabel` ile gelir (çekirdek features'a bağlanmaz).
- **Sıradaki:** YT3

## 2026-11-29 · YT2.1 · feature/yt2-bilesenler-1
- **Yapılan:** Temel bileşenler yeni tasarıma göre: AppCard tonları, AppButton çeşitleri, InfoBanner tonları, IconBadge, SectionHeader, AppTextField (etiket üstte), EmptyState, ErrorState, iskelet yükleniyor; yeni Eyebrow/trUpper, DisclaimerText, BottomActionBar, AppSegmented; bileşen örnekleri sayfası.
- **Testler:** Kullanıcı isteğiyle bu görevde tam test koşusu yapılmadı (yalnızca önceki koşunun hata kaydından düzeltme). Yeni birim ve widget testleri yazıldı.
- **Sorun / karar:** Karar notu: test bulucusu `labeledField`, yükleniyor testleri semantik etiketle. Koşulmadı: `local_tools_test` doğum planı testinde "Eşim" dokunuşu daha önce de uyarı vermişti, kontrol edilecek.
- **Sıradaki:** YT2.2

## 2026-11-29 · YT1 · feature/yt1-tema
- **Yapılan:** Yeni tema: çam/kil/kâğıt paleti, Fraunces + DM Sans (6 TTF), 15 bileşen teması, kural belgeleri baştan yazıldı. `rose` → `clay`.
- **Testler:** `flutter test -j 12` → 820/820 geçti; `flutter analyze` temiz.
- **Sorun / karar:** Karar notu: `bodySmall` `muted` oldu (plan §4.3), test güncellendi. Testlerde fontlar `test/flutter_test_config.dart` ile yükleniyor. Emülatör ekran görüntüsü alınmadı (kabul ölçütü açık).
- **Sıradaki:** YT2.1
## 2026-11-29 · M7.12 · docs/m7-sunum-final
- **Yapılan:** Final sunumu güncellendi: 14 slayt (4–7. hafta, kim ne yaptı başta, Araçlar iki slayt, Health Connect kilo aktarma, renkli yeni arayüz). Rakamlar: 200 birleşen PR, 818 test, 224 güvenlik testi. Okuma metni notlardan yeniden üretildi. PPTX (16:9, düzenlenebilir, notlu), PDF ve HTML; üretici `docs/sunum/final/kaynak/pptx-uret.js`.
- **Testler:** `flutter test -j 12` main'de 818/818 geçti (temiz kopya). PPTX doğrulaması geçti, 14 slayt PowerPoint ile görüntüye çevrilip kontrol edildi.
- **Sorun / karar:** Karar notu: "yeni renkli arayüz" = birleşmiş renkli kartlar (M7.6, M7.8); çam yeşili v1.3 tasarımı (YT) main'de olmadığı için anlatılmadı. Karar notu: Health Connect yalnızca kilo, ilk sürüm olarak anlatıldı. Yazı tipleri PPTX'te Cambria ve Calibri (HTML'de Fraunces, DM Sans). Ekip iş sayıları (11/12/18/17 = 58) birleşen PR başlıklarından sayıldı, K işleri hariç.
- **Sıradaki:** Meyrem'in sunum incelemesi; YT1

## 2026-11-29 · M7.12 · docs/m7-sunum-devir
- **Yapılan:** Takipsiz 34 dosya incelendi: kod değil, belge. Önceki oturumun kod işleri (ana sayfa çift bağlantı, grafik ipucu) zaten main'de. Sunum (final, arşiv) ve devir notları depoya alındı; devir notundaki demo şifresi silindi; `.vscode/` alınmadı.
- **Testler:** Yalnızca belge değişti, kod testi gerekmedi.
- **Sorun / karar:** PR #198 (BT7.H0) artık CLEAN ve CI yeşil; sahibi (Büşra Tıraş) birleştirir.
- **Sıradaki:** Yeni tasarım (YT1)

## 2026-11-29 · M7.11 · feature/m7-health-connect
- **Yapılan:** Kasılma geçmişi ve bugünkü tekme sayısı cihazda saklanıyor (kasılma "Sıfırla" ile silinir, tekme ertesi gün sıfırlanır). Büşra Tıraş'ın Health Connect prototipi (`feat/health-connect-prototype`) merge edildi: Takip'ten "Kilo aktar", varsayılan sahte kaynak, gerçek kaynak yalnızca `--dart-define=HEALTH_SOURCE=health_connect`.
- **Testler:** `flutter analyze` temiz; araç ve prototip testleri geçti; tam `flutter test -j 12` sonucu PR'da.
- **Sorun / karar:** Karar notu: prototip belgesi "main'e birleştirilmez" diyordu; Meyrem "Büşra'nınkini çekebilirsin" dedi, kapsam kararı PR #198'de. BT7.H1–H5 (kaynak/tekrar kısıtı, rıza v2, gizlilik ekranı, gerçek telefon) yapılmadı; rıza metni güncellenmeden gerçek kaynak açılmamalı. Kasılma için ilk PR'da veri saklanmamıştı (veri sakınımı); yerel depo gelince eklendi.
- **Sıradaki:** BT7.H1–H5 (Büşra Tıraş), hocaya gösterim

## 2026-11-29 · M7.10 · feature/m7-yerel-ozellikler
- **Yapılan:** Beş yerel araç: yakınımı ara (kayıt + tek dokunuşla arama, ana sayfada 112'nin altında), doğum planım (5 soru + not), su takibi (günlük sayaç ve kendi hedefin), günlük rutin (kendi maddelerin, her gün işaretleme), bebek isimleri (favori). Hepsi araçlar listesinde.
- **Testler:** `flutter analyze` temiz; araç testleri geçti; tam `flutter test -j 12` sonucu PR açıklamasında.
- **Sorun / karar:** Karar notu: Meyrem "Supabase'i boşver" dedi; veri cihazda tutulur. `shared_preferences` eklemek kural 10 gereği engellendi, bu yüzden projede olan `path_provider` ile tek JSON dosyası (`FileLocalStore`); dosya yazılamazsa (web) belleğe düşer. Çıkışta silme yapılmadı, güvenlik belgesi §9.1'e sonraki iş olarak yazıldı. Hocaya gösterdikten sonra: Supabase'e taşıma ve çıkışta silme.
- **Sıradaki:** Hocaya gösterim; sunum

## 2026-11-29 · M7.9 · feature/m7-yeni-ozellikler
- **Yapılan:** "Araçlar" bölümü: kasılma zamanlayıcı (süre, aralık, ortalamalar), bebek tekmesi sayacı (geri al, süre), nefes egzersizi (4-4-6, animasyonlu daire). Ana sayfada Araçlar kartı. Hiçbir veri kaydedilmez, hiçbir değer yorumlanmaz; her araçta doktora/112 notu.
- **Testler:** `flutter analyze` temiz; `flutter test -j 12` sonucu PR açıklamasında.
- **Sorun / karar:** Karar notu: kalıcı veri gerektiren öneriler (yakını ara, doğum planı, eşle paylaşım) tablo ve RLS gerektirdiği için bu göreve alınmadı; Health Connect Büşra Tıraş'ın BT7.H görevlerinde. Kasılma için "5-1-1" gibi eşik verilmedi (kaynaksız tıbbi sınır).
- **Sıradaki:** Meyrem'in kararı: doğum planı, yakını ara
## 2026-11-29 · M7.8 · feature/m7-arayuz-rapor
- **Yapılan:** Rapor seçenekleri: tarih, ölçümler ve randevular ayrı renkli kartlarda (sarı, su, şeftali), ikon rozetli başlıklar. Rapor önizleme: üstte şeftali özet kartı. Ölçüm ve belirti satırlarında ikon rozeti. Hastane çantası: sarı ilerleme kartı (animasyonlu çubuk), gruplar kartta. Tehlike işaretleri: sarı liste kartı, ikonlu 112 ve kaynak kartları. Takvim: trimester rozetleri renkli, bu hafta petrol dolgu. Profil: şeftali hesap, sarı rıza kartı. Giriş, kayıt, şifre, başlangıç ve rıza: üstte renkli başlık kartı.
- **Testler:** `flutter analyze` temiz; `flutter test -j 12` → 751/751 geçti. CI billing nedeniyle çalışmıyor (M7.7 kuralı).
- **Sorun / karar:** Karar notu: M7.6 v1.0.0 için ertelenmişti (2026-11-28); Meyrem 2026-11-29'da devam etmemi istedi, devamı M7.8 olarak açıldı. Metinler ve widget türleri değişmedi.
- **Sıradaki:** Meyrem'in görsel kontrolü; sunum (devir-sunum.md)

## 2026-11-24 · M7.6 · feature/m7-arayuz-randevular
- **Yapılan:** Randevu listesi: ikon rozetli kartlar, yaklaşanlar sarı, geçmişler beyaz; ayrıntı kartı sarı, büyük başlık; durum rozeti kenarlıklı. `EmptyState` ikonu renkli dairede (bütün boş ekranlara yayıldı), `SectionHeader` biraz büyük.
- **Testler:** `flutter test -j 12` → 729/729; `flutter analyze` temiz. CI billing nedeniyle çalışmıyor (M7.7 kuralı).
- **Sorun / karar:** Karar notu: boş durum büyüyünce ölçüm listesinde sorumluluk notu tembel `SliverList` yüzünden kurulmadı; `SliverToBoxAdapter` + `Column` yapıldı, test aynı kaldı.
- **Sıradaki:** M7.6 doktor raporu, takip (ölçümler)

## 2026-11-24 · M7.7 · chore/m7-ci-odeme-kurali
- **Yapılan:** GitHub Actions ödeme sorunu yüzünden işler başlamıyor (3 sn'de kırmızı). Meyrem kararıyla `.claude/CLAUDE.md` kural 1'e istisna eklendi: çakışma yoksa ve yerel doğrulama yeşilse CI'sız squash birleştirme. #175 ve #174 bu şekilde birleşti.
- **Testler:** Yalnızca belge değişti.
- **Sorun / karar:** Karar notu: istisna yalnızca CI'ın billing nedeniyle hiç başlamadığı durumda geçerli; gerçek test hatasında geçerli değil.
- **Sıradaki:** M7.6 randevular, doktor raporu, takip

## 2026-11-24 · M7.6 · feature/m7-arayuz-hafta-gebelik
- **Yapılan:** Beyaz kartların kremsi görünümü giderildi (kart zemini artık beyaz, ince kenarlık). Haftalık içerik ekranı: şeftali hafta başlığı, ikonlu renkli bölüm kartları (Bebeğin açık su, Sen deniz köpüğü, Öneriler sarı, onay ikonlu maddeler). Gebelik bilgileri: sıkışık düğme yerine iki radyo kartı, tahmin uyarısı `InfoBanner`, "Gebelik takibini sonlandır" kenarlıklı buton (onay diyaloğu aynı). `InfoBanner`a isteğe bağlı `icon`.
- **Testler:** `flutter test -j 12` → 729/729 geçti; `flutter analyze` temiz.
- **Sorun / karar:** Karar notu: Meyrem ana sayfayı beğendi, beyaz üstündeki bej kartı beğenmedi; kart zemini beyaza çevrildi.
- **Sıradaki:** M7.6 randevular, doktor raporu, takip

## 2026-11-24 · M7.6 · feature/m7-arayuz-ana-sayfa
- **Yapılan:** Ana sayfa yeniden renklendirildi: koyu petrol başlık (`deep` #1F3A40), yeni `butter` tonu, daha açık bej `paper` (#F7F3EE), beyaz alt gezinme, `IconBadge` ile ikonlu renkli kartlar (haftalık içerik açık su, randevu sarı, hazırlık deniz köpüğü + ilerleme çubuğu), beyaz iç kutulu gebelik kartı, beyaz tehlike kartı. M7.4 ve M7.5 `[x]` yapıldı.
- **Testler:** `flutter test -j 12` → 729/729 geçti (1 dk 38 sn); `flutter analyze` temiz. `theme_test` başlıkların yeni `deep` rengine göre güncellendi (gövde `ink` kuralı aynı). Yerel testleri `-j 12` ile çalıştırmak 7 dk yerine 1,5 dk sürüyor.
- **Sorun / karar:** Karar notu: renk yönü "renkli kartlar" (Meyrem "sen seç" dedi, ölçüt: göze hitap eden, tatlı, uyumlu). Degrade, mor ve sağlık değeri renklendirmesi yok. Büşra Yaşar'ın tema dosyalarına dokunuldu (proje yöneticisi yetkisi), PR'da bilgilendirilecek.
- **Sıradaki:** M7.6 haftalık içerik ve gebelik bilgileri ekranları

## 2026-11-22 · M7.5 · feature/m7-acil-arama
- **Yapılan:** "112'yi ara" butonu (`EmergencyCallButton`): tehlike işaretleri ekranındaki 112 kutusunda ve ana sayfada yardım kartının altında. `tel:112` telefonun arama ekranını açar; açılamazsa "Arama ekranı açılamadı. 112'yi telefonundan ara." Manifeste `tel` sorgusu eklendi. Ana sayfadaki "Ne zaman hemen yardım almalısın?" kartı hiçbir yere gitmiyordu (`onOpenDangerSigns` bağlı değildi); tehlike işaretleri ekranına bağlandı.
- **Testler:** `flutter analyze` → sorun yok; `flutter test` → 726/726 geçti; yeni: `emergency_call_button_test` (5), `danger_signs_screen_test` (+1), `home_view_test` (+1), `home_screen_test` (+1).
- **Sorun / karar:** Karar notu: doğrudan arama (`CALL_PHONE`) yerine arama ekranı açılır; izin gerektirmez, yanlışlıkla aramayı önler. Buton `primary` renkte; kırmızı/alarm rengi yok (tasarım kuralları §4). Final haftasında yeni özellik: proje yöneticisi kararı.
- **Sıradaki:** M7.3

## 2026-11-22 · M7.4 · feature/m7-acik-tema
- **Yapılan:** Tema açıldı: krem (`#FFF7EC`) kaldırıldı, sayfa zemini beyaz; kart, alt gezinme ve diyalog zemini görseldeki bej `#EDE5DA` (`paper`). Tasarım kuralları (palet, kontrast, ColorScheme), ekran akışları, kural özeti ve karar kaydı güncellendi.
- **Testler:** `dart format` temiz; `flutter analyze` → sorun yok; `flutter test` → 718/718 geçti. Tasarım yasakları ve gizli anahtar taraması temiz.
- **Sorun / karar:** Karar notu: "Uygulama karartıcı duruyor" geri bildirimiyle zemin beyaz, kart bej seçildi (ikisi birlikte; bej zemin kremden daha koyu olduğu için zemin yapılmadı). `primary` beyaz üstünde 4.72 ile her boyutta metne uygun; bej kart üstünde 3.78, yalnızca büyük/kalın metin. Tema sahibi Büşra Yaşar'a bilgi verilmeli; GC7.3 ekran görüntüleri bu temayla alınmalı.
- **Sıradaki:** M7.3

## 2026-11-19 · M7.1 devri · chore/m7-1-devir
- **Yapılan:** M7.1 (RLS son kontrolü) bulut erişimi Büşra Tıraş'ta olduğu için ona devredildi: bende `[-] devredildi`, onun planında Hafta 7'de `[ ]` (Meyrem'den devralındı) ve plan başında duyuru. Aynı PR'da BT7.1 `main`'de birleşmiş olduğundan onun planında `[x]` yapıldı (Meyrem yetkisi). Güvenlik raporu §6'daki not güncellendi.
- **Testler:** Belge değişikliği.
- **Sorun / karar:** Karar notu: M7.2 hâlâ M7.1'e bağlı; Büşra Tıraş'ın sonucu gelince raporun "Bekleyenler" bölümünü kapatıp M7.2'yi `[x]` yapacağım. M7.3 (demo verisi) bende kaldı, Dashboard'dan benim erişimimle yapılabilir.
- **Sıradaki:** M7.3, M7.1 sonucu → M7.2 kapanışı, M7.K

## 2026-11-19 · M7.2 (taslak) · docs/m7-guvenlik-raporu
- **Yapılan:** `docs/guvenlik/guvenlik-raporu.md`: tehdit modeli, test kanıtları (224 pgTAP, 716 Flutter testi, matris, CI), uygulanan önlemler (RLS, GRANT, bileşik FK, hesap silme, anahtarlar, rıza ve log, bildirim ve rapor gizliliği), bilinen sınırlamalar, gerçek kullanıcıya açılırsa yapılacaklar (KVKK ⚖️ maddeleri). Her önlemin yanında dosya veya test kanıtı var; iddia edilen her şey yerelde doğrulandı.
- **Testler:** Belge değişikliği. Kanıt komutları: `supabase test db` → 224 PASS; `git grep service_role|sb_secret` ve `storage|upload` taramaları boş.
- **Sorun / karar:** Karar notu: M7.1 (bulut karşılaştırması) ve M7.3 (demo verisi) bekliyor, çünkü bulut erişimi gerekiyor; rapor bunları "Bekleyenler" bölümünde açıkça işaretler ve "bulut yerelle aynı" gibi cümleler iddia etmez. Bu yüzden M7.2 `[x]` yapılmadı: bağımlılığı M7.1 henüz kapanmadı. İlk taslakta iki kanıt satırı yanlıştı (`table_privs_are` 020/030'da yok; log denetimindeki B2 durumu), yazarken kaynakta kontrol edilip düzeltildi.
- **Sıradaki:** M7.1 (Büşra Tıraş'tan bulut erişimi), M7.3, sonra raporun "Bekleyenler" bölümü ve M7.K

## 2026-11-19 · M6.2 + M6.K · chore/m6-plan-isareti
- **Yapılan:** M6.1 (#157) birleşti. M6.2: açık güvenlik issue'su yok (açık olanlar #130 arayüz/orta, #158 PDF alt bilgi/BY5.2 bulgusu); matris güncel, ✗ hücre yok. M6.K: matris son hâlinde. Planda M6.1, M6.2, M6.K `[x]`.
- **Testler:** `main` üzerinde `supabase db reset && supabase test db` → 11 dosya, 224 test PASS; `flutter test` → 716/716.
- **Sorun / karar:** Karar notu: hafta 6'da başkalarının açık işleri var (BY6.1, BY6.2, GC6.2 → Büşra Yaşar; BY6.K, G6.K); bunlar benim kontrolümün dışında. #158 (GC5.2'nin PDF'inde alt bilgi her sayfada olmalı) benim işimdir, ayrı PR ile düzeltilecek.
- **Sıradaki:** #158 düzeltmesi, M7.1 (bulut erişimi gerekir), M7.2, M7.3

## 2026-11-19 · M6.1 · test/m6-guvenlik-matrisi
- **Yapılan:** R15 için `090-account-deletion.test.sql` (16 test: silmeden önce A'nın 7 tabloda satırı var, `delete from auth.users` sonrası hepsi 0, B'nin 7 satırı duruyor). R16 için `session_switch_screens_test.dart` (ölçüm ve randevu ekranları, A → B ve A → çıkış → B). `docs/guvenlik/test-matrisi.md` (R1–R16 × 7 tablo, test dosyalarındaki `R#` etiketlerinden üretildi). ATDD: `atdd/M6.1.md`.
- **Testler:** Temiz klonda `supabase db reset && supabase test db` → 11 dosya, 224 test, PASS (önceden 208); `flutter analyze` → sorun yok; `flutter test` → 716/716 geçti.
- **Sorun / karar:** Karar notu: matrisde ✗ hücre çıkmadı, Issue açılmadı. İlk R16 denemesi iki test hatası verdi (Türkçe ondalık "71,5" ve grafikte ikinci etiket); ikisi de testteydi, veri sızıntısı yoktu. Matris etiket taramasına dayanır; hücre içerikleri tek tek yeniden doğrulanmadı. Gerçek cihazda bildirim iptali denenmedi.
- **Sıradaki:** M6.2 (bulgu yok, kısa), M6.K

## 2026-11-19 · M5.K · chore/m5k-kontrol
- **Haftalık özet (Hafta 5):** Paket P yapılıyor (G5.0 işaretli). `main`'de birleşmiş: BT5.1, BT5.2, BY5.1, BY5.3, G5.1, GC5.1 (Gamze'ye devredilmiş, planda `[x]`), GC5.2, M5.1, M5.2. Açık kalanlar: BY5.2 (Rapor metin incelemesi, Büşra Yaşar; GC5.2 birleştiği için artık başlanabilir) ve BT5.K, BY5.K, G5.K kontrolleri. Eksik veya hatalı bir şey bulunmadı, F görevi açılmadı. M5.1 ve M5.2'nin `[x]` işareti #155 ile geliyor.
- **Testler:** `main` (M5.2 sonrası) üzerinde `flutter analyze` → sorun yok; `flutter test` → 712/712 geçti. `supabase/` değişmedi (son M3.3); `supabase test db` çalıştırılmadı (Docker kapalı). `git grep storage|upload` `lib/features/report` içinde boş.
- **Sorun / karar:** Karar notu: PDF'in görsel kontrolü ve paylaşım penceresi gerçek cihazda denenmedi (okul projesi); PDF üretimi birim testle, paylaşım akışı widget testle doğrulandı. Bu eksik, BY5.2 incelemesi için örnek PDF üretilirken ayrıca görülecek.
- **Sıradaki:** M6.1 (güvenlik matrisi), M7.3

## 2026-11-18 · M5.2 · test/m5-rapor-izolasyonu
- **Yapılan:** `test/widget/security/report_isolation_test.dart` (3 test): A → B ve A → çıkış → B geçişlerinde rapor önizlemesinde A'nın ölçümü, randevusu, sorusu ve adı yok. Sonuç `docs/guvenlik/test-sonuclari.md`'ye eklendi. ATDD: `atdd/M5.2.md`.
- **Testler:** `flutter analyze` → sorun yok; `flutter test` → 712/712 geçti.
- **Sorun / karar:** Karar notu: plandaki yerel Supabase'de iki hesapla elle deneme yapılmadı (okul projesi, Docker kapalı); test sonuçları dosyasında "Yapılmayanlar" olarak belirtildi. Test sahte depolarla çalışır, RLS'i pgTAP kanıtlar.
- **Sıradaki:** M5.K

## 2026-11-18 · M5.1 · feature/m5-rapor-paylasimi
- **Yapılan:** Paylaşmadan önce bilgilendirme diyaloğu (Paylaş / Vazgeç); `reportFileName` → `yanibasi-rapor-YYYYMMDD.pdf`; `shareReportFile` geçici dosyayı paylaşım bitince, iptalde veya hatada siliyor (`try/finally`). ATDD: `atdd/M5.1.md`.
- **Testler:** `flutter analyze` → sorun yok; `flutter test` → 709/709 geçti. `git grep storage|upload` `lib/features/report` içinde boş. Gerçek cihazda paylaşım denenmedi (okul projesi).
- **Sorun / karar:** Yok. Mevcut ekran testleri diyalog adımını içerecek şekilde güncellendi.
- **Sıradaki:** M5.2

## 2026-11-18 · GC5.2 · feature/gc5-pdf
- **Yapılan:** `pdf`, `share_plus`, `path_provider` eklendi; Noto Sans Regular/Bold + OFL lisansı `assets/fonts/`. `report_pdf_builder.dart` (`buildReportPdf`, içerik önizlemeyle aynı sıra), `report_share.dart` (geçici dosyaya yaz + `SharePlus.instance.share`; `reportSharerProvider`), önizleme ekranında "Paylaş" bağlandı (`isGenerating`, hata → genel mesaj). Ekran ve PDF'in ortak biçimleri `report_format.dart`'a çıkarıldı. ATDD: `atdd/GC5.2.md`.
- **Testler:** `flutter analyze` → sorun yok; `flutter test` → 705/705 geçti. `git grep storage|upload` `lib/features/report` içinde boş. Gerçek cihazda paylaşım penceresi ve PDF'in görsel kontrolü yapılmadı (okul projesi).
- **Sorun / karar:** Karar notu: GC5.1 planda `[x]` ve dosyaları `main`'de, ama commit başlığı `GC5.1:` ile başlamıyor; bağımlılık bu nedenle dosya ve plan işaretine bakılarak sağlanmış sayıldı. `report_preview_screen_test.dart`'taki "Paylaş kapalı" beklentisi GC5.2 gereği "açık" olarak güncellendi. Dosya adı M5.1'e kadar sabit `yanibasi-rapor.pdf`; diyalog ve silme M5.1'de.
- **Sıradaki:** M5.1, M5.2

## 2026-11-18 · M4.K · chore/m4k-kontrol
- **Haftalık özet (Hafta 4):** Hafta 4'ün bütün görevleri `main`'de birleşmiş ve planlarda `[x]` (BT4.1–BT4.4, BY4.1, BY4.2, BT4.3 devralınmış, GC4.1/GC4.3 → Büşra Yaşar'a devredilmiş, G4.1, G4.2, M4.1, GC4.2, M4.2); kontrol maddeleri BT4.K, BY4.K, G4.K `[x]`. Açık kalan F görevi yok, yeni F görevi açılmadı.
- **Testler:** `main` üzerinde son CI (#142, #143) yeşil; `flutter test` → 691/691, `flutter analyze` → sorun yok (M4.2 PR'ında yerelde). `supabase/` son olarak M3.3'te (#101) değişti, o zamandan beri değişmedi; `supabase db reset && supabase test db` bu oturumda **çalıştırılamadı** (Docker kapalı), son geçen sonuç 10 dosya / 208 test.
- **Sorun / karar:** Karar notu: gerçek Android cihaz bildirim denemeleri (bildirim gelmesi, yeniden başlatma, izin reddi, çıkış) yapılmadı; okul projesi olduğu için kod ve testlerle doğrulandı. Debug APK derlemesi takılıp durduruldu, Gradle desugaring ve manifest ayarlarının derlendiği doğrulanmadı; cihazda derleme hatası çıkarsa ilk bakılacak yer burası.
- **Sıradaki:** M5.1, M5.2 (BY5.3 birleşti)

## 2026-11-18 · M4.2 · feature/m4-bildirim-gizliligi
- **Yapılan:** `reminder_text.dart` (`reminderTitle`, `reminderBody`; yalnızca zaman alır); scheduler metni buradan alıyor. Randevu formunda hatırlatma seçili ve bildirim izni kapalıysa kayıt sonrası "Bildirim izni kapalı, hatırlatma gönderilemez." bilgisi. Çıkışta `cancelAll` GC4.2'deki `reminderSyncProvider` ile zaten var (testli). ATDD: `atdd/M4.2.md`.
- **Testler:** `flutter analyze` → sorun yok; `flutter test` → 691/691 geçti. Kilit ekranı ve gerçek cihaz denemesi yapılmadı (okul projesi, kapsam dışı).
- **Sorun / karar:** Karar notu: `docs/guvenlik/test-sonuclari.md` cihaz kaydı eklenmedi, cihaz denemesi yapılmadığı için. Bilgi, kayıt başarılı olduktan sonra SnackBar ile verilir; kaydı engellemez.
- **Sıradaki:** M4.K

## 2026-11-18 · GC4.2 · feature/gc4-bildirimler
- **Yapılan:** `flutter_local_notifications`, `timezone`, `flutter_timezone` eklendi; Android desugaring ve boot receiver'ları (kesin alarm izni yok). `reminder_scheduler.dart` (nötr metin, `inexactAllowWhileIdle`, `notificationIdFor`), `reminder_sync.dart` (`reminderSyncProvider`), izin isteği `AppointmentActionsController.save` içinde (hata kaydı bozmaz). ATDD: `atdd/GC4.2.md`.
- **Testler:** `flutter analyze` → sorun yok; `flutter test` → 676/676 geçti. Gerçek cihaz denemeleri (bildirim gelmesi, yeniden başlatma, izin reddi, çıkış) **henüz yapılmadı**; `docs/test-kayitlari/cihaz-hafta4.md` cihazda denenince yazılacak.
- **Sorun / karar:** Karar notu: `reminderSyncProvider` plandaki gibi `AppShell`'e değil `YanibasiApp`'e bağlandı; `AppShell` çıkışta dispose olur ve `cancelAll` çalışamazdı. Fake'ler `test/fake/` altında (plandaki `test/fakes/` yanlış). `pump_app.dart` ve form ekranı testi gerçek eklenti çağrılmasın diye fake scheduler ile override edilir.
- **Sıradaki:** M4.2 (cihaz denemesi sonrası), M4.K

## 2026-11-01 · M3.K · chore/m3k-kontrol (kapanış)
- **Haftalık özet (Hafta 3, kapanış):** İlk kontrolde (#92) açık kalan M3.3 (S) #101 ile `main`'e birleşti; plan satırları `[x]` yapıldı. Meyrem'in hafta 3 işleri tamam. Hafta 3'te paket S'den yalnızca BT3.5 (Büşra Tıraş) ve BY3.2 (Büşra Yaşar) açık; bunlar başkasının görevi, F görevi gerekmedi.
- **Testler:** `main` (45b0a84) üzerinde `supabase db reset && supabase test db` → 10 dosya, 208 test PASS; `flutter analyze` → sorun yok; `flutter test` → 494/494 geçti.
- **Sorun / karar:** Bulutta `symptom_logs` politikaları henüz uygulanmadı (M3.3 migration'ı için `db push` Büşra Tıraş'ın işi); Dashboard kontrolü bu yüzden yapılmadı.
- **Sıradaki:** GC4.2, M4.2

## 2026-11-01 · M3.3 · feature/m3-belirti-rls
- **Yapılan:** `20261101140000_rls_symptom_logs.sql` (4 GRANT + 4 politika, `to authenticated`, `for all` yok); `050-symptom-logs.test.sql` (R1–R7, R9, olumlu, severity 0/6, geçersiz symptom, not 500/501). ATDD: `atdd/M3.3.md`. M3.2 birleşmiş olduğundan planda `[ ]` → `[x]` yapıldı.
- **Testler:** `supabase db reset && supabase test db` → 10 dosya, 208 test, PASS (migration öncesi 050 kırmızıydı); `flutter analyze` → sorun yok; `flutter test` → 494/494 geçti.
- **Sorun / karar:** Yok. Buluta `db push` yapılmadı (Büşra Tıraş'ın işi).
- **Sıradaki:** GC4.2, M4.2 (M3.K, M3.3 birleşince kapatılacak)

## 2026-11-01 · M3.K · chore/m3k-kontrol
- **Haftalık özet (Hafta 3):** M3.1 `[x]` (040: 55 test, RLS + şekil + R7). M3.2 `[x]` (denetim belgesi var, `debug: false`, regresyon testi; açık kritik bulgu yok). M3.3 (S) `[ ]` kaldı: BT3.4 henüz yok, paket S kararı 4 Kasım. F görevi açılmadı.
- **Testler:** `supabase db reset && supabase test db` → 9 dosya, 176 test, PASS; `flutter analyze` → sorun yok; `flutter test` → 482/482 geçti (`main` c99141d).
- **Sorun / karar:** Bulut tarafında `health_measurements` politikalarının yerelle aynı olduğu Dashboard'da elle kontrol edilmedi (CLI projeye bağlı değil); kullanıcıdan bekleniyor.
- **Sıradaki:** M3.3 (S, paket kararı ve BT3.4 sonrası), GC4.2, M4.2

## 2026-11-01 · M3.2 · chore/m3-log-denetimi
- **Yapılan:** `lib/` log ve hata mesajı denetimi; `docs/guvenlik/log-denetimi.md` (2 bulgu). B1: `Supabase.initialize` varsayılanı `debug = kDebugMode` idi, `debug: false` yapıldı. `test/unit/security/log_rules_test.dart` (4 test) regresyon için eklendi. ATDD: `atdd/M3.2.md`. M4.1 birleşmiş olduğundan planda `[~]` → `[x]` yapıldı.
- **Testler:** `flutter analyze` → sorun yok; `flutter test` → 479/479 geçti. `supabase/` değişmedi.
- **Sorun / karar:** Karar notu: denetim statik tarama; paket çalışma zamanı logları elle denenmedi.
- **Sıradaki:** M3.K (M3.2 birleşince); M3.3 (S) paketi kararı ve BT3.4'e bağlı

## 2026-11-01 · M4.1 · feature/m4-randevu-rls
- **Yapılan:** `appointments`, `appointment_questions` (dört işlem) ve `checklist_progress` (select/insert/delete, UPDATE yok) için GRANT + politika migration'ları ve üç pgTAP dosyası. M2.K ve BY4.2 `[x]` yapıldı; ANA-PLAN Hafta 2 maddeleri işaretlendi (Meyrem yetkisi).
- **Testler:** `supabase db reset && supabase test db` → 8 dosya, 121 test, PASS (060: 31, 070: 26, 080: 22). Flutter kodu değişmedi, `flutter test` çalıştırılmadı.
- **Sorun / karar:** Karar notu: `appointment_questions`'ta `user_id = B` ile kendi randevuna ekleme beklediğim `23503` yerine `42501` döndü (`with check` bileşik FK'den önce); test gözlenen güvenli davranışa göre yazıldı. Gerçek PostgREST isteği (`/supabase-check`) ve mutasyon denemesi yapılmadı.
- **Sıradaki:** M3.K (M3.1 birleşince), M3.2 (BT3.3'ü bekliyor)

## 2026-11-01 · M3.1 · feature/m3-olcum-rls
- **Yapılan:** `rls_health_measurements` migration'ı (dört işlem için GRANT, işlem başına dört politika, `anon` yetkisi yok) ve `040-health-measurements.test.sql` (55 test: yetki/politika, R1–R7, R9, her tür için olumlu satır, şekil, aralık sınırları, not). Şekil, aralık ve not testleri ihlal edilen kısıtın adını da doğrular. Sonuçlar `docs/guvenlik/test-sonuclari.md`'de. ATDD: `atdd/M3.1.md`. M2.K birleşmiş olduğundan `[x]` yapıldı.
- **Testler:** Migration'sız `040` kırmızı (yetki hatası); migration ile `supabase db reset && supabase test db` → 6 dosya, 97/97 geçti (iki kez üst üste). Yerel REST sondası beklenen sonuçları verdi. `dart format` temiz; `flutter analyze` → No issues found; `flutter test` → 423/423 geçti.
- **Sorun / karar:** Karar notu: UPDATE yetkisi plandaki gibi tablo geneli (M2.1 ile aynı); sahipliği `with check` ve bileşik FK korur. Bilerek denendi: INSERT `with check (true)` yapılınca R5 kırmızı oldu (geri alındı). UPDATE `with check (true)` yapılınca R6 yine `42501` aldı, çünkü `where` içeren güncellemede yeni satırı SELECT politikası da denetliyor; R6 iki katmanla korunuyor, bu bozmayla kırmızıya dönmez.
- **Sıradaki:** M3.2 (BT3.3 bekliyor)

## 2026-11-01 · Plan duyuruları · docs/plan-duyurulari
- **Yapılan:** Plan başlarına duyuru satırı eklendi, `/durum` bunları gösterir. BT3.M kapatıldı; G3.2 ve GC3.1 BT3.2'ye bağlandı.
- **Testler:** Belge değişikliği.
- **Sorun / karar:** Karar notu: BT3.2 (#76) M3.1'den önce birleşti, gerçek istek denemesi yapılmadı. Bu ölçüt BT3.3'e taşındı ve BT3.3'e M3.1 bağımlılığı eklendi. Devralmada ekibe haber verme şartı kaldırıldı; dal hemen push edilir.
- **Sıradaki:** M3.1

## 2026-11-01 · M2.K · chore/m2k-kontrol
- **Yapılan:** Hafta 2 kontrolü. M2.1 (`030-pregnancies`, 18 test), M2.2 (`database` işi `ci.yml` içinde) ve M2.3 (`session_switch_test.dart`) `main` üzerinde denendi. Buluttaki `pregnancies` politikaları Dashboard'dan yerelle karşılaştırıldı: select/insert/update, hepsi `authenticated`, delete yok; isimler ve komutlar aynı (koşul ifadeleri görüntüde görünmedi, gözle doğrulanmadı). M2.3 birleştiği için `[x]` yapıldı.
- **Testler:** `supabase db reset && supabase test db` → 5 dosya, 42/42 geçti; `flutter analyze` temiz; `flutter test` → 407/407 geçti.
- **Sorun / karar:** Yok; F görevi açılmadı. Not: `database` CI işi `supabase/` değişmeyen PR'larda adımları atlıyor (tasarım gereği); #74'te bu yüzden 8 sn sürdü.
- **Sıradaki:** M3.1 (BT3.1 `main`'de birleşmiş, bağımlılık sağlandı)

## 2026-11-01 · M2.3 · test/m2-oturum-degisimi
- **Yapılan:** `test/widget/security/session_switch_test.dart` (W8, 3 senaryo): A → çıkış → B, çıkışsız A → B, B'nin gebeliği yok. Kullanıcıya göre veri dönen depo sarmalayıcıları ve `_TestUser` Notifier kullanıldı. ATDD: `atdd/M2.3.md`. M1.K `origin/main`'de birleşmiş olduğundan `[x]` yapıldı.
- **Testler:** `flutter test` → 407/407 geçti; `flutter analyze` temiz. Bilerek denendi: `ActivePregnancyController` içinde `ref.watch(currentUserIdProvider)` → `ref.read` yapılınca 3 test de kırmızı oldu (geri alındı). `supabase/` değişmedi.
- **Sorun / karar:** Yok. M1.K planda hâlâ `[~]` idi, birleşmiş olduğu için `[x]` yapıldı.
- **Sıradaki:** M2.K (M2.3 birleşince)

## 2026-10-26 · M2.1 · feature/m2-pregnancies-rls
- **Yapılan:** `rls_pregnancies` migration'ı (kod-kaliplari §9 aynen, DELETE yok) ve `030-pregnancies.test.sql` (18 test: R1, R2, R3, R5, R6, R9, R12, R13, kısıtlar, olumlu senaryolar). ATDD: `atdd/M2.1.md`.
- **Testler:** `supabase db reset && supabase test db` → 42/42 geçti (iki kez üst üste); `anon` için GRANT yok, `authenticated` yalnızca select/insert/update. Flutter koduna dokunulmadı.
- **Sorun / karar:** Karar notu: UPDATE yetkisi plandaki gibi tablo geneli (sütun kısıtı yok); `id`/`created_at` istemciden değişebilir, politika `user_id` sahipliğini koruyor. Gerekirse sütun kısıtı sonraki migration'da.
- **Sıradaki:** M2.3 (G2.2, BT2.2 bekliyor)

## 2026-10-26 · M1.3 (galeri) · feature/m1-riza-galeri
- **Yapılan:** Görünüm galerisine (`lib/main_gorunumler.dart`) rıza akışı eklendi: giriş/kayıt → `ConsentView` (kutu işaretsiz, işaretlenmeden "Onayla" kapalı) → ana sayfa. Profil'de "Rızamı geri al" → onay diyaloğu → onaylanınca rıza ekranı; "Çıkış yap" giriş ekranına döner. Rıza durumu yalnızca bellekte (sentetik, kalıcı değil): aynı oturumda çıkış yapıp tekrar giren demo hesap rıza ekranını görmez, yeni kayıt görür. Onay diyaloğu `ProfileScreen`'den `withdraw_consent_dialog.dart`'a taşındı; galeri ve ekran aynı diyaloğu kullanıyor. `ProfileView`, `redirect.dart`, router ve controller'lara dokunulmadı; paket eklenmedi.
- **Testler:** `dart format` → değişiklik yok; `flutter analyze` → No issues found; `flutter test` → 192/192 geçti (`gorunum_galerisi_test.dart`: 3 → 8 test; rıza adımı, kapalı "Onayla", kayıt sonrası rıza, rıza ekranında çıkış, geri almada vazgeç/onayla, çıkış sonrası rızanın bellekte kalması). `profile_screen_test.dart` diyalog testleri değişmeden geçiyor.
- **Sorun / karar:** Karar notu: Galeri bu akışı sunum için gösterir; gerçek yönlendirme main'deki M1.3 ile çalışır.
- **Sıradaki:** M2.1 (BT2.1 bekliyor)

## 2026-10-26 · M1.K · chore/m1k-kontrol
- **Yapılan:** M1.1–M1.4 `main` üzerinde denendi. M1.4 (#33) birleşmişti, planda `[x]` yapıldı. M1.3'ün "DB'de rıza damgası" ölçütü yerel Supabase'de REST ile denendi: demo hesapla `PATCH profiles` → `consent_version = '2026-10-v1'`, `health_data_consent_at` dolu; deneme hesabı silindi. Docker Desktop kapalıydı, açıldı (container/imaj silinmedi).
- **Testler:** `supabase db reset && supabase test db` → 24/24 geçti; `dart format` temiz; `flutter analyze` → No issues found; `flutter test` → 187/187 geçti.
- **Sorun / karar:** Bulut demo projesinde `profiles` politikası karşılaştırması (adım 3) yapılmadı: BT1.6 sonrası, M7.1'de yapılacak. Emülatörde elle denenmeyenler duruyor: kayıt→rıza→ana sayfa akışı, B'nin profil ekranında A'nın adı yok, "rıza damgası" uygulama üzerinden. "B satır kimliğini A'nınkiyle değiştiremez" M6.1 matrisinde (R10, `020-profiles` zaten `42501` ile kapsıyor). F görevi açılmadı.
- **Sıradaki:** M2.1 (BT2.1 bekliyor)

## 2026-10-26 · M1.4 · docs/m1-guvenlik-testi-sonuclari
- **Yapılan:** Yerel Supabase'de iki demo hesapla 9 deneme (anon, çapraz select/PATCH/DELETE/INSERT); sonuçlar `docs/guvenlik/test-sonuclari.md`. Docker Desktop yeniden başlatıldı (imaj/container silinmedi).
- **Testler:** `supabase test db` → 24/24 geçti; tüm denemeler beklenen sonucu verdi.
- **Sorun / karar:** Arayüzden (emülatör) kontrol yapılmadı. Plandaki dal adı `docs/m1-guvenlik-testi` eski bir worktree tarafından tutulduğu için `docs/m1-guvenlik-testi-sonuclari` kullanıldı.
- **Sıradaki:** M1.K (M1.1–M1.4 bitti), M2.1 (BT2.1 bekliyor)

## 2026-10-26 · M1.3 · feature/m1-riza
- **Yapılan:** Adım 3–5: `ConsentScreen` (recordConsent, çıkış), `redirectFor`'a `ConsentGate consent` ve kural 4, `router.dart`'ta `consentGateProvider` + refresh, ProfileScreen'de "Rızamı geri al" onay diyaloğu ve `withdrawConsent`. Bağımlılıklar Meyrem'in isteğiyle onun adına yapıldı: BT1.4 (#25), BT1.5 (#26), G1.4 (#27). Planda M0.1, M1.1, M1.2, M2.2 `[x]` yapıldı (birleşmişlerdi).
- **Testler:** `flutter test` → 166/166 geçti; analyze ve format temiz. `supabase/` değişmedi.
- **Sorun / karar:** Karar notu: `redirectFor(consent:)` zorunlu parametre (varsayılan yok). Profil okunamazsa rıza "yok" sayılır, rıza ekranı gösterilir. Test yardımcısı `pumpRouterApp` oturum ve rıza durumunu `session`/`consent` parametreleri ve `tester.setSession/setConsent` ile yönetir. Eksik: "DB'de damga ve sürüm yazılı" kabul ölçütü yerel Supabase ile elle denenmedi, bu yüzden `[ ]`; kayıt→rıza→ana sayfa akışı cihazda denenmedi. BT1.4, BT1.5, G1.4 satırlarını sahipleri kendi planında `[x]` yapmalı (kural 11).
- **Sıradaki:** M1.4

---

## 2026-10-25 · M1.3 (kısmi: adım 1–2) · feature/m1-riza
- **Yapılan:** `consent_texts.dart` (sürüm `2026-10-v1`, metin, onay kutusu etiketi) ve `ConsentView` (işaretsiz kutu, kutu işaretlenene kadar devre dışı "Onayla", "Çıkış yap", öğrenci projesi uyarısı, hata ve gönderiliyor durumları) + 7 widget testi. Bölge `docs/ortam.md`'den (Tokyo).
- **Testler:** `flutter test` → 65/65 geçti; `flutter analyze` → No issues found. Yerel Flutter 3.47.7.
- **Sorun / karar:** M1.3 `[ ]` kaldı: adım 3–5 (`consent_screen`, `redirect.dart`, ProfileView geri alma) BT1.5 ve G1.4'ü bekliyor. Karar notu: Commit başlığı bilerek `M1.3 (kısmi):`; `/durum` `M1.3:` aradığı için görevi bitmiş saymasın. Karar notu: Testlerde 360x640 ve 1.3 yazı ölçeğinde kutu ve düğme ekran dışına kaydığı için `ensureVisible` kullanıldı.
- **Sıradaki:** BT1.5 ve G1.4 birleşince M1.3 adım 3–5.

## 2026-10-26 · M2.2 · chore/m2-ci-veritabani
- **Yapılan:** `ci.yml`'e `database` işi (CLI 2.122.0, `dorny/paths-filter`; `supabase db start` + `supabase test db`) eklendi; dal M1 dalının üstüne alınıp push edildi.
- **Testler:** CI `database` işi yeşil (24/24). Bilerek `020-profiles` içindeki bir beklenen değer bozuldu → `database` işi kırmızı ("Failed 1/19 subtests", run 40301007205); geri alındı → yeşil (run 40301405275). `flutter` işi bu dalda kırmızı: `lib/main.dart` içindeki `ColorScheme.fromSeed` tasarım yasağı adımına takılıyor; bu #7 tabanında G1.1 temasının olmamasından, M1/M2 değişikliğiyle ilgisi yok, main'e rebase sonrası kaybolması beklenir.
- **Sorun / karar:** `supabase db start` bu CLI sürümünde migration'ları uyguladı (devir notundaki çekince gerekmedi). Gamze'den `database` işini zorunlu status check yapması istenecek (dal koruması onun).
- **Sıradaki:** M1.3.

## 2026-10-25 · M1.1, M1.2 · feature/m1-profiles-rls
- **Yapılan:** BT1.2 dalının (`feature/bt1-profiles-tablosu`, PR #7) üstüne yazıldı: `supabase/tests/database/` altında `000-setup-tests-hooks.sql` (basejump yardımcıları 0.0.6 gömülü), `001-smoke`, `010-rls-enabled`, `020-profiles` (19 test), test klasörü README'si; `20261025120000_rls_profiles.sql` (grant + `profiles_select_own`, `profiles_update_own`).
- **Testler:** 2026-10-26, Wi-Fi'de `supabase db reset && supabase test db` → 4 dosya, 24/24 geçti (000: 1, 001: 3, 010: 1, 020: 19); ikinci üst üste çalıştırma da 24/24 (iz bırakmıyor). `supabase start` ilk kez ~4,9 dk sürdü. İlk çalıştırmada iki hata çıktı, ikisi de düzeltildi: (1) `000-setup-tests-hooks.sql` TAP planı üretmediği için pg_prove "No plan found" verdi → dosyanın sonuna `plan(1)` + `has_function('tests','create_supabase_user',…)` bloğu eklendi (plan M1.1 adım 1'deki "tek testlik doğrulama bloğu" da buydu); (2) `020-profiles` `plan(20)` diyordu ama dosyada 19 doğrulama var → plan 19 yapıldı; hiçbir doğrulama silinmedi/zayıflatılmadı, sayım hatası idi.
- **Sorun / karar:** Karar notu: dbdev yerine yardımcı SQL'i (basejump 0.0.6, MIT) gömdüm; dbdev her çalıştırmada ağ ister. Karar notu: Test klasörü açıklaması `supabase/tests/database/README.md`'de (`supabase/README.md` BT1.1'in dosyası, henüz yok); BT1.1 bitince oraya bağlantı eklenir. Dal PR #7'nin üstünde; #7 birleşince `git rebase --onto origin/main <eski-bt-ucu>` ile main'e taşınacak.
- **Sıradaki:** PR (#7 birleşmediği için `feature/bt1-profiles-tablosu` tabanına), ardından M2.2.

## 2026-10-25 · Plan dışı: `baslat.bat` · chore/baslat-bat
- **Yapılan:** Kökte tek tıkla başlatıcı `baslat.bat`: [1] geliştirme (yerel Supabase + `.env.local.json`, debug), [2] demo (bulut + `.env.demo.json`, `--release`), [3] görünüm galerisi (`lib/main_gorunumler.dart`, Supabase gerekmez). Flutter 3.47.7 değilse en başta durur; Docker, Supabase CLI, ortam dosyası, cihaz ve cihaz izni için ne yapılacağını yazan hata mesajları var. `.gitattributes`'a `*.bat text eol=crlf` eklendi.
- **Testler:** Gerçek Flutter 3.47.7 ile sürüm kontrolü ve galeri yolu cihaz adımına kadar çalıştı. Cihaz bulundu, `adb reverse`, Supabase başlat/başlamadı, demo dosyası yok/yerel adres ve cihaz izni verilmemiş dalları sahte `flutter`/`adb`/`docker`/`supabase` ile sınandı. Gerçek telefonda ve gerçek yerel Supabase'le henüz denenmedi.
- **Sorun / karar:** Karar notu: gerçek telefon + yerel Supabase'de `.env.local.json` `10.0.2.2` gösteriyorsa `adb reverse tcp:54321` kurulur ve adres `--dart-define=SUPABASE_URL=http://127.0.0.1:54321` ile ezilir (flutter_tools'ta `--dart-define`, dosyadaki aynı anahtardan önceliklidir); dosyada başka adres varsa dokunulmaz. Demo yolu yerel adresli `.env.demo.json`'ı reddeder (ANA-PLAN §9.1). Dış araçlar `call` ile çağrılır; npm'le kurulan `supabase.cmd` aksi halde betiği sessizce bitirir.
- **Sıradaki:** Planımdaki sıradaki iş (`/durum meyrem`)

## 2026-10-25 · Birleştirme (G1.2, GC0.1, BY2.3, GC1.2) · chore/birlestirme-g1-gc-by2
- **Yapılan:** PR'ı açılmamış dört dal (`chore/g1-uygulama-kimligi`, `chore/gulbahar-baslangic`, `docs/by2-esik-teyidi`, `feature/gc1-gorunumler`) tek dalda merge commit'leriyle birleştirildi; her görevin `<ID>:` commit'i squash mesajında kalır. Ayrıca #8 (`feature/bt1-auth`) dalından commit'lenmiş `supabase/.temp/` (yerel `start-secrets/.../docker.env` dahil) ve `supabase/.branches/` çıkarıldı, `supabase/.gitignore` eklendi (#7 ile aynı içerik).
- **Testler:** Yerel sürüm farkı nedeniyle kopyada doğrulandı (Flutter 3.44.7; yalnızca kopyada SDK `^3.12.0`, `intl` `^0.20.2`): `dart format` → değişiklik yok; `flutter analyze` → No issues found; `flutter test` → 58/58 geçti. Kesin kanıt CI'dır.
- **Sorun / karar:** Karar notu: GC1.2 ile G1.1 çakışmasında `lib/app/theme.dart` ve `lib/core/widgets/app_card.dart` için GC1.2 sürümü alındı — ANA-PLAN'a göre dosya sahibi Gülbahar, renk rolleri `tasarim-kurallari.md` ile birebir (main'deki sürümde `primaryContainer`/`surfaceContainerHighest` kurala aykırıydı), `AppColors`/`buildAppTheme()` adları korundu; main'deki ikonlu `AppCard` hiçbir yerde kullanılmıyordu. Geçici `lib/core/constants/disclaimers.dart` silindi, görünümler G1.1'in `lib/features/content/domain/disclaimers.dart` dosyasını kullanıyor (profildeki genel uyarı metni G1.1 sürümüne döndü). Karar notu: #8'deki `docker.env` içindeki JWT secret Supabase CLI'nın herkesçe bilinen varsayılan değeri, URL Docker iç adresi; gerçek anahtar sızmadı, anahtar yenilemeye gerek yok.
- **Sıradaki:** Planımdaki sıradaki iş (`/durum meyrem`)

## 2026-10-25 · M0.1 · chore/meyrem-baslangic
- **Yapılan:** Kurulum tamamlandı: Flutter 3.47.7 (bu makinede doğrudan kurulu, FVM gerekmedi), `core.hooksPath`, `.env.local.json`, Docker Desktop (motor 29.6.2), Supabase CLI 2.122.0 (scoop ile). Okuma listesi (security-and-privacy, testing-strategy §4, kod-kaliplari §9–10) sonraki görevlerde ilgili bölümler gerektikçe yeniden okunacak.
- **Testler:** `flutter test` → 58/58 geçti; `supabase --version` → 2.122.0; `docker info` → Server 29.6.2.
- **Sorun / karar:** Karar notu: Mobil internet olmadığı için `supabase start` ve Docker imaj indirmeleri Wi-Fi'li ortama bırakıldı; M1.1/M1.2 SQL'i internetsiz yazılır, çalıştırma Wi-Fi'de yapılır. Karar notu: Meyrem'in PR'ları yalnızca kendisi tarafından incelenip birleştirilir (Büşra Tıraş onayı beklenmez).
- **Sıradaki:** M1.1 (BT1.1 birleşince)

## 2026-10-18 · Proje temeli kuruldu · main (ekip kuralı öncesi, izinli doğrudan push)
- **Yapılan:**
  - Açık sorular Q1–Q16 karara bağlandı → `docs/open-questions.md` artık karar kaydı; ADR'ler ve konu belgeleri `Accepted`.
  - 5 kişisel plan (140 görev, haftalık K maddeleri, P/S koşullu paketler) ve 5 günlük; bağımlılıklar betikle denetlendi (eksik bağımlılık yok, döngü yok).
  - `.claude/`: `CLAUDE.md`, `/durum` ve yetkin360'tan uyarlanan `/atdd`, `/threat-model`, `/authz-test`, `/supabase-check`, `/verify`, `/red-team`, `/bitir`, `/handoff`; `rules/` altında flutter, tasarım, veritabanı, güvenlik, test kuralları.
  - `.github/`: CI (format, analyze, test), PR şablonu, `pre-push` kancası; `.gitattributes` (kanca LF kalsın).
  - Tasarım kuralları ve yumuşak palet: `docs/ui/tasarim-kurallari.md` (mor tonlar, degrade, yapay zekâ çağrıştıran tasarım yasak).
  - ANA-PLAN §9: Expo açıklaması kaldırıldı, telefonda çalıştırma/gösterim/APK rehberi yazıldı. README baştan yazıldı.
  - Düzeltmeler: release manifestine INTERNET izni, uygulama etiketi "Yanıbaşı", bozuk widget testi, `.env.example.json`, `.gitignore`; `linux/`, `macos/`, `windows/`, `web/` silindi; `lib/main.dart` yalnızca biçimlendirildi (CI format kontrolü için).
- **Testler:** Bu makinede Flutter 3.44.7 olduğu için repo kopyasında (SDK kısıtı yalnızca kopyada `^3.12.0`): `dart format` temiz, `flutter analyze` → No issues found, `flutter test` → 1/1 geçti. Kesin kanıt CI'dır (Flutter 3.47.7).
- **Sorun / karar:** Karar notu: hata rengi paletinde yoktu → `#9C4A3F` (yumuşak kiremit) eklendi; `#407C87` küçük metinde kontrastı sınırda olduğu için yalnızca büyük/kalın metin ve ikonda.
- **Sıradaki:** M0.1

## 2026-10-18 · — · —
- **Yapılan:** Plan oluşturuldu (2026-10-18): [plan.md](plan.md).
- **Testler:** —
- **Sorun / karar:** Yok
- **Sıradaki:** M0.1

## 2026-11-29 · YT0 · docs/yeni-tasarim-plani

- **Yapılan:** Yeni tasarım (v1.3, 42 ekran) onaylandı ve `docs/ui/yeni-tasarim/` altına eklendi; geçiş planı `docs/planlar/yeni-tasarim/plan.md` (YT1–YT12, YT-S akıllı saat uyarısı).
- **Karar notu:** Sarı tonu kayısı (#F9E3C3). "Yakınına haber ver" için seçenek A önerildi (YT-S0 kararı bekliyor).
- **Sıradaki:** YT0 (#206 kararı), sonra YT1.
