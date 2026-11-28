# Büşra Yaşar — Plan

- **Alan:** Gebelik ve sağlık özellikleri, içerik: başlangıç formu ve doğrulamaları, ölçüm formları ve doğrulamaları, kaynaklı haftalık içerik, hazırlık listesi ve tehlike işaretleri içerikleri, randevu soruları görünümü, kullanıcı rehberi; tema ve ortak bileşenler, randevu modelleri ve görünümleri (BT4.M, GC4.1), hazırlık listesi veriden ekrana (BT4.3, GC4.3), cihaz testleri (GC6.2), sunum görselleri (GC7.3).
- **Sahip olduğu dosyalar** ([ANA-PLAN §7](../ANA-PLAN.md#7-ortak-dosya-sahipleri)): `assets/content/`, `assets/checklists/`, `lib/features/content/`, `lib/features/*/domain/*_validators.dart` (auth hariç), `docs/icerik/`, `lib/app/theme.dart`, `lib/core/widgets/`, `lib/features/checklist/`, `docs/ui/`, `docs/sunum/`.
- **PR'larının gözden geçiricisi:** Gamze. İçerik PR'larında Gamze her metni kaynağıyla karşılaştırır ([ANA-PLAN §8](../ANA-PLAN.md#8-gözden-geçirme-eşleşmeleri)).
- **Günlük:** [gunluk.md](gunluk.md) · **Komut:** `/durum büşra y`
- **Duyuru (2026-11-01):** Gülbahar projeden ayrıldı, görevleri dağıtıldı ([ANA-PLAN §2.2](../ANA-PLAN.md#22-gülbaharın-görevlerinin-dağılımı)). Sana geçen görevler: BT4.M, GC4.1, BT4.3, GC4.3, GC6.2, GC7.3; ayrıca `lib/app/theme.dart`, `lib/core/widgets/`, `docs/ui/`, `docs/sunum/`. **Sıradaki işin BT4.M:** randevu modellerini RLS beklemeden birleştir; BY4.1 ve GC4.1 buna bağlı, BT4.2 de bunu kullanır. PR'larının gözden geçiricisi artık Gamze; içerik incelemesi G3.R'de. Bir iş, sahibi yapamadığı için bekliyorsa `/durum <adın> <ID>` ile sen yapabilirsin ([§2.1](../ANA-PLAN.md#21-devralma-kuralı)); izin veya onay beklemen gerekmez.

---

## Çalışma kuralları (herkes için aynı)

1. **`main` dalına doğrudan push YOK.** Her görev, planda yazan dalda yapılır ve Pull Request ile birleştirilir. `pre-push` kancası ve GitHub dal koruması bunu engeller.
2. Her görevden önce:
   ```bash
   git switch main && git pull
   git switch -c <plandaki dal>
   ```
   Dal zaten varsa: `git switch <dal> && git fetch origin && git rebase origin/main`.
3. Push'tan önce:
   ```bash
   dart format lib test
   flutter analyze          # "No issues found!" olmalı
   flutter test             # hepsi geçmeli
   # supabase/ değiştiyse ek olarak:
   supabase db reset && supabase test db
   ```
4. Commit ve PR başlığı `<ID>: <kısa özet>` biçimindedir (örn. `G1.1: Uygulama iskeleti`). PR şablonunu doldur. CI yeşil olunca PR'ı sahibi **squash** ile birleştirir ([.claude/CLAUDE.md](../../../.claude/CLAUDE.md) kural 1).
5. **Onay beklenmez.** Gözden geçirici ([ANA-PLAN §8](../ANA-PLAN.md#8-gözden-geçirme-eşleşmeleri)) sonradan bulgu açarsa düzeltme yeni PR ile yapılır. Tek istisna içerik: yazandan farklı biri incelemeden `published` yapılmaz.
6. Repoya **secret, şifre, `.env.*.json` dosyası, gerçek kişisel veya sağlık verisi girmez.** Loglara sağlık verisi, not, e-posta, token yazılmaz.
7. **Yalnızca kendi `plan.md` ve `gunluk.md` dosyanı düzenle.** (Gamze ayrıca K maddelerinde `ANA-PLAN.md` kilometre taşlarını işaretler; devraldığın görevin satırını sahibinin planında da işaretlersin.)
   - **Kimse kimseyi beklemez:** bir iş, sahibi şu an yapamadığı için bekliyorsa `/durum <adın> <ID>` ile devralabilirsin ([ANA-PLAN §2.1](../ANA-PLAN.md#21-devralma-kuralı)).
8. İşaretler: `[ ]` yapılacak · `[~]` dalda yapıldı, PR açık · `[x]` `main`'e birleşti · `[-]` iptal (nedeni günlükte).
9. Takıldığında günlüğüne "Sorun:" diye yaz ve ekip kanalına sor. Bir kararı sessizce değiştirme; gerekiyorsa ilgili belgeyi güncelleyen bir PR aç.
10. Claude Code'da **`/durum <adın>`** yazarsan (komutun bu planın başında yazar) sıradaki uygun işin seçilir, dalı açılır, iş yapılır, test edilir, plan ve günlük güncellenir, dal push edilir ve PR bağlantısı verilir. `/durum` (isimsiz) herkesin özetini gösterir.

Kod yazmadan önce [docs/kod-kaliplari.md](../../kod-kaliplari.md), ekran yapmadan önce [docs/ui/tasarim-kurallari.md](../../ui/tasarim-kurallari.md) dosyasını oku (mor tonlar, degrade ve yapay zekâ çağrıştıran tasarım yasak). Uygulanmış migration değiştirilmez; paket yalnızca planda yazan görevde eklenir.

Kod görevleri `/atdd` ile başlar (`/durum` bunu kendisi yapar): kabul ölçütleri ve hata sözleşmesi `atdd/<ID>.md` dosyasına yazılır, önce testler sonra kod. Push'tan önce `/verify`; PR'ını inceleyen kişi `/red-team <dal>` kullanabilir. Bütün komutlar: [.claude/CLAUDE.md](../../../.claude/CLAUDE.md).

---

## İçerik kuralları (yalnızca senin için)

- Kaynak sırası ve telif kuralları: [content-strategy §1–2](../../content-strategy.md#1-kaynak-önceliği). Kaynak metin **kopyalanmaz**; özgün özet yazılır ve kaynak gösterilir.
- AI taslak yazabilir, ama her cümle kaynakla karşılaştırılmadan `status: "published"` yapılmaz. Karşılaştırmayı Gamze yapar ve `reviewed_by`/`reviewed_on` alanlarını PR'da doldurur (veya doldurmanı ister).
- Tanı, risk yorumu, tedavi veya ilaç önerisi yazılmaz ([content-strategy §5](../../content-strategy.md#5-tıbbi-sınırlar)). "Normal", "yüksek", "riskli" gibi değer yorumları yok.
- "Sen" dili, kısa paragraflar (hafta başına en fazla 3–4 paragraf), Türkçe karakterler doğru.

---

## Hafta 0 (19 Ekim, ilk gün)

- [x] **BY0.1 — Kurulum ve ilk PR**
  - **Dal:** `chore/busra-yasar-baslangic` · **Bağımlı:** — · **Süre:** 2 saat
  - **Adımlar:**
    1. Flutter **3.47.7 stable** kur (gerekirse FVM: `fvm install 3.47.7 && fvm use 3.47.7`). `flutter --version` → 3.47.7.
    2. `git clone https://github.com/GamzeNurAslan/YaniBasi.git && cd YaniBasi`
    3. `git config core.hooksPath .github/hooks`
    4. `cp .env.example.json .env.local.json` (PowerShell: `Copy-Item .env.example.json .env.local.json`).
    5. `flutter pub get && flutter test` → geçmeli.
    6. Android Studio ile bir emülatör oluştur (Pixel, Android 14 veya üzeri) ya da telefonunda USB hata ayıklamayı aç ([ANA-PLAN §9.2](../ANA-PLAN.md#92-bir-kez-yapılacak-hazırlık-gösterimi-yapacak-kişinin-bilgisayarında)).
    7. Oku: `docs/README.md`, `docs/planlar/ANA-PLAN.md`, `docs/kod-kaliplari.md`, `docs/content-strategy.md`, `docs/data-model.md §4`, bu plan.
    8. `gunluk.md`'ye ilk girdini ekle; commit `BY0.1: Kurulum ve günlük başlangıcı`; push; PR; Gülbahar onaylasın; squash merge.
  - **Kabul ölçütleri:** [x] `flutter test` geçiyor · [x] kanca kurulu · [x] PR birleşti (#2)
  - **Testler:** `flutter test`
  - **Referans:** [.claude/CLAUDE.md](../../../.claude/CLAUDE.md)

## Hafta 1 (19–25 Ekim)

- [x] **BY1.1 — Başlangıç formu ve doğrulamaları**
  - **Dal:** `feature/by1-baslangic-formu` · **Bağımlı:** G1.1, GC1.2 · **Süre:** 1,5 gün
  - **Amaç:** Yeni kullanıcının adını ve gebelik tarihini güvenle girmesi; hatalı tarihlerin kaydedilmeden yakalanması.
  - **Adımlar:**
    1. `lib/features/pregnancy/domain/pregnancy_validators.dart` (saf fonksiyonlar, `today` parametreyle gelir):
       - `String? lmpDateError(DateTime? lmp, {required DateTime today})`: `lmp` bugünden sonraysa "Son adet tarihi bugünden sonra olamaz."; `null` ise `null`.
       - `String? lmpDateWarning(DateTime? lmp, {required DateTime today})`: `lmp < today − 300 gün` ise "Bu tarih 42 haftadan eski. Lütfen kontrol et." (uyarı; kaydetmeyi engellemez).
       - `String? doctorDueDateError(DateTime? due, {required DateTime today})`: `due < today − 28 gün` → "Bu tarih çok eski, kontrol et."; `due > today + 280 gün` → "Tahmini doğum tarihi en fazla 40 hafta sonrası olabilir."
       - `String? pregnancyDatesFormError({DateTime? lmpDate, DateTime? doctorDueDate})`: ikisi de boş → "Son adet tarihini ya da doktorunun verdiği tahmini doğum tarihini gir."; ikisi de dolu ve `due <= lmp` → "Tahmini doğum tarihi son adet tarihinden sonra olmalı."
       - Gün hesapları `CalendarDate.daysBetween` / `addDays` ile ([data-model §4.3–4.4](../../data-model.md#43-tarih-aritmetiği-saat-dilimi-güvenliği)).
    2. `lib/features/pregnancy/presentation/onboarding_view.dart` (`StatefulWidget`, Riverpod/Supabase importu **yok**):
       ```dart
       class OnboardingInput { final String displayName; final DateTime? lmpDate; final DateTime? doctorDueDate; }
       class OnboardingView extends StatefulWidget {
         const OnboardingView({super.key, required this.today, required this.onSubmit,
           this.initialDisplayName, this.initialLmpDate, this.initialDoctorDueDate,
           this.isSubmitting = false, this.errorMessage,
           this.showNameField = true, this.submitLabel = 'Başla'});
         …
       }
       ```
       - Ad alanı (`AppTextField`, en fazla 50 karakter; doğrulama `displayNameError` — GC1.2'nin `auth_validators.dart` dosyasından).
       - `SegmentedButton`: "Son adet tarihimi biliyorum" / "Doktorumun verdiği tahmini doğum tarihi". Yalnızca seçilen tarih gönderilir, diğeri `null`.
       - Tarih seçici: `showDatePicker(context: context, locale: const Locale('tr', 'TR'), …)`; SAT için `firstDate = today − 300 gün`, `lastDate = today`; TDT için `firstDate = today − 28 gün`, `lastDate = today + 280 gün`. Seçilen tarih "17 Mayıs 2026" biçiminde (`DateFormat('d MMMM y', 'tr_TR')`).
       - Uyarı (`lmpDateWarning`) sarı bilgi kutusunda; hatalar alan altında.
       - Altta `Disclaimers.estimate` metni.
       - `AppButton(label: submitLabel, isLoading: isSubmitting)`; `errorMessage` varsa formun üstünde.
  - **Kabul ölçütleri:**
    - [x] İki tarih de boşken gönderilemiyor
    - [x] Gelecek SAT seçilemiyor / hata veriyor
    - [x] Görünümde `flutter_riverpod` ve `supabase_flutter` importu yok
  - **Testler:**
    - `test/unit/pregnancy/pregnancy_validators_test.dart`: her fonksiyon için sınır değerleri (tam sınır, bir gün öncesi/sonrası), `null` girdiler.
    - `test/widget/pregnancy/onboarding_view_test.dart` (W3): boş form → hata metni ve `onSubmit` çağrılmıyor; geçerli SAT seçilip gönderilince `onSubmit` doğru `OnboardingInput` ile çağrılıyor (tarih seçiciyi açmadan test etmek için `initialLmpDate` kullan); `isSubmitting` iken buton devre dışı.
  - **Referans:** [data-model §4.4](../../data-model.md#44-girdi-doğrulama-uygulama-tarafı), [kod-kaliplari §2](../../kod-kaliplari.md#2-view--screen-ayrımı-paralel-çalışmanın-temeli)

- [x] **BY1.2 — Haftalık içerik şeması ve ayrıştırıcı**
  - **Dal:** `feature/by1-icerik-semasi` · **Bağımlı:** G1.1 · **Süre:** 1 gün
  - **Amaç:** İçerik dosyasının biçimini kod ve testle sabitlemek; hatalı içeriğin APK'ya girmesini engellemek.
  - **Adımlar:**
    1. `assets/content/weekly_tr.json`: [content-strategy §3](../../content-strategy.md#3-saklama-biçimi) şeması. `schema_version: 1`, `content_version: "2026-10-26"`, `sources`: en az şu üçü (her birinde `id`, `title`, `publisher`, `url`, `accessed_on`):
       - `saglik-bakanligi-dobr-2018` — Doğum Öncesi Bakım Yönetim Rehberi, T.C. Sağlık Bakanlığı HSGM (WHO platformu kopyası URL'si content-strategy §7'de)
       - `who-anc-2016` — WHO recommendations on antenatal care for a positive pregnancy experience
       - `nhs-week-by-week` — NHS Pregnancy week by week (yalnızca konu başlıkları için)
       `weeks`: şimdilik boş liste `[]` (içerik BY2.1'de).
    2. `pubspec.yaml` → `flutter: assets:` altına `- assets/content/` ekle.
    3. `lib/features/content/domain/weekly_content.dart`:
       - `enum ContentStatus { draft, published }` (bilinmeyen değer → `ArgumentError`)
       - `class ContentSource { id, title, publisher, url, accessedOn (DateTime, CalendarDate.parse) }`
       - `class WeekContent { week, status, title, baby, mother, tips (List<String>), sourceIds, writtenBy, reviewedBy?, reviewedOn? }`
       - `class WeeklyContentFile { schemaVersion, contentVersion, sources, weeks; WeekContent? publishedWeek(int week); ContentSource? sourceById(String id); factory fromJson(Map<String, dynamic>); }`
    4. `test/unit/content/weekly_content_file_test.dart` (**içerik doğrulama testi**, gerçek dosyayı `File('assets/content/weekly_tr.json')` ile okur): JSON ayrışıyor; `schema_version == 1`; hafta numaraları benzersiz ve 4–40 aralığında; her `published` haftada `title`, `baby`, `mother` boş değil, en az bir `source_ids` var ve hepsi `sources` içinde, `reviewed_by` dolu ve `written_by`'dan farklı, `reviewed_on` geçerli tarih; her kaynakta `https://` ile başlayan `url` ve geçerli `accessed_on`.
  - **Kabul ölçütleri:** [x] test, kasıtlı bozulmuş bir kopyada (geçici olarak) kırmızı oluyor — PR açıklamasında belirt · [x] asset pubspec'te
  - **Testler:** yukarıdaki + model için `fromJson` birim testi (bilinmeyen `status`).
  - **Referans:** [ADR-006](../../adr/ADR-006-content-strategy.md), [content-strategy §3](../../content-strategy.md#3-saklama-biçimi)

- [x] **BY1.K — Hafta 1 kontrolü**
  - **Dal:** `chore/by1k-kontrol` · **Bağımlı:** BY1.1, BY1.2 · **Süre:** 1 saat
  - **Adımlar:**
    1. `git switch main && git pull && git switch -c chore/by1k-kontrol`.
    2. BY1.1 ve BY1.2 kabul ölçütlerini `main` üzerinde dene; `flutter analyze && flutter test`.
    3. Eksikler için `BY1.F1 — …` görevi ekle; günlüğe haftalık özet.
  - **Kabul ölçütleri:** [x] Hafta 1 maddeleri `[x]` veya F görevi

## Hafta 2 (26 Ekim – 1 Kasım)

- [x] **BY2.1 — Demo haftalarının içeriği**
  - **Dal:** `content/by2-demo-haftalari` · **Bağımlı:** BY1.2 · **Süre:** 2 gün
  - **Amaç:** Sunumda kullanılacak haftaların kaynaklı, incelenmiş içeriği.
  - **Adımlar:**
    1. Haftalar: **8, 12, 16, 20, 24, 28, 32, 36, 40**. Her hafta için `title` (kısa), `baby` (bebeğin gelişimi, 2–3 cümle), `mother` (annede olası değişiklikler, 2–3 cümle), `tips` (2–3 genel öneri; tanı/tedavi yok; "doktoruna danış" dili), `source_ids`, `written_by: "Büşra Yaşar"`, `status: "draft"`.
    2. Türkiye izlem takvimine uyan haftalarda (ilk 14 hafta, 18–24, 24–28, 36–38) "Bu dönemde doktor kontrolün olabilir; sorularını Randevular bölümüne not alabilirsin." gibi uygulama içi yönlendirme cümlesi (kaynak: Sağlık Bakanlığı rehberi).
    3. PR'ı Gülbahar'a ata. Gülbahar her haftayı kaynağıyla karşılaştırır; onaylanan haftalarda `reviewed_by: "Gülbahar Çavlı"`, `reviewed_on: "<tarih>"`, `status: "published"` yapılır (aynı PR'da, onaydan sonra).
  - **Kabul ölçütleri:** [x] 9 hafta `published` (G3.R #96/#97 ile 2026-11-01) · [x] içerik doğrulama testi geçiyor · [x] tanı/tedavi ifadesi yok
  - **Testler:** `flutter test test/unit/content/`.
  - **Referans:** [content-strategy §4–5](../../content-strategy.md#4-gözden-geçirme-süreci)

- [x] **BY2.2 — Haftalık içerik kaynağı ve hafta detay ekranı**
  - **Dal:** `feature/by2-hafta-detay` · **Bağımlı:** BY1.2, GC1.1 · **Süre:** 1 gün
  - **Adımlar:**
    1. `flutter pub add url_launcher`. `android/app/src/main/AndroidManifest.xml` içindeki `<queries>` bloğuna:
       ```xml
       <intent>
           <action android:name="android.intent.action.VIEW" />
           <data android:scheme="https" />
       </intent>
       ```
    2. `lib/features/content/data/weekly_content_source.dart`: `class WeeklyContentSource { WeeklyContentSource(this._bundle); final AssetBundle _bundle; Future<WeeklyContentFile> load(); }` (`rootBundle.loadString('assets/content/weekly_tr.json')` + `jsonDecode`). `weeklyContentSourceProvider = Provider((ref) => WeeklyContentSource(rootBundle))`, `weeklyContentProvider = FutureProvider<WeeklyContentFile>(…)`.
    3. `lib/features/content/presentation/week_detail_view.dart`: parametreler `int week`, `WeekContent? content`, `List<ContentSource> sources`, `void Function(Uri) onOpenSource`. İçerik varsa başlık, "Bebeğin", "Sen", "Öneriler" bölümleri, kaynak listesi (dokununca `onOpenSource`), "Son gözden geçirme: 5 Kasım 2026", altında `Disclaimers.contentReview` ve `Disclaimers.general`. İçerik yoksa veya `draft` ise "Bu hafta için içerik hazırlanıyor."
    4. `week_detail_screen.dart` (`ConsumerWidget`): `weeklyContentProvider` + `AsyncValueView`; `onOpenSource` → `launchUrl(uri, mode: LaunchMode.externalApplication)`; açılamazsa SnackBar "Bağlantı açılamadı."
    5. Router: `/ana-sayfa/hafta/:hafta` → `WeekDetailScreen(week: int.parse(...))`; geçersiz sayı → "Bu hafta için içerik hazırlanıyor." (Gamze gözden geçirir).
  - **Kabul ölçütleri:** [x] yalnızca `published` hafta gösteriliyor · [x] kaynak bağlantısı tarayıcıda açılıyor (cihazda denendi, BY2.F2)
  - **Testler:** `test/widget/content/week_detail_view_test.dart`: yayımlanmış hafta, taslak hafta, olmayan hafta; kaynak dokunuşu `onOpenSource`'u çağırıyor.
  - **Referans:** [ADR-006 karar 3](../../adr/ADR-006-content-strategy.md#karar)

- [x] **BY2.3 — Eşiklerin kaynakla teyidi**
  - **Dal:** `docs/by2-esik-teyidi` · **Bağımlı:** BY0.1 · **Süre:** 3 saat
  - **Amaç:** Trimester sınırlarını ve giriş aralıklarını kaynağa bağlamak (Q15).
  - **Adımlar:**
    1. `docs/icerik/esik-teyidi.md`: tablo — eşik, değer ([data-model §4.2, §4.4, §5.3](../../data-model.md#42-hesaplamalar)), kaynak (rehber adı + sayfa/bölüm), yorum ("gösterim kabulü", "giriş makullüğü, klinik eşik değil").
    2. Trimester sınırları (1: 0+0–13+6, 2: 14+0–27+6, 3: 28+0+) Sağlık Bakanlığı rehberinde nasıl tanımlanıyor? Farklıysa yeni sınırı ve kaynağını yaz, Gamze'ye issue aç (G2.1 testleri değişir).
    3. Ölçüm aralıkları (kilo 20–300, sistolik 50–260, diyastolik 30–160, nabız 30–220, kan şekeri 20–600 mg/dl) yazım hatası yakalama amaçlı mı makul? Değişiklik önerin varsa issue aç ve **migration'dan önce** (BT3.1) Büşra Tıraş ile Gamze'ye bildir.
  - **Kabul ölçütleri:** [x] her eşiğin kaynağı veya "kabul" gerekçesi var · [x] değişiklik varsa issue açıldı (değişiklik yok, issue gerekmedi)
  - **Testler:** —

- [x] **BY2.4 — Haftalar 4–22 içeriği**
  - **Dal:** `content/by2-haftalar-4-22` · **Bağımlı:** BY2.1 · **Süre:** 2 gün
  - **Adımlar:** BY2.1'deki kurallarla, demo haftaları dışındaki 4–22. haftalar. Aynı PR inceleme süreci (Gamze). Bitmeyen haftalar `draft` kalabilir; uygulama "hazırlanıyor" gösterir.
  - **Kabul ölçütleri:** [x] içerik doğrulama testi geçiyor · [x] yayımlanan her hafta incelendi (G3.R ile 9 hafta yayımlandı ve hepsinde `reviewed_by` dolu; kalan 28 hafta taslak, BY6.2 listeler)
  - **Testler:** `flutter test test/unit/content/`.

- [x] **BY2.F1 — Demo haftalarının incelenip yayımlanması**
  - **Dal:** `content/by2-f1-yayimla` · **Bağımlı:** BY2.1 · **Süre:** 2 saat
  - **Amaç:** BY2.1 taslak olarak birleşti; "9 hafta `published`" ölçütü G3.R'ye taşındı.
  - **Adımlar:**
    1. Gülbahar her haftayı NHS sayfasıyla ([PR #46](https://github.com/GamzeNurAslan/YaniBasi/pull/46) kontrol listesi) cümle cümle karşılaştırır; metinler sayfa özetlerinden hazırlandığı için tam sayfa okunur.
    2. Onaylanan her hafta için `reviewed_by: "Gülbahar Çavlı"`, `reviewed_on: "<tarih>"`, `status: "published"` yapılır; düzeltme istenen metinler güncellenir.
    3. `flutter test test/unit/content/` çalıştırılır; PR'da Gülbahar'ın onayı yazılır.
  - **Kabul ölçütleri:** [x] 9 hafta `published` (8, 12, 16, 20, 24, 28, 32, 36, 40; `reviewed_by` Gamze Nur Aslan, `written_by` Büşra Yaşar; G3.R #96 ve #97 ile 2026-11-01'de yayımlandı) · [x] içerik doğrulama testi geçiyor · [x] düzeltme istenen cümle kalmadı (kaynak özetleriyle çapraz kontrolde 11 cümle düzeltildi)
  - **Testler:** `flutter test test/unit/content/`.

- [x] **BY2.F2 — Kaynak bağlantısının cihazda denenmesi**
  - **Dal:** yok (elle) · **Bağımlı:** G3.R · **Süre:** 15 dakika
  - **Amaç:** BY2.2 ölçütü "kaynak bağlantısı tarayıcıda açılıyor (cihazda denendi)" henüz denenemedi, çünkü hiçbir hafta yayımlı değil.
  - **Adımlar:** Emülatörde veya telefonda bir yayımlı haftanın detay ekranını aç (`/ana-sayfa/hafta/12`), kaynağa dokun, tarayıcının açıldığını gör; ağ kapalıyken "Bağlantı açılamadı." mesajını gör. Sonucu günlüğe yaz.
  - **Kabul ölçütleri:** [x] bağlantı tarayıcıda açılıyor · [x] açılamayınca SnackBar görünüyor (2026-11-02, Pixel 7 emülatörü; Büşra Yaşar elle denedi)

- [x] **BY2.K — Hafta 2 kontrolü**
  - **Dal:** `chore/by2k-kontrol` · **Bağımlı:** BY2.1, BY2.2, BY2.3 · **Süre:** 1 saat
  - **Adımlar:** BY1.K adımları, hafta 2 için. Ek: ana sayfadaki hafta ile hafta detay ekranındaki hafta aynı mı (GC2.3 birleştiyse).
  - **Kabul ölçütleri:** [x] Hafta 2 maddeleri `[x]` veya F görevi

## Hafta 3 (2–8 Kasım)

- [x] **BY3.1 — Ölçüm doğrulamaları ve formu**
  - **Dal:** `feature/by3-olcum-formu` · **Bağımlı:** G3.1, GC1.1 · **Süre:** 1,5 gün
  - **Adımlar:**
    1. `lib/features/measurements/domain/measurement_input.dart`: `class MeasurementInput { final MeasurementType type; final DateTime measuredAt; final double? weightKg; final int? systolicMmhg; final int? diastolicMmhg; final int? pulseBpm; final int? glucoseMgDl; final GlucoseContext? glucoseContext; final String? note; }` (BT3.2 repository bunu JSON'a çevirir).
    2. `lib/features/measurements/domain/measurement_validators.dart` (`MeasurementLimits` kullanır; sayı sabiti yazılmaz):
       - `double? parseDecimal(String text)`: boşlukları atar, `,` → `.`; `72,5` ve `72.5` kabul; geçersiz → `null`.
       - `String? weightError(String text)`, `systolicError`, `diastolicError`, `pulseError`, `glucoseError`: boş → "Bu alanı doldur."; sayı değil → "Geçerli bir sayı gir."; aralık dışı → "Bu değer geçerli bir ölçüm aralığında değil, kontrol et." Tam sayı alanlarında ondalık kabul edilmez.
       - `String? bloodPressurePairError(int? systolic, int? diastolic)`: `systolic <= diastolic` → "Büyük tansiyon küçük tansiyondan büyük olmalı."
       - `String? noteError(String? text)`: 500 karakterden uzun → "Not en fazla 500 karakter olabilir."
    3. `lib/features/measurements/presentation/measurement_form_view.dart` (`StatefulWidget`): parametreler `DateTime now`, `MeasurementInput? initial` (düzenleme), `Future<void> Function(MeasurementInput) onSubmit`, `bool isSubmitting`, `String? errorMessage`. Tür seçimi `SegmentedButton<MeasurementType>` (düzenlemede kilitli); türe göre alanlar: kilo (kg) / büyük-küçük tansiyon (mmHg) + isteğe bağlı nabız / nabız (atım/dk) / kan şekeri (mg/dl) + bağlam seçimi (Açlık, Tokluk, Rastgele); tarih ve saat seçici (varsayılan `now`, gelecek zaman seçilemez); not alanı; `Disclaimers.measurements`. Klavye: `TextInputType.numberWithOptions(decimal: true)`.
  - **Kabul ölçütleri:** [x] `65,5` kabul ediliyor · [x] sınırlar `MeasurementLimits`'ten · [x] değer yorumu ("yüksek" vb.) yok
  - **Testler:** `test/unit/measurements/measurement_validators_test.dart` (U3): her tür için alt−1, alt, üst, üst+1; virgül; boş; `systolic == diastolic`. `test/widget/measurements/measurement_form_view_test.dart` (W5): tür değişince doğru alanlar; aralık dışı değer hatası; geçerli giriş `onSubmit`'i doğru `MeasurementInput` ile çağırıyor.
  - **Referans:** [content-strategy §5](../../content-strategy.md#5-tıbbi-sınırlar)

- [x] **BY3.2 (S) — Belirti günlüğü görünümü**
  - **Dal:** `feature/by3-belirti-gorunumu` · **Bağımlı:** GC1.1 · **Süre:** 1 gün
  - **Adımlar:**
    1. `lib/features/symptoms/domain/symptom_type.dart`: `enum SymptomType` — `nausea` "Bulantı", `vomiting` "Kusma", `headache` "Baş ağrısı", `backPain` ("back_pain") "Bel/sırt ağrısı", `abdominalPain` ("abdominal_pain") "Karın ağrısı", `fatigue` "Yorgunluk", `swelling` "Şişlik (ödem)", `heartburn` "Mide yanması", `contractions` "Kasılma", `other` "Diğer"; `dbValue` + `fromDb` (BT3.4 SQL listesiyle **aynı**).
    2. `presentation/symptom_form_view.dart`: belirti seçimi (çipler), şiddet 1–5 (`Slider` veya 5 düğme; etiketler "Çok hafif" … "Çok şiddetli"), tarih-saat, not (≤ 500), üstte uyarı kutusu: "Belirti kaydı tanı amaçlı değildir. Şiddetli ya da endişe verici bir belirtin varsa 112'yi ara veya bir sağlık kuruluşuna başvur." `onSubmit(SymptomInput)`.
    3. `presentation/symptom_list_view.dart`: liste (belirti, şiddet, tarih), silme onayı, boş durum.
  - **Kabul ölçütleri:** [x] uyarı her zaman görünür (`symptom_form_view_test`, `symptom_form_screen_test`) · [x] renkli risk göstergesi yok (renk yalnızca form hata mesajında)
  - **Testler:** widget testleri: gönderim, boş durum.
  - **Düzeltme (2026-11-02, Büşra Tıraş; Meyrem onayıyla, ANA-PLAN §2.1):** `symptom_form_view_test.dart` "isSubmitting iken Kaydet çağrılmaz" testi ekran dışındaki düğmeye kaydırmadan dokunuyordu (hit-test uyarısı; dokunuş düğmeye ulaşmadığı için test davranışı sınamıyordu). `ensureVisible` + `onPressed == null` kontrolü eklendi.

- [x] **BY3.3 — Haftalar 23–40 içeriği (demo dışı)**
  - **Dal:** `content/by3-haftalar-23-40` · **Bağımlı:** BY2.4 · **Süre:** 2 gün
  - **Adımlar:** BY2.1 kurallarıyla, demo haftaları dışındaki 23–40. haftalar; inceleme Gamze'de.
  - **Kabul ölçütleri:** [x] içerik doğrulama testi geçiyor (13 hafta eklendi: 23, 25, 26, 27, 29, 30, 31, 33, 34, 35, 37, 38, 39; hepsi `draft`, inceleme bekliyor)
  - **Testler:** `flutter test test/unit/content/`.

- [x] **BY3.K — Hafta 3 kontrolü**
  - **Dal:** `chore/by3k-kontrol` · **Bağımlı:** BY3.1 · **Süre:** 1 saat
  - **Adımlar:** BY1.K adımları, hafta 3 için (paket S yapıldıysa BY3.2 de).
  - **Kabul ölçütleri:** [x] Hafta 3 maddeleri `[x]`/`[-]` veya F görevi (BY3.1, BY3.3 `[x]`; BY3.2 (S) paket kararı bekliyor, BY3.2 sonradan yapıldı ve `[x]`; yeni F görevi gerekmedi)

## Hafta 4 (9–15 Kasım)

- [x] **BT4.M — Randevu ve soru modelleri**
  - **Dal:** `feature/bt4-randevu-modeli` · **Bağımlı:** BT4.1 · **Süre:** 2 saat
  - **Amaç:** Modelleri RLS beklemeden birleştirmek; BY4.1 ve GC4.1 hemen başlayabilsin. Büşra Tıraş BT4.2'de bu modelleri kullanır.
  - **Adımlar:**
    1. `lib/features/appointments/domain/appointment.dart`: `enum AppointmentStatus { planned, completed, cancelled }`; `Appointment { id, pregnancyId, title, scheduledAt (yerel), doctorName?, location?, notes?, status, reminderOffsetMinutes? }` + `fromJson`; `AppointmentInput` (yazma için).
    2. `appointment_question.dart`: `AppointmentQuestion { id, appointmentId, question, answerNote?, isAsked, position }` + `fromJson`.
  - **Kabul ölçütleri:** [x] Supabase importu yok · [x] 14:00 yerel kaydedilen randevu modelde 14:00
  - **Testler:** model gidiş-dönüşleri (U5); `scheduledAt` saat dilimi testi (`DateTime(2026,11,12,14)` → JSON → model aynı yerel saat).

- [x] **BY4.1 — Randevu soruları görünümü**
  - **Dal:** `feature/by4-soru-gorunumu` · **Bağımlı:** BT4.M, GC1.1 · **Süre:** 1 gün
  - **Adımlar:** `lib/features/appointments/presentation/appointment_questions_view.dart`: parametreler `List<AppointmentQuestion> questions`, `bool readOnly` (iptal edilmiş randevuda), callback'ler `onAdd(String)`, `onEditText(String id, String text)`, `onToggleAsked(String id, bool)`, `onReorder(List<String> orderedIds)`, `onDelete(String id)`. Yeni soru alanı (1–500 karakter; boş soru eklenemez), `ReorderableListView` (sürükle-bırak), her satırda onay kutusu ("Soruldu"), düzenle, sil (onaylı). Boş durum: "Doktoruna sormak istediklerini buraya not al."
  - **Kabul ölçütleri:** [x] boş soru eklenemiyor · [x] sıralama callback'i yeni sırayı veriyor · [x] Riverpod/Supabase importu yok
  - **Testler:** `test/widget/appointments/appointment_questions_view_test.dart` (W6 parçası): ekleme, işaretleme, silme onayı, `readOnly`.

- [x] **GC4.1 — Randevu görünümleri** (Gülbahar'dan devralındı, 2026-11-01)
  - **Dal:** `feature/gc4-randevu-gorunumleri` · **Bağımlı:** BT4.M, G4.1 · **Süre:** 1,5 gün
  - **Adımlar:**
    1. `lib/features/appointments/domain/appointment_validators.dart`: `titleError` (1–120), `doctorNameError` (≤ 120), `locationError` (≤ 200), `notesError` (≤ 2000), `scheduledAtWarning(DateTime at, DateTime now)` (geçmişse "Bu tarih geçmişte. Geçmiş bir randevuyu kaydediyorsan sorun yok.").
    2. `appointment_list_view.dart`: `AppointmentListView({required List<Appointment> upcoming, required List<Appointment> past, required void Function(Appointment) onOpen, required VoidCallback onAdd})`; "Yaklaşan" ve "Geçmiş" bölümleri; durum rozeti (Planlandı / Tamamlandı / İptal edildi; renk + metin); boş durum.
    3. `appointment_form_view.dart`: `AppointmentFormView({required DateTime now, AppointmentInput? initial, required Future<void> Function(AppointmentInput) onSubmit, bool isSubmitting = false, String? errorMessage, bool notificationsDenied = false})`; başlık, tarih + saat seçicileri (Türkçe), doktor adı, yer, notlar, hatırlatma seçimi (`reminderOffsetOptions` + etiketleri, G4.1); altında "Hatırlatma yaklaşık zamanda gelir." ve `notificationsDenied` ise `InfoBanner` "Bildirim izni kapalı; hatırlatma gönderilemez. Ayarlardan açabilirsin."
    4. `appointment_detail_view.dart`: `AppointmentDetailView({required Appointment appointment, required Widget questionsSection, required VoidCallback onEdit, required Future<void> Function(AppointmentStatus) onChangeStatus, required Future<void> Function() onDelete})`; bilgi kartı, "Tamamlandı olarak işaretle" / "İptal et" (onaylı), silme onayı ("Randevu ve soruları silinecek."), iptal edilmişse sorular salt okunur.
  - **Kabul ölçütleri:** [x] 14:00 seçilen randevu 14:00 görünüyor · [x] Riverpod/Supabase importu yok
  - **Testler:** `test/unit/appointments/appointment_validators_test.dart` (U4); görünümler için widget testleri (liste bölümleri, form doğrulama, durum değiştirme onayı).

- [x] **BY4.2 — Hazırlık listesi şablonu ve tehlike işaretleri**
  - **Dal:** `content/by4-hazirlik-ve-tehlike` · **Bağımlı:** BY1.2 · **Süre:** 1,5 gün
  - **Adımlar:**
    1. `assets/checklists/hospital_bag_tr.json`: `{ "list_key": "hospital_bag", "version": 1, "groups": [{"key": "anne", "title": "Senin için"}, {"key": "bebek", "title": "Bebek için"}, {"key": "belgeler", "title": "Belgeler"}], "items": [{ "key": "kimlik_karti", "title": "Kimlik kartı", "group": "belgeler" }, …] }`. 25–35 madde; `key` yalnızca `[a-z0-9_]`, benzersiz ve **asla yeniden kullanılmaz** (silinen madde kimliği yeni maddeye verilmez). `pubspec.yaml` assets'e `- assets/checklists/`.
    2. `test/unit/checklist/hospital_bag_template_test.dart`: anahtarlar benzersiz, regex'e uyuyor, her maddenin grubu `groups` içinde.
    3. `lib/features/content/domain/disclaimers.dart`'a ekle: `dangerSignsTitle` "Ne zaman hemen yardım almalısın?", `dangerSigns` (liste: Sağlık Bakanlığı rehberindeki tehlike işaretleri — vajinal kanama, su gelmesi, şiddetli baş ağrısı veya bulanık görme, yüksek ateş, şiddetli karın ağrısı, nefes darlığı, bebek hareketlerinde belirgin azalma, nöbet vb.; listeyi rehberden **doğrula** ve kaynağını yorumda belirt), `emergencyCall` "Bu belirtilerden biri varsa 112'yi ara veya en yakın sağlık kuruluşuna başvur. Bu uygulama acil yardım sağlamaz."
    4. `lib/features/content/presentation/danger_signs_screen.dart` (statik, veri yok): başlık, liste, 112 metni, kaynak bağlantısı. Router: `/ana-sayfa/tehlike-isaretleri`.
  - **Kabul ölçütleri:** [x] şablon testi geçiyor · [x] tehlike işaretleri kaynaklı ve incelemeden geçti (kaynaklı: rehber madde 6.2'deki 13 işaretin hepsi; inceleme G3.R'de) · [x] uygulama yardım vaat etmiyor
  - **Testler:** şablon testi; `danger_signs_screen` duman testi.
  - **Referans:** [content-strategy §6](../../content-strategy.md#6-acil-durum-metinleri)

- [x] **BT4.3 — Hazırlık listesi verisi** (Büşra Tıraş'tan devralındı, 2026-11-01) (devralındı → Büşra Tıraş, 2026-11-01)
  - **Dal:** `feature/bt4-hazirlik-verisi` · **Bağımlı:** M4.1, BY4.2 · **Süre:** 4 saat
  - **Adımlar:**
    1. `lib/features/checklist/domain/checklist.dart`: `ChecklistTemplateItem { key, title, group }`, `ChecklistEntry { key, title, group, isDone }`, `List<ChecklistEntry> mergeChecklist(List<ChecklistTemplateItem> template, Set<String> completedKeys)` (şablonda olmayan anahtar yok sayılır, sıra şablondaki gibi), `({int done, int total}) progressOf(List<ChecklistEntry>)`.
    2. `data/checklist_repository.dart`: `loadTemplate()` (`rootBundle.loadString('assets/checklists/hospital_bag_tr.json')`; şablon biçimi BY4.2), `fetchCompletedKeys(String pregnancyId)`, `mark({pregnancyId, itemKey})` (insert), `unmark({pregnancyId, itemKey})` (delete). `list_key` = `'hospital_bag'`.
    3. `checklistProvider` (birleşik liste) ve `checklistProgressProvider` (G4.2 kullanır).
  - **Kabul ölçütleri:** [x] şablon her kullanıcıya kopyalanmıyor · [x] aynı madde iki kez işaretlenince hata kullanıcıya gösterilmiyor (zaten işaretli sayılır)
  - **Testler:** `test/unit/checklist/merge_checklist_test.dart` (U7): tamamlanma oranı; şablonda olmayan anahtar yok sayılır; boş ilerleme.


- [x] **GC4.3 — Hazırlık listesi görünümü** (Gülbahar'dan devralındı, 2026-11-01)
  - **Dal:** `feature/gc4-hazirlik-listesi` · **Bağımlı:** BT4.3 · **Süre:** 1,5 gün
  - **Adımlar:** `lib/features/checklist/presentation/checklist_view.dart`: `ChecklistView({required List<ChecklistEntry> entries, required Map<String, String> groupTitles, required Future<void> Function(String key, bool done) onToggle})` (`StatefulWidget`). Grup başlıkları, üstte ilerleme ("12/30 hazır" + çubuk). **İyimser işaretleme:** dokununca yerel durumda hemen işaretle, `onToggle`'ı bekle; hata fırlatırsa işareti geri al ve SnackBar "Kaydedilemedi, tekrar dene." Ardından `checklist_screen.dart` (`/ana-sayfa/hazirlik`; BT4.4'ten buraya alındı): `onToggle` → mark/unmark, hata olursa fırlatır ki görünüm geri alsın; router'a rota; kaydetme sonrası ilgili sağlayıcıları `invalidate` et.
  - **Kabul ölçütleri:** [x] hata olunca işaret geri alınıyor · [x] ilerleme doğru · [x] liste işaretleri kalıcı (screen testinde mark/unmark + yeniden okuma; gerçek Supabase denemesi yapılmadı)
  - **Testler:** `test/widget/checklist/checklist_view_test.dart` (W7): işaretle → ilerleme artar; `onToggle` hata fırlatınca işaret geri alınır ve mesaj görünür; `test/widget/checklist/checklist_screen_test.dart` (W7): işaretle/kaldır, hata durumunda geri alma.

- [x] **BY4.K — Hafta 4 kontrolü**
  - **Dal:** `chore/by4k-kontrol` · **Bağımlı:** BY4.1, BY4.2, GC4.1, GC4.3 · **Süre:** 2 saat
  - **Adımlar:** BY1.K adımları, hafta 4 için; randevu ve liste ekranları 360 dp ve 1,3 yazı ölçeğinde (GC4.K'den).
  - **Kabul ölçütleri:** [x] Hafta 4 maddeleri `[x]` veya F görevi (#118)

## Hafta 5 (16–22 Kasım)

- [x] **BY5.1 — Randevu sonrası not**
  - **Dal:** `feature/by5-cevap-notu` · **Bağımlı:** BY4.1, BT4.4 · **Süre:** 4 saat
  - **Adımlar:** `appointment_questions_view.dart`'a her soru için "Doktorun cevabı / notun" alanı (`answerNote`, ≤ 2000 karakter) ve `onEditAnswerNote(String id, String note)` callback'i; `appointment_detail_screen.dart`'ta (Büşra Tıraş'ın dosyası; PR'a onu da ekle) `updateAnswerNote`'a bağla. Not alanı, randevu `completed` olduğunda öne çıkar.
  - **Kabul ölçütleri:** [x] not kaydedilip yeniden açınca görünüyor (#120)
  - **Testler:** widget testi: not düzenleme callback'i.

- [x] **BY5.3 (P) — Rapor seçim görünümü**
  - **Dal:** `feature/by5-rapor-secimi` · **Bağımlı:** G5.1 · **Süre:** 4 saat
  - **Adımlar:** `lib/features/report/presentation/report_options_view.dart`: tarih aralığı (başlangıç–bitiş seçicileri, ön ayarlar "Son 30 gün", "Gebelik başından beri"), ölçüm türü onay kutuları, "Randevuları ekle", "Soruları ve notları ekle" anahtarları; `onPreview(ReportOptions)`. Hiç tür seçilmeden ve randevu kapalıyken "Önizle" devre dışı. Altta: "Rapor yalnızca bu telefonda oluşturulur. Paylaşıp paylaşmamaya sen karar verirsin."
  - **Kabul ölçütleri:** [x] seçimler `ReportOptions`'a doğru dönüşüyor
  - **Testler:** widget testi.

- [x] **BY5.2 (P) — Rapor metin incelemesi**
  - **Dal:** `docs/by5-rapor-incelemesi` · **Bağımlı:** GC5.2 · **Süre:** 2 saat
  - **Adımlar:** Örnek bir PDF üret (sentetik verilerle) ve her metni oku: yorum, tanı, "normal/yüksek" ifadesi, renkli uyarı yok mu; başlıklar doğru mu; alt bilgi "Bu rapor kişisel kayıtlardan oluşturulmuştur, tıbbi değerlendirme içermez." var mı. Bulguları `docs/icerik/rapor-incelemesi.md` dosyasına yaz; düzeltme gerekiyorsa GC5.2'nin sahibi Meyrem'e issue aç.
  - **Kabul ölçütleri:** [x] inceleme dosyası var, bulgular kapatıldı (#159)

- [x] **BY5.K — Hafta 5 kontrolü**
  - **Dal:** `chore/by5k-kontrol` · **Bağımlı:** BY5.1, G5.0 · **Süre:** 1 saat
  - **Adımlar:** BY1.K adımları, hafta 5 için. P ertelendiyse BY5.2, BY5.3 `[-]`.
  - **Kabul ölçütleri:** [x] Hafta 5 maddeleri `[x]`/`[-]`

## Hafta 6 (23–29 Kasım)

- [x] **BY6.1 — Fonksiyonel testler**
  - **Dal:** `test/by6-fonksiyonel` · **Bağımlı:** G5.0 · **Süre:** 1,5 gün
  - **Adımlar:**
    1. `docs/test-kayitlari/fonksiyonel-hafta6.md`: her özellik için senaryo tablosu (adım, beklenen, sonuç ✓/✗, not): başlangıç formu, gebelik düzenleme/sonlandırma, haftalık içerik, ölçümler (4 tür), randevu + sorular + not, hazırlık listesi, tehlike işaretleri. Hem yerel hem bulut demo projesinde.
    2. W3, W5, W6 widget testlerinde eksik kalan senaryoları tamamla ([testing-strategy §5](../../testing-strategy.md#5-widget-testleri-testwidget)).
    3. Hataları GitHub Issue olarak aç (öncelik + modül etiketi).
  - **Kabul ölçütleri:** [x] kayıt dosyası dolu · [x] W3/W5/W6 tamam

- [x] **BY6.2 — İçeriğin son gözden geçirmesi**
  - **Dal:** `content/by6-son-gozden-gecirme` · **Bağımlı:** BY3.3 · **En erken:** 2026-11-23 · **Süre:** 4 saat
  - **Adımlar:** Bütün kaynak bağlantılarını aç (kırık bağlantı var mı), `accessed_on` tarihlerini güncelle, `content_version`'ı artır, hâlâ `draft` olan haftaları listele ve günlüğe yaz.
  - **Kabul ölçütleri:** [x] kırık bağlantı yok · [x] içerik doğrulama testi geçiyor

- [x] **GC6.2 — Cihaz testleri** (Gülbahar'dan devralındı, 2026-11-01)
  - **Dal:** `test/gc6-cihaz-testleri` · **Bağımlı:** GC6.1 · **Süre:** 1 gün
  - **Adımlar:** En az iki farklı Android cihazda (veya bir cihaz + bir emülatör) **release APK** ile [testing-strategy §6.1](../../testing-strategy.md#61-manuel-cihaz-kontrolleri-gerçek-android-cihaz) listesinin tamamı; sonuçlar `docs/test-kayitlari/cihaz-hafta6.md` (cihaz, Android sürümü, madde, sonuç, not); hatalar GitHub Issue.
  - **Kabul ölçütleri:** [x] liste eksiksiz · [x] kritik hata yok veya issue açıldı

- [-] **G6.F1 — macOS eklenti kaydı** (Gamze'den devralındı, 2026-11-19)
  - **Dal:** `fix/g6f1-macos-eklenti-kaydi` · **Bağımlı:** GC4.2, GC5.2 · **Süre:** 30 dk
  - **Amaç:** macOS'ta bildirim ve PDF paylaşım eklentilerinin kayıtlarının güncel olduğunun doğrulanması.
  - **Başlangıç durumu:** Gamze, `flutter pub get` ile `macos/Flutter/GeneratedPluginRegistrant.swift` dosyasına `flutter_local_notifications`, `flutter_timezone` ve `share_plus` kayıtlarını ekledi. Hedefli paylaşım/bildirim testleri 8/8 geçti.
  - **Adımlar:** macOS'ta `flutter pub get` çalıştır; oluşan kaydı gözden geçir; `flutter build macos` ile derlemeyi doğrula. Doğrulanmış kayıt değişikliğini `G6.F1: macOS eklenti kaydı` başlıklı PR ile gönder.
  - **Kabul ölçütleri:** [-] macOS derlemesi Windows ortamında doğrulanamadı; sonraki bakım sürümünde macOS ortamı gerekir · [x] üretilmiş eklenti kaydı gözden geçirildi

- [x] **BY6.F1 — Fonksiyonel kaydın elle sütunları**
  - **Dal:** `test/by6f1-elle-sutunlar` · **Bağımlı:** BY6.1, GC6.2 · **Süre:** 1 saat
  - **Amaç:** `docs/test-kayitlari/fonksiyonel-hafta6.md` içindeki 18 senaryonun "yerel" ve "bulut" elle sütunlarındaki ⏳ işaretlerinin kapatılması (BY6.K kontrolünde bulundu).
  - **Adımlar:** Senaryoları bulut demo projesinde (APK veya `flutter run`) elle dene. [cihaz-hafta6.md](../../test-kayitlari/cihaz-hafta6.md) içinde aynı akışı kapsayan maddeler varsa (E1–E8) oraya atıf yazılabilir; kapsanmayanları (örn. ölçüm türleri, hazırlık listesi, tehlike işaretleri) denemeden ✓ yazma. Hata bulunursa GitHub Issue aç ve numarasını "Not" sütununa yaz.
  - **Kabul ölçütleri:** [x] hiçbir satırda ⏳ kalmadı · [x] hata varsa issue numarası yazılı

- [x] **BY6.K — Hafta 6 kontrolü**
  - **Dal:** `chore/by6k-kontrol` · **Bağımlı:** BY6.1, BY6.2, GC6.2 · **Süre:** 1 saat
  - **Adımlar:** Açtığın issue'ların durumu; kritik/yüksek kaldı mı.
  - **Kabul ölçütleri:** [x] kritik/yüksek issue yok

## Hafta 7 (30 Kasım – 6 Aralık)

- [x] **GC7.3 — Sunum görselleri** (Gülbahar'dan devralındı, 2026-11-01)
  - **Dal:** `docs/gc7-sunum` · **Bağımlı:** GC7.1 · **Süre:** 4 saat
  - **Adımlar:** Demo hesabıyla (yalnızca sentetik veri) her ana ekranın ekran görüntüsü → `docs/sunum/ekranlar/<sıra>-<ekran>.png` (≤ 500 KB, gerekirse küçült); mimari diyagram ve akış görselleri `docs/sunum/`. BY7.1 kullanıcı rehberi bu görüntüleri kullanır.
  - **Kabul ölçütleri:** [x] görüntülerde gerçek kişi verisi yok · [x] her MVP ekranı var

- [x] **BY7.1 — Kullanıcı rehberi**
  - **Dal:** `docs/by7-kullanici-rehberi` · **Bağımlı:** BY6.1, GC7.3 · **Süre:** 4 saat
  - **Adımlar:** `docs/kullanici-rehberi.md`: uygulamayı kurma (APK), kayıt, rıza, başlangıç formu, ana sayfa, ölçümler, randevular ve sorular, hazırlık listesi, (P) rapor, çıkış; her bölümde 1 ekran görüntüsü (GC7.3'ten) ve kısa açıklama; "Bu bir öğrenci projesidir" uyarısı.
  - **Kabul ölçütleri:** [x] her MVP özelliği anlatılmış

- [x] **BY7.2 — Kaynaklar ve tıbbi sınırlar belgesi**
  - **Dal:** `docs/by7-icerik-belgesi` · **Bağımlı:** BY6.2 · **Süre:** 2 saat
  - **Adımlar:** `docs/content-strategy.md`'yi uygulandığı hâliyle güncelle: kullanılan kaynakların son listesi, yayımlanan hafta sayısı, inceleme süreci nasıl işledi, uygulamadaki uyarı metinlerinin son hâli.
  - **Kabul ölçütleri:** [x] belge uygulamayla tutarlı

- [x] **BY7.3 — Demo persona senaryosu**
  - **Dal:** `docs/by7-persona` · **Bağımlı:** BY7.1 · **Süre:** 2 saat
  - **Adımlar:** "Ayşe, 24. hafta" sentetik personası: kısa hikâye, demo hesabı (`ayse.demo@example.com`), demo sırasında girilecek veriler (tarih, ölçümler, randevu, sorular) ve sıra. Gamze bunu G7.2'de demo senaryosuna dönüştürür. Metni `docs/demo-senaryosu.md` taslağı olarak değil, `docs/icerik/persona-ayse.md` olarak yaz.
  - **Kabul ölçütleri:** [x] gerçek kişi bilgisi yok · [x] veriler seed (BT7.2) ile uyumlu

- [x] **BY7.K — Final kontrolü**
  - **Dal:** `chore/by7k-kontrol` · **Bağımlı:** BY7.1, BY7.2, BY7.3 · **Süre:** 1 saat
  - **Adımlar:** Planında açık görev başlığı kalmadı; macOS doğrulaması gerekçeli olarak sonraki bakım sürümüne ertelendi; günlüğe proje özeti.
  - **Kabul ölçütleri:** [x] plan kapandı
