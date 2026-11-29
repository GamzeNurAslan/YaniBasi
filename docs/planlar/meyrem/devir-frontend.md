# Devir notu: Arayüzün sayfa sayfa güzelleştirilmesi (frontend)

- **Yazan:** Claude (Meyrem Şenge'nin oturumu), 2026-11-22
- **Devralacak:** Yeni bir Claude Code oturumu (Sonnet), Meyrem adına çalışır.
- **Bu nottan önce oku:** `.claude/CLAUDE.md`, `docs/ui/tasarim-kurallari.md`, `docs/ui/ekran-akislari.md`, `docs/kod-kaliplari.md`. Bu not onların yerine geçmez; aralarında çelişki varsa CLAUDE.md kazanır.
- **Sunum işi ayrı bir oturumda yapılıyor:** [devir-sunum.md](devir-sunum.md). Bu oturum sunum dosyalarına dokunmaz.

---

## 0. İLK İŞ: Tasarım renklerini Meyrem'le konuş (koda dokunmadan önce)

Meyrem son ekran görüntüsünde (ana sayfa, yeni tema) şunu dedi: **"Bu krem rengini değiş demiştim ama değiştirmemişsin sanırım."** Ve: **"Tasarım renkleri hakkında da konuşacağımızı yaz."**

Ne oldu:
- M7.4'te sayfa zemini beyaz yapıldı. Kartlar, alt gezinme ve diyaloglar için Meyrem'in gönderdiği görseldeki bej `#EDE5DA` seçildi.
- Ama bu bej, beyaz zemin üstünde **eski krem gibi** görünüyor. Kartlar hâlâ donuk ve kremsi.
- Ana sayfadaki "Yaklaşan randevun" kartı da diğer kartlardan **daha koyu, grimsi bir tonda**. Büyük ihtimalle `surfaceContainerHighest` (`stone #E1DDD2`) ya da `AppCard`'a verilen başka bir renk; `home_screen.dart` / `app_card.dart` içinde bul.
- Sonuç: Meyrem'in istediği "krem gitsin, ferah olsun" hissi kartlarda oluşmadı.

**Yapılacak:** Meyrem'le kısa bir renk konuşması yap ve **onayını almadan paleti değiştirme**. Somut seçenek sun:
- **A) Beyaz kartlar** (`#FFFFFF`), ince bej kenarlık (`#EDE5DA`), sayfa zemini çok açık bej (`#FAF7F2`). Kartlar zeminden kenarlıkla ayrılır. En ferah seçenek.
- **B) Beyaz zemin, çok açık bej kartlar** (`#F7F3EE`), kenarlık yok ya da çok ince. Şimdikinden belirgin şekilde açık.
- **C) Beyaz zemin ve beyaz kartlar,** kartlar ince gri-bej kenarlık ve hafif gölgeyle (`elevation: 1`) ayrılır. Renk vurgusu yalnızca petrol, şeftali ve açık su kartlarında kalır.

Her seçeneği aynı ana sayfa ekranında göster: tarayıcıda çalıştır (§7) ve ekran görüntüsü al. Meyrem seçtikten sonra:
1. `theme.dart` değerlerini değiştir.
2. Bütün kartların aynı tonda olduğunu doğrula ("Yaklaşan randevun" kartındaki farklı ton dahil).
3. `tasarim-kurallari.md` palet, kontrast ve ColorScheme tablolarını, `.claude/rules/tasarim.md` palet satırını ve `docs/open-questions.md` tasarım satırını güncelle.
4. Ayrı bir PR aç: `M7.6: Kart rengi — <seçenek>`.

Başlıklar için daha koyu bir ton (§6) da bu konuşmada sorulabilir.

## 1. Görev

Meyrem uygulamayı tarayıcıda gezdi ve ekranları sade, cansız buldu. İsteği aynen şöyle: **"Bence sayfa sayfa incelenip frontend güzelleştirilmesi yapılabilir."** Daha önce de şunları söyledi: **"Uygulama çok karartıcı duruyor bence. İçimizi açacak bir frontend tasarım şart."**

Hedef: bütün ekranları tek tek gezmek ve her birini daha ferah, sıcak, düzenli ve "bitmiş ürün" hissi veren bir hâle getirmek. Bunu yaparken iş akışını ve davranışı değiştirmemek, testleri kırmamak.

