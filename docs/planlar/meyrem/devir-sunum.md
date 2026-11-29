# Devir notu: Final sunumu ve PowerPoint (PPTX) sürümü

- **Yazan:** Claude (Meyrem Şenge'nin oturumu), 2026-11-22
- **Devralacak:** Yeni bir Claude Code oturumu (Opus), Meyrem adına çalışır.
- **Arayüz işi ayrı bir oturumda yapılıyor:** [devir-frontend.md](devir-frontend.md). Bu oturum `lib/` altına dokunmaz.

---

## 1. Görev

1. Meyrem final sunumunun son hâlini **henüz incelemedi**. Önce onunla birlikte gözden geçir ve geri bildirimini uygula.
2. Sunumun **PowerPoint (.pptx) sürümünü** üret. Meyrem'in isteği: "PPTX şeklinde PowerPoint'ten olan versiyonunu diğer oturum yapsa güzel olur." `pptx` becerisini kullan; düzenlenebilir metin kutuları ve 16:9 olsun.
3. **Sunum renkleri** de konuşulacak (§5). Meyrem uygulamanın renkleri için "Tasarım renkleri hakkında da konuşacağız" dedi; uygulama renkleri değişirse sunum da ona uymalı.

**Takvim:** Sunum bu hafta, 3 gün içinde (2026-11-23 ile 11-25 arası). Sunumu **Meyrem yapacak**.

## 2. Dosyalar

| Dosya | Ne |
|---|---|
| `docs/sunum/final/Yanibasi-Final-Sunumu.html` | Şu anki sunum, 10 slayt. Tarayıcıda açılır. Ok tuşları ilerletir, `F` tam ekran, `N` konuşmacı notu (okuma metni), `Ctrl+P` ile PDF. Masaüstünde de bir kopyası var: `C:\Users\Meyrem\Desktop\Yanibasi-Final-Sunumu.html`. |
| `docs/sunum/final/Yanibasi-Sunum-Metni.txt` | Okuma metni, slayt slayt, yaklaşık 6–7 dakika. Aynı metin her slaydın `<aside>` notunda da var. Masaüstünde kopyası: `Desktop\Yanibasi-Sunum-Metni.txt`. |
| `docs/sunum/final/kaynak/` | Kaynak: `deck.css`, `slides/*.html` (bir dosya bir slayt), `viewer-head.html` / `viewer-tail.html` (tarayıcı oynatıcısı ve ikonlar) ve `derle.sh`. `sh docs/sunum/final/kaynak/derle.sh` HTML'i yeniden üretir. Slayt sırası `derle.sh` içindedir. |
| `docs/sunum/final/kaynak/slides/` (kullanılmayanlar) | `kurtarici-*`, `rapor-giris`, `rapor-guvenlik`, `hazirlik`, `kalite`, `teslim`, `sinirlar`, `ekip`, `yolculuk`, `demo`. Meyrem'in isteğiyle **çıkarıldılar**, geri koyma (§3). |
| `docs/sunum/arsiv/Yanibasi-2-Hafta-Sunumu.pdf` | Ekibin 2. hafta sunumu (14 sayfa). Görsel dil için referans: Nunito yazı tipi, telefon çerçevesinde **gerçek ekran görüntüleri**, petrol renkli vurgu slaytları, "kim ne yaptı" satırları. |
| `docs/sunum/arsiv/Yanibasi-7-Haftalik-Program.pdf` | Ders için hazırlanan 7 haftalık program: hedefler, haftalık teslimler, "zaman kalırsa" listesi. Programın kuralı: **çalışmayan özellikler tamamlanmış gibi sunulmaz.** |

Daha önce claude.ai üzerinde bir artifact sürümü yayınlanmıştı. Meyrem hesap değiştirince silindi, o bağlantı artık çalışmıyor. Artifact'e güvenme, dosya üret.

## 3. Meyrem'in sunumla ilgili bütün istekleri (bu oturumda, sırasıyla)

1. **"Bu hafta sunumu ben yapacağım."** 6. ya da 7. hafta bu hafta bitmiş olmalı; 3 gün var.
2. **"Final sunumu olacağı için gösterişli ve vurucu her şey olması gerek."**
3. **Kapsam:** "En son ölçümler ekranının yapıldığı 3. haftayı eklemiştik. Doktora gönderilen PDF özelliğinden beri sunum yapmadık. O yüzden o özellikten sonra olan tüm özellikler olmalı." Yani son sunum 3. haftaya kadardı; bu sunum **4–7. haftaları** anlatır: randevular, hatırlatma, hastane çantası, PDF rapor, entegrasyon, güvenlik, final.
4. **"Bitmemiş işlerden de eklenebilecek şeyler varsa eklersin."**
5. **Renk:** "Kullanılan krem rengini beğenmedim. Onun yerine görseldeki bej ton kullanılabilir mi? Ya da tam beyaz? Uygulama çok karartıcı duruyor." Gönderdiği görsel açık bej, dikey çizgili bir panel (yaklaşık `#EDE5DA`). Sunum beyaz `#FFFDF9` ve bej `#EDE5DA` zeminlerle yapıldı.
6. **Birinci geri bildirim ("Yok beğenmedim sunumu"):**
   - "Öncelikle kimin o 4 hafta boyunca ne yaptığı **başta** gösterilsin."
   - "Gereksiz şeyler kalksın."
   - "Hiç etkileyici değil. Ben sunacağım için biraz daha etkileyici ve çok fazla beğeni alabileceğim şekilde tasarlanmasını isterdim."
   - "Mesela teknik şeyler de olabilir. Çok önemli, gözden kaçabilecek teknik kurtarıcı şeyler gibi."
7. **İkinci geri bildirim, çok önemli:** "UTC+3 tarih kayması, 30 Ekim'deki Supabase yetki değişikliği ve release APK'da eksik internet izni. Bu riskleri anlatmam gerçekten komik. O yüzden ekleme. Kimseye faydası olmayan şeyler bunlar. Senden daha iyisini beklerdim. Neyse, **ekleme risk falan**."
   - → "Kurtarıcılar" bölümü tamamen çıkarıldı.
   - **Teknik risk, hata hikâyesi ya da "şu olmasaydı şu olurdu" anlatımı ekleme.**
8. **Ekip slaytı için:** "Burada çok fazla teknik anlatım var. Anlatırken zorlanmayacağım şekilde değişebilir." → Maddeler sade dile çevrildi; "RLS", "pgTAP", "veri katmanı" gibi terimler çıktı.
9. **Rapor tekrarı:** "Bunu zaten 2 sayfa önce dememiş miydik? Soru ekle vs. diye? Ona dahil değil mi?" → Ayrı "Doktora, kendi verinle git" giriş slaytı kaldırıldı; başlık rapor akışı slaytına taşındı.
10. **"En son bana bir tane de okuma metni yaz."** → `Yanibasi-Sunum-Metni.txt` yazıldı ve notlara kondu.
11. **"Bu kısım [Canlı demo slaytı] olmasa da olur, canlı demoyu telefondan gösteririz hocaya."** → Demo slaytı kaldırıldı. Demo telefondan yapılacak.
12. **"Sunumun son hâlini henüz incelemedim. PPTX şeklinde PowerPoint'ten olan versiyonunu diğer oturum yapsa güzel olur."**
13. **"Rapora tasarım renkleri hakkında da konuşacağımızı yaz."** → §5.

**Çıkarım (Meyrem'in tarzı):**
- Sade, rahat okunur, kişi odaklı bir anlatım istiyor.
- Etkileyici olmalı ama **görünen sonuçla**: ekranlar, rakamlar, kim ne yaptı. Teknik iç ayrıntıyla değil.
- Gereksiz ve tekrar eden slayt istemiyor.
- Kısa yazılmış somut seçenekleri seviyor.
- Bir şeyi beğenmezse açıkça söylüyor. Ona göre değiştir; savunmaya geçme.

## 4. Şu anki slaytlar (10)

Okuma metninin tamamı `Yanibasi-Sunum-Metni.txt`'de.

| # | Dosya | İçerik |
|---|---|---|
| 1 | `cover` | Bej zemin. "Yanıbaşı", "Gebelik yolculuğunda, her hafta yanı başında.", Flutter, Supabase ve Android etiketleri, dört isim. Sağda telefon çizimi (temsilî ana sayfa: Ayşe, 24. hafta, yaklaşan randevu, hastane çantası). |
| 2 | `ekip-isler` | "Dört haftada kim ne yaptı?" Dört kart, her birinde tamamlanan iş sayısı ve 4 sade madde: Gamze 8, Büşra Tıraş 9, Büşra Yaşar 9, Meyrem 11 (vurgulu kart). Toplam 37. Haftalık kontrol (K) işleri sayılmadı. Kimlik listesi slaydın notlarında değil, aşağıda §6'da. |
| 3 | `rakamlar` | Koyu zemin. 167 tamamlanan geliştirme adımı (birleşen PR), 726 otomatik test, 224 güvenlik testi, 7 veri türü "yalnızca sahibine açık". |
| 4 | `randevu` | "Randevuya hazırlıklı git." Randevu kaydı, sorulacaklar listesi, randevu sonrası not. Sağda telefon çizimi (24. hafta kontrolü, sorular). |
| 5 | `hatirlatma` | "Hatırlatır, ama sırrını vermez." 1 saat / 1 gün / 2 gün önce seçenekleri. Kilit ekranında yalnızca "Yaklaşan randevun var: 14:00" görünür; doktor adı, hastane ve not görünmez. |
| 6 | `rapor-akis` | "Doktora, kendi verinle git." Dört adım: aralık, içerik, önizleme, paylaşımı kullanıcı başlatır. Sağda temsilî PDF sayfası; alt bilgi metni gerçek PDF'teki metin. |
| 7 | `guvenlik` | "Başkasının verisine giden yol kapalı." 7 veri türü × 15 deneme matrisi (67 dolu kare), 224 test, 0 açık kritik bulgu. Sütun etiketleri R1–R15. Meyrem teknik bulursa sadeleştir ya da yalnızca rakamları bırak. |
| 8 | `uctan-uca` | "Baştan sona tek akış. Sekiz adım, sekizi de geçti." 1–8. adım kartları; 8. adım vurgulu: "İkinci kullanıcı ilkinin hiçbir verisini göremez". |
| 9 | `yol-haritasi` | "Yanıbaşı büyümeye hazır." Üç kart: "YENİ EKLENDİ: Tek dokunuşla 112", "GELECEK: Akıllı saat", "GELECEK: Gebeler topluluğu". |
| 10 | `kapanis` | "Teşekkürler. Sorularınızı bekliyoruz.", isimler, "Okul projesi · Flutter + Supabase · Yalnızca sentetik veri". |

**Görsel dil:**
- Yazı tipleri: başlıklar **Fraunces**, metin **DM Sans** (ikisi de Google Fonts).
- Renkler: beyaz `#FFFDF9`, bej `#EDE5DA`, kart zemini `#F6F1EA`, koyu `#1F3A40`, petrol `#407C87`, şeftali `#FCD8CC`, açık su `#D4EFF3` / `#A5DBDD`, gövde metni `#4A5452`.
- Giriş animasyonları var.
- **Yasaklar** (uygulamanın tasarım kurallarıyla aynı): mor/eflatun ton yok, degrade yok, cam efekti yok, yapay zekâ çağrıştıran ikon ya da ifade yok, emoji yok.

**Telefon çizimleri temsilîdir** (HTML ile çizildi, gerçek ekran değil). 2. hafta sunumu **gerçek ekran görüntüleri** kullanıyordu. Gerçek ekranlar daha inandırıcı olur, bu yüzden PPTX'te gerçek ekran görüntüsü kullanmak iyi olur. Ama:
- Arayüz şu an ayrı oturumda güzelleştiriliyor ve renkler de değişebilir (§5). **Ekran görüntülerini arayüz işi bittikten sonra al.**
- Uygulamayı tarayıcıda çalıştırma tarifi [devir-frontend.md §7](devir-frontend.md)'de. Demo hesabı Ayşe; bilgileri `supabase/seed.sql`'de.
- Büşra Yaşar'ın planında GC7.3 "Sunum görselleri" de var; onunkiler hazırsa onları kullan.

## 5. Renkler hakkında konuşulacak

Meyrem: "Rapora tasarım renkleri hakkında da konuşacağımızı yaz."

- Uygulamada krem kaldırıldı, ama kartlara verilen bej `#EDE5DA` kremsi göründü ve Meyrem memnun değil. Frontend oturumu renkleri Meyrem'le yeniden konuşacak ([devir-frontend.md §0](devir-frontend.md)).
- **Sunumda da aynı bej (`#EDE5DA`) bazı slaytların zemini:** kapak, hatırlatma, rapor, ekip, uçtan uca, yol haritası, kapanış.
- PPTX'e başlamadan önce Meyrem'e sor: "Sunumda bej zeminli slaytlar kalsın mı, yoksa beyaz ağırlıklı mı olsun? Uygulamada hangi rengi seçtiysek sunum da ona uysun mu?"
- Uygulama için karar verildiyse sunumu ona uydur.

## 6. Rakamlar ve kaynakları (sunumdan hemen önce güncelle)

| Rakam | Değer (2026-11-22) | Nasıl güncellenir |
|---|---|---|
| Birleşen PR | 167 | `gh pr list --state merged --limit 500 --json number --jq length` |
| Otomatik test | 726 | `flutter test` son satırı |
| Güvenlik (pgTAP) testi | 224 | `supabase db reset && supabase test db` (Docker gerekir) ya da `docs/guvenlik/test-matrisi.md` |
| Veri türü | 7 | profil, gebelik, ölçüm, belirti, randevu, randevu sorusu, hazırlık listesi |
| Matris | 67/67 dolu kare, 0 açık kritik bulgu | `docs/guvenlik/test-matrisi.md` |
| Ekip, 4. haftadan bu yana | Gamze 8 (G4.1, G4.2, G5.0, G5.1, GC5.1, G6.1, G6.2, G7.1) · Büşra Tıraş 9 (BT4.1, BT4.2, BT4.4, BT5.1, BT5.2, BT6.1, GC6.1, BT7.1, BT7.2) · Büşra Yaşar 9 (BT4.M, BY4.1, GC4.1, BY4.2, BT4.3, GC4.3, BY5.1, BY5.3, BY5.2) · Meyrem 11 (M4.1, GC4.2, M4.2, GC5.2, M5.1, M5.2, M6.1, M6.2, M7.2 taslak, M7.4, M7.5) | `git log origin/main --oneline` ve planlar. Sunuma kadar birleşen yeni işleri ekle. |

**Dürüstlük:** "Tamamlandı" yalnızca `main`'de olan için söylenir. 9. slayttaki 112 butonu birleşti (#170), doğru. Akıllı saat ve topluluk "gelecek" olarak kalmalı.

## 7. Soru-cevap hazırlığı (Meyrem'in bu oturumda sorduğu konular)

Slayta koyma; Meyrem'e ayrı bir "olası sorular" sayfası olarak verilebilir.

- **Akıllı saat yapılabilir mi?** Evet, orta zorlukta. Android'in Health Connect özelliğiyle nabız, adım ve uyku verisi kullanıcının izniyle okunabilir. Saatin markası veriyi Health Connect'e yazmalı (Samsung, Fitbit ve Wear OS yazıyor). Tahmin 1–2 hafta.
- **Tartışma ekranı neden yok?** Planda hiç yoktu; mimari kararda "kullanıcılar arası paylaşım yok" diye bilerek dışarıda bırakıldı. Gebe olduğunu açığa çıkarmak bile sağlık verisi sayılır. Takma ad, moderasyon, şikâyet ve yanlış tıbbi bilgiye karşı kurallar gerekir. "Gelecek" olarak planlandı.
- **112 butonu ne yapıyor?** Telefonun arama ekranını 112 yazılı açıyor; aramayı kullanıcı başlatıyor. Yanlışlıkla arama olmuyor, özel izin gerekmiyor.
- **Hocanın önerisi: "riskli bir ölçümde doktora danış önerisi sunsun."** Meyrem endişeli: "Gebeyi endişelendirmez mi?"
  - Şu anki kural: değerler yorumlanmaz ve renklendirilmez.
  - Öneri: yalnızca tansiyon 140/90 gibi iyi bilinen tek bir eşikte, sakin bir not ("Bu ölçümü doktorunla paylaşmak isteyebilirsin"); kırmızı renk ve "risk" kelimesi yok.
  - **Karar verilmedi.** Jüri sorarsa: "Değerleri bilerek yorumlamıyoruz; bu bir sağlık uygulaması değil, takip uygulaması. Gerekirse tek, kaynaklı bir eşikle nazik bir hatırlatma ekleyebiliriz."
- **Uygulama teşhis koyuyor mu?** Hayır. İçerik bilgilendirme amaçlı ve kaynaklı.
- **Verim nerede, başkası görebilir mi?** Supabase'te. Her kayıt yalnızca sahibine açık, 224 test bunu sınıyor. Okul projesi olduğu için yalnızca sentetik (uydurma) veri kullanılıyor.
- **Eklenebilecek başka özellikler:** bebek tekmesi sayacı, kasılma zamanlayıcı, yakınını tek dokunuşla arama, doğum planı, eşle salt okunur paylaşım. Ayrıntı: [devir-frontend.md §10](devir-frontend.md).

## 8. PPTX nasıl üretilmeli (öneri)

1. Önce Meyrem'e HTML sürümünü göster (`docs/sunum/final/Yanibasi-Final-Sunumu.html`); geri bildirim ve renk kararını al (§5).
2. `pptx` becerisini kullan.
   - 16:9, 10 slayt, her slaydın konuşmacı notu = okuma metnindeki paragraf.
   - Metinler düzenlenebilir kutularda olsun (Meyrem değiştirebilsin).
   - Animasyon şart değil; varsa basit "belirme" yeterli.
3. **Yazı tipi:** Fraunces ve DM Sans sunum bilgisayarında kurulu olmayabilir; PowerPoint o zaman başka fontla gösterir. Ya fontları dosyaya göm (PowerPoint: Dosya → Seçenekler → Kaydet → "Yazı tiplerini dosyaya katıştır"; Meyrem'e adım adım söyle) ya da yaygın bir font seç ve Meyrem'e sor.
4. **Türkçe karakterler** (ç, ğ, ı, İ, ö, ş, ü) her slaytta doğru görünmeli. Üretimden sonra PPTX'i görüntüye çevirip her slaydı kontrol et.
5. Çıktılar:
   - `docs/sunum/final/Yanibasi-Final-Sunumu.pptx`
   - Yedek PDF: `docs/sunum/final/Yanibasi-Final-Sunumu.pdf`
   - Masaüstüne de birer kopya
6. Telefon çizimleri yerine gerçek ekran görüntüsü kullanılacaksa ekranlar arayüz işi bittikten sonra alınır (§4).
7. **Repoya kaydetme:** dal `docs/m7-sunum-pptx`, commit ve PR başlığı `M7.7: Final sunumu PPTX`. CI yeşil olunca squash ile birleştir. `main`'e doğrudan push yok (CLAUDE.md kural 1). Plana görev satırı eklemek istersen Meyrem'in planına, M7.K'den önce.

## 9. Proje durumu (kısa)

- Hafta 1–6 bitti.
- Hafta 7'de açık işler: release APK (GC7.2, Gamze), `v1.0.0` (G7.3), kullanıcı rehberi (BY7.1), kaynaklar belgesi (BY7.2), demo persona (BY7.3), RLS son kontrolü (M7.1, Büşra Tıraş), güvenlik raporu kapanışı (M7.2), demo verisi doğrulaması (M7.3).
- Sunumda bunlar "tamamlandı" diye **anlatılmıyor**. Şu anki sunumda teslim paketi slaytı yok.
- Meyrem kalan işlerin "her türlü biteceğini" söyledi.