**Takvim:** Final sunumu bu hafta (2026-11-23 ile 11-25 arası), sunumu Meyrem yapacak. Hoca canlı demoyu **telefondan** görecek; arayüz bu yüzden önemli. Önce en çok görünen ekranları bitir (öncelik sırası §5'te).

## 2. Şu ana kadar yapılanlar (bu oturumda, main'de)

| PR | Kimlik | Ne |
|---|---|---|
| #169 | M7.4 | **Açık tema.** Krem zemin (`#FFF7EC`) kaldırıldı. Sayfa zemini, `surface` ve `surfaceContainerLowest` **beyaz** (`AppColors.white`). `paper` (kart, alt gezinme, diyalog) Meyrem'in gönderdiği görseldeki **bej `#EDE5DA`**. `tasarim-kurallari.md` (palet, kontrast, ColorScheme tabloları), `ekran-akislari.md`, `.claude/rules/tasarim.md` ve `docs/open-questions.md` güncellendi. |
| #170 | M7.5 | **"112'yi ara" butonu** (`lib/features/content/presentation/emergency_call_button.dart`). Tehlike işaretleri ekranındaki 112 kutusunda ve ana sayfada yardım kartının altında. `tel:112` telefonun arama ekranını açar, aramayı kullanıcı başlatır (`CALL_PHONE` izni yok). **Hata düzeltmesi:** ana sayfadaki "Ne zaman hemen yardım almalısın?" kartının dokunma işlevi hiç bağlanmamıştı; artık tehlike işaretleri ekranını açıyor. ATDD: [atdd/M7.5.md](atdd/M7.5.md). |

- Testler: `flutter test` **726/726**, `flutter analyze` temiz (2026-11-22).
- **Açık küçük iş:** Meyrem'in planında M7.4 ve M7.5 hâlâ `[ ]`. İkisi de birleşti; ilk PR'ında bunları `[x]` yap (CLAUDE.md kural 1: plan işareti sonraki küçük PR'da).

## 3. Kural ve sınırlar (pazarlıksız)

- **Renk yalnızca `lib/app/theme.dart`'tan.** `AppColors` sabitleri ya da `Theme.of(context).colorScheme` rolleri kullanılır. Başka dosyada `Color(0x…)` ya da `Colors.<renk>` yazılmaz (`Colors.transparent` hariç). `/verify` bunu otomatik arar.
- **Yasaklar** (tasarim-kurallari §4):
  - Mor, eflatun, lavanta ve indigo tonları (`AppColors.rose` dışında)
  - `ColorScheme.fromSeed`
  - **Degrade**, cam ya da bulanıklık efekti, parlayan veya renkli gölge
  - Yapay zekâ çağrıştıran ikonlar (`auto_awesome`, `smart_toy`, `psychology`), "AI / akıllı öneri" ifadeleri
  - Arayüzde emoji, neon renk, kırmızı alarm rengi
- **Sağlık değerleri renklendirilmez ve yorumlanmaz.** "Yüksek", "normal", "riskli" etiketi ya da renkli uyarı yok (`docs/content-strategy.md` §5).
- **Biçim kuralları:**
  - Köşe: kart 20, alan ve buton 14
  - Gölge yok ya da `elevation: 1`
  - Boşluklar 8'in katları, ekran kenarı 20
  - Gövde metni 16 sp; **yazı ölçeği 1.3'te taşma olmaz** (testler 360×640 ve 1.3 ölçekle çalışıyor)
  - Dokunma alanı en az 48 dp; ikonlar Material **outlined**
- **Mimari:**
  - `*_view.dart` Riverpod ya da Supabase import etmez; veriyi parametreyle alır. `*_screen.dart` bağlar.
  - `SupabaseClient` yalnızca `lib/features/*/data/` altında kullanılır.
  - `DateTime.now()` yok, `clockProvider` kullanılır.
- **Paket:** yeni paket yalnızca planda o paketi ekleyen görevde eklenir (CLAUDE.md kural 10). Görsel iyileştirme için paket gerekirse önce Meyrem'e sor ve plana görev olarak yaz.
- **Metin değiştirirken dikkat:** widget testleri ekrandaki metinleri `find.text(...)` ile arıyor. Bir metni değiştirirsen ilgili testi bul (`grep -rn "eski metin" test`) ve testin neyi doğruladığını anlayarak güncelle. Testi silme, `skip` ekleme, beklentiyi zayıflatma.
- **Tıbbi metinler** (`lib/features/content/domain/disclaimers.dart`, haftalık içerik JSON'ları) içerik incelemesinden geçti. Görsel düzeni değiştir, **metnin anlamını değiştirme**.

## 4. Sahiplik ve koordinasyon

- `lib/app/theme.dart`, `lib/core/widgets/` ve `docs/ui/` **Büşra Yaşar'ın** (ANA-PLAN §2.2). Meyrem proje yöneticisi olarak bütün dosyalara yetkili (CLAUDE.md kural 11 istisnası); yine de PR açıklamasında Büşra Yaşar'ı bilgilendir.
- **Çakışma riski:** Büşra Tıraş'ın planında **GC7.1 "Son düzenlemeler ve uygulama ikonu"** var (dal `feature/gc7-son-duzenlemeler`, BY6.K'yi bekliyor). Bu iş onunla çakışabilir.
  - Başlamadan `gh pr list` ve `git ls-remote origin feature/gc7-son-duzenlemeler` ile bak.
  - Açık bir PR varsa aynı dosyalara dokunma ya da Meyrem'e sor.
- **Plan kaydı:** Bu iş planda yok. Meyrem'in planına Hafta 7 bölümünde, M7.K'den önce yeni görev ekle:
  - `- [ ] **M7.6 — Arayüz güzelleştirme (sayfa sayfa)** (2026-11-22, proje yöneticisi kararı)`
  - Dal: `feature/m7-arayuz-<ekran-grubu>`
  - Günlüğe "Karar notu" yaz (CLAUDE.md kural 13).
- **Küçük PR'lar:** Bir PR bir ekran grubu olsun (örn. `feature/m7-arayuz-ana-sayfa`). Commit ve PR başlığı `M7.6: Ana sayfa görünümü` biçiminde. Her PR'dan önce `dart format lib test && flutter analyze && flutter test`. CI yeşil olunca PR'ı kendin squash ile birleştir.
- **Ekran görüntüleri:** GC7.3 "Sunum görselleri" (Büşra Yaşar) ve sunum oturumu ekran görüntüsü kullanacak. Güzelleştirme bitince Meyrem'e "ekran görüntüleri artık alınabilir" de.

## 5. Ekranlar ve öncelik

Rotalar `lib/app/router.dart`'ta. Ekranlar şunlar, öncelik sırasına göre (demoda en çok görünenler önce):

| # | Ekran | Rota | Dosyalar (`lib/features/…/presentation/`) |
|---|---|---|---|
| 1 | Ana sayfa | `/ana-sayfa` | `home/home_screen.dart`, `home_view.dart`, `pregnancy/pregnancy_progress_card.dart`, `content/weekly_content_card.dart` |
| 2 | Haftalık içerik | `/ana-sayfa/hafta/:hafta` | `content/week_detail_screen.dart`, `week_detail_view.dart` |
| 3 | Randevular (liste, detay, form, sorular) | `/randevular`, `/randevular/:id`, `/randevular/yeni` | `appointments/*` |
| 4 | Doktor raporu (seçim, önizleme) | `/ana-sayfa/rapor`, `/ana-sayfa/rapor/onizleme` | `report/*` |
| 5 | Takip (ölçüm listesi, kilo grafiği, form) | `/takip`, `/takip/yeni`, `/takip/:id` | `measurements/*` |
| 6 | Belirti günlüğü | `/takip/belirti`, `/takip/belirti/yeni` | `symptoms/*` |
| 7 | Hastane çantası | `/ana-sayfa/hazirlik` | `checklist/*` |
| 8 | Tehlike işaretleri | `/ana-sayfa/tehlike-isaretleri` | `content/danger_signs_screen.dart` |
| 9 | Gebelik takvimi | `/ana-sayfa/takvim` | `pregnancy/pregnancy_calendar_*` |
| 10 | Profil, gebelik bilgileri | `/profil`, `/profil/gebelik` | `profile/*`, `pregnancy/pregnancy_edit_screen.dart` |
| 11 | Giriş, kayıt, şifre sıfırlama, rıza, başlangıç | `/giris`, `/kayit`, `/sifre-sifirla`, `/riza`, `/baslangic` | `auth/*`, `consent/*`, `pregnancy/onboarding_*` |

Ortak bileşenler: `lib/core/widgets/` (`app_card`, `app_button`, `app_text_field`, `info_banner`, `section_header`, `empty_state`, `error_state`, `async_value_view`). Ortak bir değişiklik bütün ekranlara yayılır; önce burada düzelt, sonra ekranlara bak.

## 6. Meyrem'in gösterdiği ekranlar ve gözlemler

Meyrem iki ekran görüntüsü paylaştı (tarayıcıda telefon boyutu, yeni beyaz/bej tema):

1. **Haftalık içerik (24. hafta).**
   - "Bebeğin", "Sen", "Öneriler", "Kaynaklar" başlıkları ve düz paragraflar alt alta. Kart, ikon ve görsel ayrım yok; uzun bir metin sayfası gibi duruyor.
   - **Not:** 2. hafta sunumunda (`docs/sunum/arsiv/Yanibasi-2-Hafta-Sunumu.pdf`, sayfa 8) bu ekranda her bölüm **ikonlu ayrı bir kartta** görünüyordu (Bebeğin: yüz ikonu, Sen: kalp, Öneriler: liste). Bir yerde sadeleşmiş. Bölüm kartları ve ikonlar geri gelebilir.
   - Üstte hafta numarası için büyük bir başlık alanı yapılabilir (örn. `peach` zeminli kart, büyük "24. hafta", trimester etiketi).
2. **Gebelik bilgileri (`/profil/gebelik`).**
   - Üstteki iki seçenekli düğme sıkışık. "Son adet tarihimi biliyorum" ve "Doktorumun verdiği tahmini doğum tarihi" ikişer satıra kırılıyor; seçili taraf şeftali, diğeri beyaz.
   - **2. hafta sunumunda başlangıç formu radyo kartlarıyla daha iyi görünüyordu** (sayfa 6). Burada da alt alta iki seçim kartı (radyo + metin) kullanılabilir.
   - "Tahmini hesaplamadır…" uyarısı düz metin. `InfoBanner` (aqua zemin, ikonlu) olabilir.
   - "Gebelik takibini sonlandır" boşlukta yüzüyor. Altta, ayrı bir bölümde ve kenarlıklı ikincil buton olabilir. Onay diyaloğu zaten var, korunmalı.

**Genel gözlem:**
- Metin rengi `ink #555A54` grimsi; başlıklar da aynı renkte olduğu için ekranlar donuk görünüyor.
- Sunumda başlıklar için koyu petrol `#1F3A40` kullanıldı ve daha canlı durdu. Başlıklar için ayrı, daha koyu bir ton eklemek etkili olur. Ama bu **paleti değiştiren bir karardır**: önce Meyrem'e sor. Onay gelirse `theme.dart`'a sabit ekle, `tasarim-kurallari.md` §1 tablolarını ve kontrastını güncelle (`#1F3A40` beyaz üstünde yaklaşık 12:1).
- Yazı tipi şu an sistem fontu (Roboto). Sunumlarda Nunito (2. hafta) ve Fraunces + DM Sans (final) kullanıldı. Font eklemek `pubspec.yaml`'a asset eklemek demek; paket değil ama görünümü değiştiren bir karar, yine Meyrem'e sor. `google_fonts` paketi **ekleme**: çalışma anında internetten font indirir.

**Güzelleştirme fikirleri** (kurallara uygun olanlar):
- Bölümleri kartlara ayırmak, bölüm başlıklarına outlined ikon koymak
- Boşlukları artırmak (16 → 24)
- Boş durumlarda (`empty_state`) ikon ve tek satır davet metni ("İlk ölçümünü ekle")
- Liste satırlarında tarih ve değerin hiyerarşisi (değer büyük, tarih küçük)
- Ana sayfada kartların sırası ve başlık selamlaması ("Merhaba, Ayşe" altına bugünün haftası)

Bunları yaparken renkler yalnızca palet rollerinden gelir. Değerler renklendirilmez.

## 7. Uygulamayı tarayıcıda çalıştırma (ekranları görmek için)

Projede `web/` klasörü yok. Repoya **eklenmez**; geçici bir kopyada üretilir. Bu oturumda denendi ve çalıştı. Docker Desktop açık olmalı (açık değilse `"/c/Program Files/Docker/Docker/Docker Desktop.exe" &` ve `docker info` başarılı olana kadar bekle).

```sh
# Git Bash; repo kökünden
W="$TEMP/yanibasi-web"; rm -rf "$W"; mkdir -p "$W"
git archive HEAD | tar -x -C "$W"
cd "$W"
flutter create --platforms=web --project-name yanibasi_app .   # yalnızca kopyaya web/ ekler
supabase start            # yerel Supabase (Docker)
supabase db reset         # migration'lar + sentetik demo verisi (supabase/seed.sql)
K=$(supabase status -o env | grep '^PUBLISHABLE_KEY=' | cut -d= -f2- | tr -d '"')
printf '{"SUPABASE_URL":"http://127.0.0.1:54321","SUPABASE_PUBLISHABLE_KEY":"%s"}' "$K" > .env.web.json
flutter build web --dart-define-from-file=.env.web.json        # yaklaşık 2,5 dk
cd build/web && python -m http.server 8090 --bind 127.0.0.1    # arka planda çalıştır
# Tarayıcı: http://127.0.0.1:8090/  ·  F12 → Ctrl+Shift+M ile telefon boyutu
```

- **Demo hesapları:** `supabase/seed.sql` başındaki yorumda (`ayse.demo@example.com`: 24. hafta, ölçümler, iki randevu, sorular, hastane çantası; `elif.demo@example.com`: 10. hafta). Anahtarları ve şifreleri dosyaya ya da loga yazma.
- **Değişiklikten sonra:** repodaki `lib/`'i kopyaya al (`cp -r lib "$W/"`), `flutter build web …` komutunu tekrarla, sayfayı yenile.
- **Ekran görüntüsü** (headless Edge, telefon boyutu):
  ```sh
  "/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe" --headless=new --disable-gpu --hide-scrollbars --window-size=430,900 --virtual-time-budget=15000 --screenshot="$TEMP/ekran.png" "http://127.0.0.1:8090/"
  ```
  Giriş gerektiren ekranları headless çekmek zor. Meyrem'den tarayıcıda bakmasını iste ya da ekranı `test/` içinde bir golden olmayan widget testiyle doğrula.
- **Web'de çalışmayanlar:** randevu hatırlatma bildirimi ve PDF paylaşım penceresi Android'e özgü. Tarayıcıda hata verebilir, bu normal.
- **Bitince:** `supabase stop` (kopya klasöründe) ve Docker'ı kapatabilirsin.

## 8. Doğrulama ve yayınlama

1. `dart format lib test`, `flutter analyze`, `flutter test`. Hepsi yeşil olmalı. Şu an 726 test var.
2. **Tasarım yasakları taraması** (`/verify` bunu da yapar):
   ```sh
   grep -rnE "Colors\.(purple|deepPurple|indigo|pink)|fromSeed|Gradient\(|BackdropFilter|ImageFilter\.blur|Icons\.(auto_awesome|smart_toy|psychology)" lib
   ```
   Ayrıca `theme.dart` dışında `Color(0x` olmamalı.
3. `flutter test` çalışınca `macos/Flutter/GeneratedPluginRegistrant.swift` kendiliğinden değişiyor. Commit'leme: `git checkout -- macos`.
4. CRLF/LF uyarıları zararsız.
5. Push → `gh pr create` → CI (`flutter` işi yaklaşık 6 dk) → yeşilse `gh pr merge <no> --squash --delete-branch` → `git switch main && git pull`.
6. `main`'e doğrudan push **yok** (kural 1, pre-push kancası da engeller).

## 9. Bekleyen kararlar (Meyrem'e sorulacak, kendin karar verme)

1. **Hocanın önerisi: "Gebede riskli bir durum fark ederse doktora danış önerisi sunsun"** (örn. eklenen ölçümlerde). Meyrem'in sorusu: "Bu gebeyi endişelendirmez mi?"
   - Şu anki kural (`content-strategy.md` §5) değerleri hiç yorumlamamak.
   - Benim önerim: yalnızca iyi bilinen tek bir eşik, örneğin tansiyon 140/90 ve üzeri. Ölçüm kaydedilince altında sakin, nötr bir not: "Bu ölçümü doktorunla paylaşmak isteyebilirsin." Kırmızı renk yok, "risk" kelimesi yok; tehlike işaretleri ekranına bağlantı verilebilir.
   - Bu, kayıtlı bir kararı değiştirir; eşiğin kaynağı (Sağlık Bakanlığı Doğum Öncesi Bakım Rehberi) ve içerik incelemesi gerekir.
   - **Meyrem henüz cevap vermedi.** Cevap "evet" ise ayrı bir görev aç (ATDD ile); "hayır" ise jüriye "değerleri bilerek yorumlamıyoruz" denecek.
2. Başlıklar için koyu ton (`#1F3A40`) eklemek (§6).
3. Özel yazı tipi eklemek (§6).

## 10. Eklenebilecek özellikler (Meyrem'e önerildi, henüz karar yok)

Kolaydan zora:
1. **Bebek tekmesi sayacı:** 3. trimesterde çok kullanılır, tamamen telefonda çalışır, kolay.
2. **Kasılma zamanlayıcı:** doğum yaklaşınca kasılma süresi ve aralığı, kolay.
3. **Yakınını tek dokunuşla ara:** eş ya da yakın kişi kaydı. 112 butonunun yanına oturur. İlk programın (`docs/sunum/arsiv/Yanibasi-7-Haftalik-Program.pdf`) "zaman kalırsa" listesinde "Acil kişi kaydetme ve telefon arama ekranına yönlendirme" olarak var.
4. **Doğum planı:** hastane çantası gibi bir liste; mevcut raporla doktora PDF olarak götürülebilir.
5. **Eşle salt okunur paylaşım:** en zoru. Kullanıcılar arası yeni RLS gerekir (ADR-001, ADR-004 bunu MVP dışı bırakmış).

**Meyrem'in sorduğu iki özellik:**
- **Akıllı saat entegrasyonu, orta zorluk.**
  - Android Health Connect üzerinden nabız, adım ve uyku okunabilir. Flutter'da `health` paketi var.
  - Saatin markası veriyi Health Connect'e yazmalı. Samsung Health, Fitbit ve Wear OS yazıyor, bazı ucuz markalar yazmıyor.
  - Gerçek telefon ve saatle denenmeli; rıza metni genişler.
  - Öğrenci ekibi için tahmin 1–2 hafta.
- **Tartışma ekranı (diğer gebelerle etkileşim), zor.**
  - Planda **hiç yoktu**. ADR-001 "kullanıcılar arası paylaşım yok" diye bilerek dışarıda bırakmış; ilk programda da yok.
  - Kod kısmı yaklaşık 1–2 hafta: yeni tablolar ve "herkes okur, yalnızca sahibi düzenler" RLS'i.
  - Asıl zorluk işletmede: takma ad (gebe olduğunu açığa çıkarmak bile sağlık verisi), şikâyet ve engelleme, moderatör, yanlış tıbbi bilgiye karşı kurallar.

Bunlar sunumda "Sırada ne var?" slaytında. 112 "YENİ EKLENDİ", akıllı saat ve topluluk "GELECEK" olarak geçiyor. **Bu oturumun işi bunları yapmak değil, mevcut ekranları güzelleştirmek.** Meyrem açıkça isterse ayrı görev olarak ele al.

## 11. Proje durumu (2026-11-22)

- Hafta 1–6 kilometre taşları işaretli. Hafta 4'te "hatırlatma gerçek Android cihazda" işaretsiz, çünkü gerçek cihaz denemesi bilerek yapılmadı.
- Hafta 7 kilometre taşları açık: rehberler, demo verisi doğrulaması, release APK, `v1.0.0`.
- **Kalan işler:**
  - **Büşra Yaşar:** BY6.1, BY6.2, GC6.2, BY6.K, GC7.3, BY7.1, BY7.2, BY7.3, BY7.K; BY5.K ve G6.F1 birleşti ama planda `[ ]`.
  - **Büşra Tıraş:** BT5.K, M7.1, GC7.1, BT7.K.
  - **Gamze:** G7.2, GC7.2 (release APK), G7.3 (`v1.0.0`), G7.K.
  - **Meyrem:** M7.2 kapanışı (M7.1'i bekliyor), M7.3 (bulutta demo dışı hesap sayısı 0 mı; Dashboard SQL), M7.K; M7.4 ve M7.5 için `[x]`.
- Meyrem'in bu oturumdaki tercihleri:
  - Sade, anlaşılır dil
  - Teknik ayrıntıyla değil, görünen sonuçla ikna etmek
  - Beyaz ve bej, ferah, "içimizi açacak" bir görünüm
