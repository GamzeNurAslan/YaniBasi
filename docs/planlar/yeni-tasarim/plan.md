# Yeni tasarıma geçiş planı (YT)

- **Karar:** Meyrem (proje yöneticisi), 2026-11-29: "Tasarımı onaylıyorum. Sarı kayısı olsun." Eski "renkli kartlar" görünümü (M7.8) bütünüyle yeni tasarımla değişir.
- **Tasarım (tek kaynak):** [docs/ui/yeni-tasarim/](../../ui/yeni-tasarim/README.md): `ekranlar/NN-*.png` (her ekranın tam boy görüntüsü ve tasarım notları), `index.html` (tuval).
- **Kimler yapar:** Önce Meyrem; yetişmeyen görevleri Gamze, Büşra Tıraş veya Büşra Yaşar `/durum <ad> <ID>` ile devralır. Görevleri büyük ölçüde Claude Code (Sonnet) yazacağı için plan, **olası hataları önceden söyleyecek** ayrıntıda yazıldı.
- **Test kuralı (Meyrem, 2026-11-29):** Her işten sonra tam test koşma. Birkaç ekran bitince **oturumu kapatmadan ve push etmeden önce tek sefer** koştur.
- **Devir (2026-11-29):** Durum, karar araştırması ve sıradaki işler: [devir-ve-kararlar.md](devir-ve-kararlar.md). YT0–YT5.2 bitti.
- **Görev kimliği:** `YT<n>` ya da `YT<n>.<m>`. Commit ve PR başlığı: `YT5.1: Ana sayfa yeni tasarım`.

> **Bu planı uygulayan Claude oturumu için:** Kodlamaya başlamadan önce §3 (değişmeyecekler), §4 (belirteçler) ve §5'in (tuzaklar) **tamamını** oku. Görevini §6'da bul. Görevin "Ekranlar" satırındaki PNG'leri `Read` aracıyla aç ve bak. İşi bitirince §5.9'daki son kontrol listesinden geç.

---

## 0. İçindekiler

1. [Kaynaklar ve nasıl bakılır](#1-kaynaklar-ve-nasıl-bakılır)
2. [Önkoşul ve görev sırası](#2-önkoşul-ve-görev-sırası)
3. [Değişmeyecekler](#3-değişmeyecekler)
4. [Tasarım belirteçleri (Dart'a birebir)](#4-tasarım-belirteçleri-darta-birebir)
5. [Tuzaklar: bilinen hatalar ve önlemleri](#5-tuzaklar-bilinen-hatalar-ve-önlemleri)
6. [Görevler](#6-görevler)
7. [Akıllı saat ve "yakınına haber ver" (YT-S)](#7-akıllı-saat-ve-yakınına-haber-ver-yt-s)
8. [Oturum tahmini, dağıtım ve sunum](#8-oturum-tahmini-dağıtım-ve-sunum)
9. [Açık kararlar](#9-açık-kararlar)

---

## 1. Kaynaklar ve nasıl bakılır

| Ne | Nerede |
|---|---|
| Bir ekranın tam görüntüsü | `docs/ui/yeni-tasarim/ekranlar/NN-ad.png`. `Read` aracıyla aç. Alt kısımdaki "Tasarım notları" kutusu o ekranın kurallarıdır, **oku** |
| Renk, yazı, bileşen değerleri | Bu planın §4'ü (index.html'deki panolarla aynı, Dart'a çevrilmiş hali) |
| Bileşenlerin canlı hali | `docs/ui/yeni-tasarim/index.html` (tarayıcıda) |
| Eski kurallar | `docs/ui/tasarim-kurallari.md` ve `.claude/rules/tasarim.md` **YT1 birleşene kadar eski paleti anlatır.** YT1 bu iki dosyayı yeniden yazar. YT1'den önce bu ikisiyle bu plan çelişirse **bu plan** geçerlidir |

### 1.1 Ekran ↔ kod eşlemesi

`(yeni)` = kodda henüz yok. Rotalar YT3 sonrası halidir.

| No | Ekran | Rota | Kod (view / screen) | Görev |
|---|---|---|---|---|
| 01 | Açılış | `/acilis` | `lib/app/splash_screen.dart` | YT4 |
| 02 | Giriş | `/giris` | `features/auth/presentation/sign_in_view.dart`, `auth_form_layout.dart` | YT4 |
| 03 | Kayıt | `/kayit` | `sign_up_view.dart` | YT4 |
| 04–05 | Şifre sıfırla, gönderildi | `/sifre-sifirla` | `reset_password_view.dart` | YT4 |
| 06 | Açık rıza | `/riza` | `features/consent/presentation/consent_view.dart` | YT4 |
| 07 | Gebelik başlangıcı | `/baslangic` | `features/pregnancy/presentation/onboarding_view.dart` | YT4 |
| 08 | Ana sayfa | `/ana-sayfa` | `features/home/presentation/home_view.dart` (+ `home_screen.dart`), `pregnancy/presentation/pregnancy_progress_card.dart`, `content/presentation/weekly_content_card.dart` | YT5.1 |
| 09 | Haftalık içerik | `/ana-sayfa/hafta/:hafta` | `content/presentation/week_detail_view.dart` | YT5.2 |
| 10 | Gebelik takvimi | `/ana-sayfa/takvim` | `pregnancy/presentation/pregnancy_calendar_view.dart` | YT5.2 |
| 11 | Hastane çantası | `/ana-sayfa/hazirlik` | `checklist/presentation/checklist_view.dart` | YT5.2 |
| 12 | Tehlike işaretleri | `/ana-sayfa/tehlike-isaretleri` | `content/presentation/danger_signs_screen.dart`, `tools/presentation/contact_call_button.dart` | YT5.2 |
| 13 | Ölçümler | `/takip` | `measurements/presentation/measurement_list_view.dart`, `weight_chart.dart`, `measurement_filter.dart` | YT7 |
| 14 | Ölçüm ekle | `/takip/yeni`, `/takip/:id` | `measurement_form_view.dart` | YT7 |
| 15 | Belirtiler | `/takip/belirti` | `symptoms/presentation/symptom_list_view.dart`, `symptoms_screen.dart` | YT7 |
| 16 | Belirti ekle | `/takip/belirti/yeni` | `symptom_form_view.dart` | YT7 |
| 17 | Randevular | `/randevular` | `appointments/presentation/appointment_list_view.dart`, `appointments_screen.dart`, `appointment_status_badge.dart` | YT8 |
| 18 | Randevu detayı | `/randevular/:id` | `appointment_detail_view.dart`, `appointment_questions_view.dart` | YT8 |
| 19 | Randevu ekle | `/randevular/yeni`, `…/duzenle` | `appointment_form_view.dart` | YT8 |
| 20 | Profil | `/profil` | `profile/presentation/profile_view.dart` | YT9 |
| 21 | Gebelik bilgileri | `/profil/gebelik` | `pregnancy/presentation/pregnancy_edit_screen.dart` | YT9 |
| 22 | Takibi sonlandır | (alt sayfa) | `pregnancy/presentation/end_pregnancy_dialog.dart` | YT9 |
| 23 | Rızayı geri al | (diyalog) | `profile/presentation/withdraw_consent_dialog.dart` | YT9 |
| 24 | Rapor seçenekleri | `/ana-sayfa/rapor` | `report/presentation/report_options_view.dart` | YT9 |
| 25 | Rapor önizleme | `/ana-sayfa/rapor/onizleme` | `report/presentation/report_preview_view.dart` | YT9 |
| 26–28 | Boş, hata, yükleniyor | (her yer) | `core/widgets/empty_state.dart`, `error_state.dart`, `async_value_view.dart` | YT2.1, YT11 |
| 29 | Araçlar | `/araclar` (yeni sekme) | `tools/presentation/tools_screen.dart` | YT3, YT6.1 |
| 30 | Kasılma zamanlayıcı | `/araclar/kasilma` | `tools/presentation/contraction_timer_view.dart` | YT6.1 |
| 31 | Tekme sayacı | `/araclar/tekme` | `kick_counter_view.dart` | YT6.1 |
| 32 | Nefes | `/araclar/nefes` | `breathing_view.dart` | YT6.1 |
| 33 | Doğum planı | `/araclar/dogum-plani` | `birth_plan_view.dart` | YT6.2 |
| 34 | Su ve vitamin | `/araclar/su` | `water_view.dart` + (yeni) hatırlatıcı bölümü | YT6.2, YT10 |
| 35 | Bildirimler | — | `appointments/data/reminder_scheduler.dart` + (yeni) günlük hatırlatıcılar | YT10 |
| 36 | Acil durum kişisi | `/araclar/yakin` | `emergency_contact_view.dart` | YT6.2 |
| 37 | Health Connect aktarımı | `/takip/kilo-aktar` (BT7.H4 sonrası adı değişebilir) | `health_import/presentation/*` | YT12 |
| 38 | Günlük rutin | `/araclar/rutin` | `routine_view.dart` | YT6.2 |
| 39 | Bebek isimleri | `/araclar/isimler` | `baby_names_view.dart` | YT6.2 |
| 40 | Bağlı kaynaklar | `/profil/baglantilar` (yeni) | (yeni) | YT12 |
| 41 | Yakınına haber ver | `/profil/baglantilar/uyari` (yeni) | (yeni) | YT-S |
| 42 | Uyarı anı | (yeni, tam ekran) | (yeni) | YT-S |

---

## 2. Önkoşul ve görev sırası

### 2.1 Önkoşul (YT0, kod yok)

- **#206 (M7.11 + Health Connect prototipi) birleşmeli.** Yeni tasarım araç ekranlarının son halinin üstüne kurulur. (#204 M7.9 ve #205 M7.10 birleşti.)
  - **Dikkat:** #206, `feat/health-connect-prototype` dalını içeriyor; o dalın belgesi "main'e birleştirilmez" diyor. Birleştirmeden önce Meyrem karar verir: (a) olduğu gibi birleştir; Health Connect zaten hoca isteği (Q17) ve BT7.H4 prototipten devam edecek. Ya da (b) yalnızca M7.11'i ayrı PR'a al. Karar günlüğe "Karar notu" olarak yazılır.
- **#198 (BT7.H0)** Health Connect'in kapsam kararıdır. YT tasarım işlerini engellemez, yalnızca YT12 ve YT-S'yi etkiler.

### 2.2 Bağımlılık grafiği

```text
YT1 (tema) ─► YT2.1 (temel bileşenler) ─► YT2.2 (özel bileşenler) ─► YT3 (5 sekme)
                                                                      │
        ┌──────────────┬──────────────┬──────────────┬──────────────┬─┴────────────┐
        ▼              ▼              ▼              ▼              ▼              ▼
      YT4            YT5.1          YT6.1          YT7            YT8            YT9
   (giriş akışı)   (ana sayfa)    (araçlar 1)    (takip)      (randevular)   (profil/rapor)
                     │              │                                           │
                   YT5.2          YT6.2 ──────────► YT6.3 (doğum planı raporda) ◄┘
                                    │
                                  YT10 (hatırlatıcılar)

BT7.H4 (Büşra Tıraş) ─► YT12 (Health Connect ekranları) ─► YT-S0 … YT-S4 (akıllı saat uyarısı)
Hepsi ─► YT11 (son cila) ─► YT.K (kontrol)
```

- **YT1 → YT2.1 → YT2.2 → YT3 sıralıdır, paralel yapılamaz.** Hepsi ortak dosyalara dokunur.
- YT3 birleştikten sonra **YT4, YT5.1, YT6.1, YT7, YT8, YT9 birbirinden bağımsızdır**; dört kişi aynı anda yapabilir. Her biri yalnızca kendi `features/<x>/presentation/` klasörüne dokunur (§5.8 çakışma kuralı).

---

## 3. Değişmeyecekler

Bu sınırlar **her görevde** geçerlidir. Bir görev bunlardan birini değiştirmeyi gerektiriyor gibi görünüyorsa dur ve günlüğe "Karar notu" yaz; sessizce değiştirme.

1. **Veri katmanı değişmez:** `data/`, `domain/`, repository, controller, provider imzaları, Supabase sorguları, migration, RLS. Tasarım geçişi **yalnızca görünüm** işidir. İstisnalar plana açıkça yazıldı: YT3 (router), YT6.2 (acil kişi `relation` alanı), YT6.3 (rapor seçeneği), YT10 (hatırlatıcı modeli), YT-S.
2. **Metinler koddan gelir.** Ekranlarda bugün görünen metinler (buton etiketleri, başlıklar, uyarı notları, `Disclaimers.*`, hata mesajları) değişmez; widget testleri bu metinleri `find.text` ile arar. Tasarım PNG'sindeki metin koddakinden farklıysa **kod kazanır**. Yeni metin yalnızca yeni öğelerde eklenir (ör. "Kısayollar", "Bu hafta okuyabileceğin"). Bir metni değiştirmek gerçekten gerekiyorsa testi aynı PR'da güncelle ve günlüğe yaz.
3. **`Key(...)` değerleri ve test kimlikleri (U/W/R/E) korunur.** Bir widget'ı yeniden yazarken eski `key:` parametresini yeni widget'a taşı (ör. `Key('contraction-live')`, `Key('kick-elapsed')`).
4. **Tıbbi sınır:** Sağlık değerleri (kilo, tansiyon, nabız, kan şekeri, belirti şiddeti, kasılma ve tekme sayıları) **renklendirilmez ve yorumlanmaz.** Hepsi `AppColors.deep` (mürekkep) renginde. "Normal", "yüksek", "sık", "az", "hastaneye git" gibi eşik ve öneri yok. Grafik çizgisi tek renk (`primary`).
5. **Gizlilik:** Sağlık verisi loglanmaz; kullanıcıya `e.toString()` gösterilmez, `userMessageOf(error)` kullanılır. Bildirim metinleri nötrdür (`security-and-privacy.md §6.5`, `reminder_text.dart`).
6. **Kod kalıpları** (`docs/kod-kaliplari.md`): view/screen ayrımı (view saf, parametre alır; screen provider okur), `clockProvider` (doğrudan `DateTime.now()` yok), `CalendarDate`, `guardSupabase`, `SupabaseClient` yalnızca `data/` altında.
7. **Paket eklenmez.** `google_fonts` dahil. Fontlar asset olarak gömülür (§4.2). Tek istisna YT-S seçenek B'dir; o da ayrı karar ister.
8. **Flutter 3.47.7** (Dart 3.13). Sürüm yükseltilmez. Makinede başka sürüm varsa CLAUDE.md "Ortam" bölümündeki kopya yöntemi.
9. **PDF yazı tipi** `assets/fonts/NotoSans-*.ttf` olarak kalır (`report_pdf_builder.dart` bunu doğrudan yükler). Bu dosyaları silme ya da taşıma.
10. **Yapay zekâ görünümü yasağı kalıcıdır** (Meyrem: "yapay zekâ gibi durmaması önemli"). Mor/eflatun/lavanta/indigo yok; degrade, `BackdropFilter`, bulanıklık, parlayan ya da renkli gölge yok; `Icons.auto_awesome`, `smart_toy`, `psychology` yok; "AI", "yapay zekâ", "akıllı öneri" ifadesi yok; emoji ikon yok.

---

## 4. Tasarım belirteçleri (Dart'a birebir)

### 4.1 Renk: `AppColors` (YT1)

**Strateji: sabit adları değişmez, değerleri değişir.** 15 dosya `AppColors.x` kullanıyor; adlar aynı kalınca bütün ekranlar YT1 ile bir anda yeni renklere geçer ve testler kırılmaz. Yalnızca `rose` → `clay` olarak yeniden adlandırılır (tek kullanım) ve yeni sabitler eklenir.

| Sabit | Eski | **Yeni** | Tasarımdaki adı | Kullanım |
|---|---|---|---|---|
| `primary` | `#407C87` | **`#2F5D50`** | Çam | Ana buton, seçili durum, grafik çizgisi, ilerleme, bağlantı metni. Beyaz üstünde 7.5:1 |
| `primaryDark` (yeni) | — | **`#21443A`** | Çam koyu | Basılı buton, seçili çip metni, tonal buton metni |
| `seafoam` | `#A5DBDD` | **`#DFEAE4`** | Çam açığı | Seçili çip zemini, sekme göstergesi, geçmiş hafta, "Tamamlandı" rozeti, tonal buton |
| `clay` (`rose` yerine) | `#89687D` | **`#A85C24`** | Kil | **Tek vurgu, yalnızca "şimdi/bugün":** halkadaki bu hafta, takvimde bugün, tarih kutusunda ay adı, randevu noktası, kasılma "sürüyor". Beyaz üstünde 5.0:1 |
| `peach` | `#FCD8CC` | **`#F5E4DA`** | Ten | Gebelik kartı, "Bebeğin" kartı, uyarı notu zemini |
| `aqua` | `#A7E0E9` | **`#E0EBEF`** | Gök | Randevu kartı, bilgi notu, "Sen" kartı |
| `butter` | `#FBEBC0` | **`#F9E3C3`** | Bal (kayısı) | Hastane çantası, rutin, vitamin, öğrenci projesi notu |
| `canvas` (yeni) | — | **`#FBFAF7`** | Kâğıt | **Sayfa zemini** (`scaffoldBackgroundColor`) |
| `white` | `#FFFFFF` | `#FFFFFF` | Beyaz | Kart yüzeyi, dolgu üstündeki metin |
| `paper` | `#F7F3EE` | **`#F3EFE8`** | Kum | İç kutu, bölümlü kontrol zemini, alt sayfa tutamacı |
| `mist` | `#EEF1F6` | **`#F3EFE8`** | Kum | Giriş alanı dolgusu (`paper` ile aynı değer; iki ad korunur) |
| `stone` | `#E1DDD2` | **`#E8E3DA`** | Çizgi | Kart kenarlığı, ayırıcı |
| `pebble` | `#BFBBAF` | **`#D3CCBF`** | Çizgi koyu | Boş iz, pasif çerçeve, onay kutusu kenarı. **Metin rengi değil** |
| `deep` | `#1F3A40` | **`#1D2624`** | Mürekkep | Başlıklar ve **bütün sağlık değerleri** |
| `ink` | `#555A54` | **`#3D4643`** | Gövde | Paragraf metni, ikonlar |
| `muted` (yeni) | — | **`#5F6763`** | Soluk | Yardımcı metin, saat, birim, etiket. Beyaz 5.8:1, pastellerde ≥ 4.6:1 |
| `error` | `#9C4A3F` | **`#A8323E`** | Hata | Yalnızca form hatası (vişne kırmızısı; kilden ayrı). 6.6:1 |
| `errorSoft` (yeni) | — | **`#F8E1E3`** | Hata açığı | `errorContainer` |

```dart
/// Palet: docs/ui/tasarim-kurallari.md §1 (yeni tasarım v1.3). Renkler yalnızca buradan alınır.
abstract final class AppColors {
  static const primary = Color(0xFF2F5D50); // çam
  static const primaryDark = Color(0xFF21443A); // çam koyu
  static const seafoam = Color(0xFFDFEAE4); // çam açığı
  static const clay = Color(0xFFA85C24); // kil: yalnızca "şimdi/bugün"
  static const peach = Color(0xFFF5E4DA); // ten
  static const aqua = Color(0xFFE0EBEF); // gök
  static const butter = Color(0xFFF9E3C3); // bal (kayısı)
  static const canvas = Color(0xFFFBFAF7); // kâğıt: sayfa zemini
  static const white = Color(0xFFFFFFFF);
  static const paper = Color(0xFFF3EFE8); // kum: iç kutu
  static const mist = Color(0xFFF3EFE8); // kum: giriş alanı
  static const stone = Color(0xFFE8E3DA); // çizgi
  static const pebble = Color(0xFFD3CCBF); // çizgi koyu (metin değil)
  static const deep = Color(0xFF1D2624); // mürekkep: başlık ve değerler
  static const ink = Color(0xFF3D4643); // gövde
  static const muted = Color(0xFF5F6763); // soluk
  static const error = Color(0xFFA8323E); // hata
  static const errorSoft = Color(0xFFF8E1E3); // hata açığı
}
```

`ColorScheme` (açık kurucu; `fromSeed` yasak):

| Rol | Değer | Rol | Değer |
|---|---|---|---|
| `primary` | `primary` | `onPrimary` | `white` |
| `primaryContainer` | `seafoam` | `onPrimaryContainer` | `primaryDark` |
| `secondary` | `clay` | `onSecondary` | `white` |
| `secondaryContainer` | `seafoam` | `onSecondaryContainer` | `primaryDark` |
| `tertiary` | `primary` | `onTertiary` | `white` |
| `tertiaryContainer` | `aqua` | `onTertiaryContainer` | `deep` |
| `error` | `error` | `onError` | `white` |
| `errorContainer` | `errorSoft` | `onErrorContainer` | `deep` |
| `surface` | `canvas` | `onSurface` | `ink` |
| `surfaceContainerLowest` | `white` | `surfaceContainerLow` | `white` |
| `surfaceContainer` | `paper` | `surfaceContainerHigh` | `mist` |
| `surfaceContainerHighest` | `stone` | `onSurfaceVariant` | `muted` |
| `outline` | `pebble` | `outlineVariant` | `stone` |
| `surfaceTint` | `Colors.transparent` | `shadow` | `deep` |
| `inverseSurface` | `deep` | `onInverseSurface` | `white` |
| `inversePrimary` | `seafoam` | `scrim` | `deep` |

> `secondaryContainer` **`seafoam`** olmalı, `peach` değil: Material 3 `NavigationBar` göstergesi ve `FilledButton.tonal` bu rolü kullanır. `peach` verirsen sekme göstergesi ten rengi olur.

### 4.2 Yazı tipi (YT1)

**Statik TTF** kullanılır. Variable font (`DMSans[opsz,wght].ttf`, `Fraunces[...].ttf`) **kullanılmaz**: Flutter'da `FontWeight` variable fontun `wght` eksenine her durumda uygulanmıyor ve sonuç cihaza göre değişiyor.

İndirme adresleri doğrulandı (2026-11-29, hepsi HTTP 200):

```bash
mkdir -p assets/fonts && cd assets/fonts
B=https://raw.githubusercontent.com/googlefonts/dm-fonts/main/Sans
curl -fLO $B/fonts/ttf/DMSans-Regular.ttf
curl -fLO $B/fonts/ttf/DMSans-Medium.ttf
curl -fLO $B/fonts/ttf/DMSans-SemiBold.ttf
curl -fLO $B/fonts/ttf/DMSans-Bold.ttf
curl -fL -o OFL-DMSans.txt $B/OFL.txt
F=https://raw.githubusercontent.com/undercasetype/Fraunces/master
curl -fLO $F/fonts/ttf/Fraunces72pt-Regular.ttf
curl -fLO $F/fonts/ttf/Fraunces72pt-SemiBold.ttf
curl -fL -o OFL-Fraunces.txt $F/OFL.txt
```

- `curl -f` başarısız indirmede hata verir; her dosya 75–110 KB olmalı. 1 KB'lık bir dosya HTML hata sayfasıdır, kullanma.
- **Fraunces'ın statik Medium (500) dosyası yok.** Başlıklar **`FontWeight.w400` (Regular)** kullanır; vurgu gerekirse `w600`. Tasarımın HTML'i de v1.3'te 400'e çekildi.
- Var olan `assets/fonts/OFL.txt` Noto Sans'ındır; dokunma. Yeni lisanslar ayrı adla (`OFL-DMSans.txt`, `OFL-Fraunces.txt`).
- Türkçe karakter denetimi: YT1 testinde `ĞÜŞİÖÇ ğüşıöç` metni iki yazı tipinde de çizilmeli (§6 YT1 testleri).

`pubspec.yaml` (`flutter:` altında; `assets:` listesi aynen kalır):

```yaml
  fonts:
    - family: DMSans
      fonts:
        - asset: assets/fonts/DMSans-Regular.ttf
        - asset: assets/fonts/DMSans-Medium.ttf
          weight: 500
        - asset: assets/fonts/DMSans-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/DMSans-Bold.ttf
          weight: 700
    - family: Fraunces
      fonts:
        - asset: assets/fonts/Fraunces72pt-Regular.ttf
        - asset: assets/fonts/Fraunces72pt-SemiBold.ttf
          weight: 600
```

> `pubspec.yaml` değişir ama **paket eklenmez**; `pubspec.lock` değişmemeli. Değiştiyse yanlışlıkla `pub upgrade` yapılmıştır, geri al.

### 4.3 Yazı ölçeği: `TextTheme` (YT1)

`ThemeData(fontFamily: 'DMSans', ...)`; serif stiller ayrıca `fontFamily: 'Fraunces'` alır. Flutter'da `height` çarpandır (satır yüksekliği ÷ punto).

| Rol | Kullanım | Aile | Punto | Kalınlık | `height` | Renk | Not |
|---|---|---|---|---|---|---|---|
| `displayLarge` | Halkadaki "24", tekme sayısı | Fraunces | 84 | 400 | 1.0 | `deep` | `letterSpacing: -3`, tabular |
| `displayMedium` | Büyük değer girişi (112 / 74) | Fraunces | 48 | 400 | 1.08 | `deep` | tabular |
| `displaySmall` | Görünür başlık ("24. hafta", sayaç "17") | Fraunces | 40 | 400 | 1.1 | `deep` | `letterSpacing: -0.8` |
| `headlineMedium` | Ekran başlığı (h1: "Günaydın, Ayşe", "Takip") | Fraunces | 30 | 400 | 1.2 | `deep` | `letterSpacing: -0.45` |
| `headlineSmall` | Kart başlığı (h2) | Fraunces | 22 | 400 | 1.27 | `deep` | `letterSpacing: -0.2` |
| `titleLarge` | AppBar başlığı, bölüm başlığı (h3) | DMSans | 17 | 600 | 1.41 | `deep` | |
| `titleMedium` | Liste satırı başlığı | DMSans | 15 | 600 | 1.33 | `deep` | |
| `titleSmall` | Küçük kart başlığı | DMSans | 14 | 600 | 1.43 | `deep` | |
| `bodyLarge` | Uzun okuma metni | DMSans | 16 | 400 | 1.5 | `ink` | |
| `bodyMedium` | **Varsayılan `Text`** | DMSans | 16 | 400 | 1.5 | `ink` | `Text` stil verilmezse bunu kullanır; 16 kalmalı |
| `bodySmall` | Yardımcı metin, uyarı notu | DMSans | 13 | 400 | 1.38 | `muted` | |
| `labelLarge` | Buton metni | DMSans | 16 | 600 | 1.25 | — | |
| `labelMedium` | Etiket (eyebrow) | DMSans | 12 | 600 | 1.33 | `muted` | `letterSpacing: 0.96`; metin `trUpper` ile büyük harfe (§5.3) |
| `labelSmall` | Rozet, sekme etiketi | DMSans | 12 | 500 | 1.33 | `muted` | |

> `test/widget/theme_test.dart` `headlineMedium` için `AppColors.deep`, gövde için `AppColors.ink` bekliyor. Tablo bunu korur.

### 4.4 Biçim ve boşluk

| Öğe | Değer |
|---|---|
| Kart köşesi | **24** (eski 20). Alt sayfa üst köşesi 28, diyalog 28 |
| Giriş alanı köşesi | 14 |
| Buton köşesi | **16**, yükseklik **52** (küçük buton 40, köşe 12) |
| Çip | tam yuvarlak (`StadiumBorder`), yükseklik 36; büyük çip 44, köşe 14 |
| Liste satırı | en az 64 yükseklik, iç boşluk 16 yatay, 12 dikey; satırlar arası `stone` ayırıcı |
| Ikon kutusu (tile) | 40×40, köşe 12, ikon 20; büyük 48×48, köşe 14, ikon 24 |
| Ekran kenarı | 20 |
| Boşluk ölçeği | 4, 8, 12, 16, 20, 24, 28, 32 |
| Bölüm başlığı üstü | 28, altı 12 |
| Gölge | **yok.** Ayrım `stone` kenarlıkla. FAB `elevation: 1` |
| Kenarlık | Beyaz kart 1 px `stone`; pastel kartlarda kenarlık **yok** |
| İkon | Material **outlined** ikonlar (`Icons.*_outlined`), `ink` ya da `primary`. Seçili sekmede de outlined (dolgulu değil) |
| Dokunma alanı | en az 48×48 |

### 4.5 Bileşen sözlüğü (tasarım → Flutter)

| Tasarımdaki | Flutter | Dosya | Görev |
|---|---|---|---|
| Kart (beyaz / ten / gök / bal / çam açığı / kum / koyu) | `AppCard(tone: AppCardTone.x)` | `core/widgets/app_card.dart` | YT2.1 |
| Ana / ikincil / tonal / tehlikeli / metin buton | `AppButton(variant: …)` | `app_button.dart` | YT2.1 |
| Bilgi notu (gök), uyarı (ten), not (bal), çizgili | `InfoBanner(tone: …)` | `info_banner.dart` | YT2.1 |
| İkon kutusu (tile) | `IconBadge(tone: …, size: …)` | `icon_badge.dart` | YT2.1 |
| Bölüm başlığı + sağda bağlantı | `SectionHeader(title, actionLabel, onAction)` | `section_header.dart` | YT2.1 |
| Etiket (BÜYÜK HARF, aralıklı) | `Eyebrow('Pazar, 29 Kasım')` + `trUpper()` | (yeni) `eyebrow.dart` | YT2.1 |
| Sorumluluk notu (ikon + küçük metin) | `DisclaimerText(text)` | (yeni) `disclaimer_text.dart` | YT2.1 |
| Sabit alt buton çubuğu | `BottomActionBar(child)` | (yeni) `bottom_action_bar.dart` | YT2.1 |
| Boş durum (çizim + başlık + buton) | `EmptyState` (genişlet) | `empty_state.dart` | YT2.1 |
| Hata durumu | `ErrorState` | `error_state.dart` | YT2.1 |
| İskelet (yükleniyor) | `AsyncValueView` içindeki `_Loading` → iskelet | `async_value_view.dart` | YT2.1 |
| Bölümlü kontrol (Ölçümler / Belirtiler) | `AppSegmented<T>` | (yeni) `app_segmented.dart` | YT2.1 |
| Değer + birim (64,2 kg) | `ValueText(value, unit)` | (yeni) `value_text.dart` | YT2.2 |
| Şiddet çubukları (5 basamak) | `SeverityBars(level)` | (yeni) `severity_bars.dart` | YT2.2 |
| Tarih kutusu (ARA / 3 / Per) | `DateBox(date)` | (yeni) `date_box.dart` | YT2.2 |
| Adım çubuğu (Hesap / Rıza / Gebelik) | `StepProgress(step, labels)` | (yeni) `step_progress.dart` | YT2.2 |
| 40 çentikli halka | `WeekRing(week, size)` (`CustomPainter`) | (yeni) `week_ring.dart` | YT2.2 |
| Büyük yuvarlak düğme | `BigCircleButton` | (yeni) `big_circle_button.dart` | YT2.2 |
| Durum rozeti (Planlandı / Tamamlandı / İptal) | `appointment_status_badge.dart` (yeniden çiz) | appointments | YT8 |
| Çip | `ChoiceChip` / `FilterChip` (tema ile) | — | YT1 |
| Onay kutusu, anahtar, radyo | Material (tema ile) | — | YT1 |

---

## 5. Tuzaklar: bilinen hatalar ve önlemleri

Her madde gerçek bir hata kaynağıdır. Görevine uyanları uygula.

### 5.1 Ortam ve süreç

1. **Doğru dal:** Her görevden önce `git switch main && git pull && git switch -c <plandaki dal>`. Başka bir YT dalının üstüne dal açma.
2. **CI ödeme sorunu:** `gh pr checks` 2–3 saniyede kırmızıysa ve açıklama "recent account payments have failed" diyorsa CLAUDE.md kural 1 istisnası geçerli: yerelde `dart format lib test`, `flutter analyze`, `flutter test -j 12` yeşilse ve PR `MERGEABLE` ise CI'sız squash ile birleştir. Sonucu PR açıklamasına ve günlüğe yaz.
3. **`flutter analyze` bilgi (info) düzeyinde de başarısız olur.** Kullanımdan kalkmış API kullanma:
   - `Color.withOpacity(x)` → **`color.withValues(alpha: x)`**
   - `MaterialStateProperty` → **`WidgetStateProperty`**, `MaterialState` → `WidgetState`
   - `ButtonBar` → `OverflowBar`
   - `textScaleFactor` → `MediaQuery.textScalerOf(context)`
   - `Color.value` / `.red` / `.green` → `.toARGB32()` / `.r`
4. **`Color(0x...)` yalnızca `lib/app/theme.dart`'ta.** Başka dosyada `Colors.white`, `Colors.black`, `Colors.grey` da yasak (`Colors.transparent` serbest). Yarı saydamlık için `AppColors.deep.withValues(alpha: 0.1)` gibi tema rengi kullan.
5. **Her görevin sonunda** `/verify`. Tasarım yasakları kapısı (11) `Gradient(`, `BackdropFilter`, `fromSeed`, `Colors.purple` vb. arar. Bilinçli bir istisna yok.
6. **Plan dosyasını görev PR'ında değiştirme** (yalnızca birleşmiş görevlerin `[x]` işareti; `/durum` §8). Günlük, işi yapanın `docs/planlar/<kişi>/gunluk.md` dosyasına; devralındıysa `(devralındı → <ad>, tarih)`.
7. **ATDD:** Görsel görevlerde de `/durum` ATDD adımı çalışır. ATDD dosyası `docs/planlar/yeni-tasarim/atdd/<ID>.md`. Kabul ölçütleri bu planın ilgili maddesinden alınır; davranış sözleşmesi tablosu "yükleniyor / boş / hata / veri" ve "yazı ölçeği 1.3" satırlarını içerir.

### 5.2 Tema

1. **`scaffoldBackgroundColor: AppColors.canvas`** (beyaz değil). Kartlar beyaz kalır; ayrım kenarlıkla.
2. **`surfaceTint: Colors.transparent`** kalır; yoksa Material 3 yükseltilmiş yüzeylere renk bindirir.
3. **`NavigationBarThemeData`:** `backgroundColor: white`, `indicatorColor: seafoam`, `elevation: 0`, `height: 72`, `labelTextStyle` → seçili `primary` w600 12, seçilmemiş `muted` w500 12; `iconTheme` → seçili `primary`, seçilmemiş `muted`. Üst kenarlık için `AppShell`'de `NavigationBar`'ı `DecoratedBox(border: Border(top: BorderSide(color: AppColors.stone)))` ile sar.
4. **`inputDecorationTheme`:** `filled: true`, `fillColor: mist`; kenarsız; odakta `primary` 1.5 px ve **dolgu beyaza döner**. Bunu `fillColor: WidgetStateColor.resolveWith((s) => s.contains(WidgetState.focused) ? AppColors.white : AppColors.mist)` ile yap. Hata: `error` 1.5 px, dolgu beyaz. `contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 18)`. Etiket alanın **üstünde** (yüzen etiket yok): `AppTextField` içinde `labelText` yerine ayrı bir `Text` (titleSmall, `deep`) + 8 boşluk + `TextFormField(hintText: …)`. Bu bir YT2.1 işidir; testler `find.text('<etiket>')` ile etiketi bulmaya devam eder.
5. **Buton temaları:** `FilledButton` (ana): `primary` zemin, beyaz metin, 52 yükseklik, köşe 16, `labelLarge`. `OutlinedButton` (ikincil): beyaz zemin, `deep` metin, `pebble` 1 px kenarlık. Tonal: `FilledButton.tonal` (`secondaryContainer` = `seafoam`, metin `primaryDark`). Tehlikeli: `OutlinedButton`, metin `error`, kenarlık `pebble`. Metin buton: `primary`, w600.
6. **`chipTheme`:** `shape: StadiumBorder(side: BorderSide(color: pebble))`, `backgroundColor: white`, `selectedColor: seafoam`, seçili kenarlık `primary`, seçili metin `primaryDark` w600, `checkmarkColor: primaryDark`, `showCheckmark: true`, `labelPadding` 14 yatay, `side` seçimle değişir (`WidgetStateBorderSide`).
7. **`checkboxTheme`:** köşe 8, kenarlık `pebble` 1.75, seçili dolgu `primary`, tik beyaz. **`switchTheme`:** açık iz `primary`, başparmak beyaz; kapalı iz `pebble`, başparmak beyaz, `trackOutlineColor` saydam. **`radioTheme`:** `primary`.
8. **`dialogTheme`:** zemin `white` (eski `paper` değil), köşe 28, `titleTextStyle` headlineSmall. **`bottomSheetTheme`:** zemin `white`, üst köşeler 28, `showDragHandle: true`, `dragHandleColor: pebble`, `modalBarrierColor: AppColors.deep.withValues(alpha: 0.45)`.
9. **`snackBarTheme`:** zemin `deep`, metin beyaz, `floating`, köşe 16, eylem rengi `seafoam`.
10. **`floatingActionButtonTheme`:** zemin `primary`, ikon/metin beyaz, köşe 18, `elevation: 1`, `extendedTextStyle` w600 15.
11. **`appBarTheme`:** zemin `canvas`, `scrolledUnderElevation: 0`, `surfaceTintColor: transparent`, `centerTitle: true`, başlık `titleLarge`, ikon `deep`. Sekme kök ekranlarında (Ana sayfa, Takip, Araçlar, Randevular, Profil) AppBar yerine gövdede `Eyebrow` + `headlineMedium` başlık (PNG 08, 13, 17, 20, 29).
12. **`cardTheme`:** `elevation: 0`, `color: white`, köşe 24, kenarlık `stone`, `margin: EdgeInsets.zero`.
13. **`dividerTheme`:** `stone`, kalınlık 1, boşluk 1.
14. **`progressIndicatorTheme`:** `color: primary`, `linearTrackColor: stone`, `linearMinHeight: 8`. Pastel kartta iz `AppColors.deep.withValues(alpha: 0.12)`.
15. **`listTileTheme`:** `minVerticalPadding: 12`, `contentPadding: EdgeInsets.symmetric(horizontal: 16)`, başlık titleMedium, alt başlık bodySmall.

### 5.3 Yazı

1. **Türkçe büyük harf:** Dart'ta `'i'.toUpperCase()` **`I`** verir, `İ` değil. Etiketler (`Eyebrow`) büyük harfle gösteriliyor. `toUpperCase()` kullanma; `trUpper()` yaz:
   ```dart
   /// Türkçe kurallarıyla büyük harf: i→İ, ı→I.
   String trUpper(String s) =>
       s.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();
   ```
   Birim testi: `trUpper('pazar, 29 kasım') == 'PAZAR, 29 KASIM'`, `trUpper('bilgi') == 'BİLGİ'`, `trUpper('ışık') == 'IŞIK'`.
   **Testler büyük harfli metni arar.** `Eyebrow`'a çevrilen bir metni test `find.text('Bugün')` ile arıyorsa test kırılır. Ya testi `find.text('BUGÜN')` yap ya da `Eyebrow`'u `Semantics(label: orijinal)` ile sar ve testte `find.bySemanticsLabel`. Önerilen: test güncelle, günlüğe yaz.
2. **Rakamlar hizalı (tabular):** Değerlerde, saatlerde, sayaçlarda `fontFeatures: const [FontFeature.tabularFigures()]` (`dart:ui`). `ValueText` bunu içinde yapar.
3. **Ondalık virgül:** Kilo `64,2`. Mevcut biçimleyiciler (`measurement_format.dart`, `NumberFormat(..., 'tr_TR')`) zaten virgül kullanıyor; yeniden yazma, onları çağır.
4. **Yazı ölçeği 1.3 ve 360×640:** Büyük dekoratif sayılar (84 ve 128 punto) 1.3'te taşar. **Yalnızca bu sayılarda** ölçeği sınırla: `MediaQuery.withClampedTextScaling(maxScaleFactor: 1.15, child: …)`. Gövde metninde sınırlama yapma. Mevcut taşma testleri (`fix/g3-kucuk-ekran-tasmasi` kökenli) yeşil kalmalı.
5. **Başlık kalınlığı:** Fraunces için `w500` yazma (dosya yok; Flutter en yakını seçer, cihaza göre değişir). `w400` ya da `w600`.

### 5.4 Gezinme (YT3)

1. **Sekme sırası:** Ana sayfa (0), Takip (1), **Araçlar (2)**, Randevular (3), Profil (4). Randevular'ın ve Profil'in **indeksi değişir.** `git grep -n "goBranch\|currentIndex\|selectedIndex"` ile sayısal indeks kullanan her yeri bul ve düzelt.
2. **Etiketler küçük ekranda gizleniyor:** `app_shell.dart`'ta `MediaQuery.sizeOf(context).width < 380` olunca etiketler gizleniyor. Neredeyse bütün Android telefonlar 360–412 dp; yani bugün çoğu telefonda etiket görünmüyor. Yeni kural: etiketler **her zaman görünür**; yalnızca yazı ölçeği > 1.3 ise `onlyShowSelected`. Beş etiket 360 dp'ye 12 puntoyla sığar ("Randevular" en uzunu).
3. **Araçlar rotaları taşınır:** `/ana-sayfa/araclar/...` → `/araclar/...`. `git grep -n "ana-sayfa/araclar"` (lib, test, integration_test, docs) sonucu boş olmalı. Taşınan alt rotalar: `kasilma`, `tekme`, `nefes`, `yakin`, `dogum-plani`, `su`, `rutin`, `isimler`.
4. **Tehlike işaretleri ve rapor `/ana-sayfa` altında kalır.** Araçlar sekmesinden bunlara `context.go(...)` ile gidilince sekme Ana sayfa'ya geçer. Bu kabul edilen davranıştır; değiştirme.
5. **`lib/app/redirect.dart`:** Oturum ve rıza yönlendirmesinde korunan yol listesi ya da önek denetimi varsa `/araclar`'ı ekle. `git grep -n "'/takip'" lib/app` ile listeyi bul. Unutulursa oturumsuz kullanıcı `/araclar`'a girebilir (güvenlik hatası). R testi ekle: oturumsuz `/araclar` → `/giris`.
6. **Derin bağlantılar ve bildirim dokunuşları** (`reminder_scheduler.dart` payload'ı `/randevular/<id>`) değişmez; kontrol et.
7. **Entegrasyon testi:** `integration_test/app_flow_test.dart` sekmeleri metinle buluyor olabilir; çalıştıramıyorsan (emülatör yok) en azından metin ve rota araması yap, PR'da belirt.

### 5.5 Bileşenler ve ekranlar

1. **View saf kalır:** Yeni bileşenler parametre alır; içinde `ref.watch`, `DateTime.now()`, Supabase yok. Zaman gerekiyorsa (selamlama, "4 gün sonra") screen `clockProvider`'dan alıp view'a `now` olarak verir.
2. **Selamlama:** `greetingFor(DateTime now)`: 05:00–11:59 "Günaydın", 12:00–17:59 "İyi günler", 18:00–04:59 "İyi akşamlar". Saf fonksiyon, birim testli (sınırlar: 04:59, 05:00, 11:59, 12:00, 17:59, 18:00). Bugünkü "Merhaba, <ad>" metnini arayan testler güncellenir.
3. **`WeekRing` boyama kuralı:** 40 çentik, 9°'lik adım, ilk çentik saat 12 yönünde, saat yönünde. `weeks` = tamamlanan hafta (`GestationalAge.weeks`). İndeks `i < weeks - 1` → `primary` (geçmiş); `i == weeks - 1` → `clay`, 8 px daha uzun ve 4 px kalın (bu hafta); diğerleri `deep.withValues(alpha: 0.16)`. `weeks == 0` → hepsi silik. `weeks > 40` → 40'ın hepsi `primary`. Çentik uzunluğu 14, kalınlık 3, `StrokeCap.round`. `shouldRepaint` yalnızca `week` değişince true. Erişilebilirlik: `Semantics(label: '40 haftanın $weeks. haftası')`. Ortadaki sayı ayrı bir `Text` (Stack), boyamanın içinde değil.
4. **Grafik (`weight_chart.dart`, `fl_chart 1.2.0`):** Paket sürümü sabit; yükseltme. Çizgi `primary` 2.2 px, noktalar beyaz dolgu + `primary` kenar, son nokta dolu ve koyu etiketli; alan dolgusu `primary.withValues(alpha: 0.07)` (**degrade değil**, düz renk: `BarAreaData(show: true, color: …)`; `gradient:` parametresini kullanma). Izgara `stone` 1 px, eksen yazıları `muted` 10. Hedef çizgisi, "normal aralık" bandı yok.
5. **Liste satırlarında değer sağda:** `ValueText` (17 punto w600 `deep` + birim 12 `muted`). Satırda renkli bir şey yok; ikon kutusu `seafoam` zemin + `primaryDark` ikon.
6. **FAB son satırı örtmesin:** FAB'lı listelerde `ListView` alt boşluğu ≥ 96.
7. **Alt buton çubuğu (`BottomActionBar`):** Form ekranlarında ana buton `Scaffold.bottomNavigationBar` yerine `bottomSheet` değil, **`Scaffold` gövdesinde `Column` → `Expanded(scroll)` + `BottomActionBar`**. Klavye açılınca `resizeToAvoidBottomInset: true` (varsayılan) ile buton klavyenin üstüne çıkar. Çubuk: `canvas` zemin, üstte `stone` kenarlık, 20 yatay, 12 üst, 8 + `MediaQuery.paddingOf(context).bottom` alt boşluk.
8. **Kaydırmalı ekranlarda `SafeArea`.** Tam ekran koyu ekranlarda (açılış, nefes, uyarı anı) durum çubuğu ikonları açık renk: `AnnotatedRegion<SystemUiOverlayStyle>(value: SystemUiOverlayStyle.light, …)`.
9. **Kil kullanımı sınırlıdır:** Kil yalnızca §4.1'deki "şimdi/bugün" yerlerinde. Bir şeyi "öne çıkarmak" için kil kullanma; öne çıkarmak için konum, boyut ve zemin kullanılır.
10. **Renk tek başına anlam taşımaz:** Her durum rozeti ikon + kelime içerir. Takvimde randevu noktası, "Randevu" açıklamasıyla (legend) birlikte gösterilir.
11. **Pastel kart üstündeki küçük metin `muted`** (pastellerde ≥ 4.6:1). PNG'lerde görülen kahverengi tonlar (`#6B5448`, `#7A5747`, `#2C4B54`) HTML'e özel ince ayardır; **Flutter'da yeni renk ekleme**, `muted` kullan.
12. **Emoji ikon kullanma.** Doğum planındaki "✓" yalnızca PDF metninde kullanılabilir (Noto Sans'ta var).
13. **Mevcut `IconBadge`, `AppCard(color:)` çağrıları kırılmamalı.** Yeni parametreleri isteğe bağlı ekle; eski `color:` parametresi çalışmaya devam etsin (YT11'de temizlenir).

### 5.6 Yerel veri (araçlar)

1. Araç verisi `LocalStore` (`lib/core/storage/local_store.dart`) ile **cihazda** tutulur; anahtarlar `userKey(userId, ad)`. JSON şemasına alan eklerken (`relation` gibi) **eski kayıt alansız da okunmalı** (`map['relation'] as String?`). Birim testi: eski JSON → model.
2. Hiçbir araç verisi Supabase'e gitmez, loglanmaz.

### 5.7 Bildirimler (YT10)

1. Mevcut altyapı: `flutter_local_notifications 22.3.2`, `timezone`, `flutter_timezone`, `ReminderScheduler` (randevu kanalı `appointments`). Yeni kanal: `daily_reminders`, ad "Günlük hatırlatmalar".
2. **Kimlik çakışması:** Randevu bildirim kimlikleri hangi aralıktaysa (scheduler'ı oku) günlük hatırlatmalar ayrı bir aralık kullanır (ör. 900000–900099). Aynı kimlik randevu hatırlatmasını siler.
3. **Tekrarlayan bildirim:** `zonedSchedule(..., matchDateTimeComponents: DateTimeComponents.time)`. Su için her saat aralığı ayrı bir günlük bildirimdir (09, 11, 13, … 21). Sessiz saatlerdeki zamanlar hiç kurulmaz.
4. **Metin nötr** (§6.5): başlık `Yanıbaşı`; gövde "Su içme hatırlatman" / "Günlük hatırlatman var". "Vitamin", "gebelik" gibi kelimeler kilit ekranında görünmez. PNG 35'teki metinler yalnızca görünüm örneğidir.
5. Android 13+ bildirim izni ve kesin alarm izni mevcut akışla istenir; yeni izin ekleme.
6. Bildirimdeki eylem düğmeleri ("İçtim") **kapsam dışı**; dokunmak uygulamayı ilgili ekranda açar.

### 5.8 Çakışma kuralı (paralel çalışma)

- YT4–YT9 aynı anda yapılabilir. Her görev **yalnızca** kendi ekran dosyalarına ve kendi testlerine dokunur.
- `core/widgets/` YT2'den sonra **değiştirilmez**; bir görev ortak bileşende eksik görürse yeni dosya ekleyebilir (`core/widgets/<yeni>.dart`) ya da ekran içinde özel widget yazar. Var olan ortak bileşende değişiklik gerekiyorsa ayrı, küçük bir PR açılır (`YT2.F<n>`) ve önce o birleşir.
- `lib/app/router.dart` yalnızca YT3, YT12 ve YT-S'de değişir.
- `lib/app/theme.dart` yalnızca YT1'de değişir (düzeltme: `YT1.F<n>`).

### 5.9 Görev sonu kontrol listesi

- [ ] Görevdeki her ekranın PNG'si ile uygulama ekran görüntüsü **yan yana** karşılaştırıldı. Görüntü: emülatörde `flutter run --dart-define-from-file=.env.local.json`, sonra `adb exec-out screencap -p > /tmp/<ekran>.png` ve `Read`. Emülatör yoksa widget testinde ekranı `360×800`'de kur ve yapı denetimiyle yetin; PR'da "görsel karşılaştırma yapılamadı" yaz.
- [ ] 360×640 ve yazı ölçeği 1.3'te taşma yok (`tester.view.physicalSize`, `MediaQuery(textScaler: TextScaler.linear(1.3))`).
- [ ] Yükleniyor / boş / hata / veri durumlarının dördü de yeni görünümde.
- [ ] Sağlık değeri renklendirilmedi; eşik/yorum metni eklenmedi.
- [ ] `git grep -n "Color(0x" -- lib ':!lib/app/theme.dart'` boş; `git grep -nE "withOpacity|MaterialState[^a-zA-Z]" -- lib` boş.
- [ ] Mevcut metinler ve `Key`'ler korundu; değişen test varsa nedeni PR açıklamasında.
- [ ] `dart format lib test`, `flutter analyze`, `flutter test -j 12` yeşil; `/verify` PASS.

---

## 6. Görevler

Biçim `/durum` ile uyumludur: `- [ ] **<ID> — <başlık>**`. **Süre** bir Claude Code oturumunun yaklaşık süresidir. Ekran PNG'leri `docs/ui/yeni-tasarim/ekranlar/` altındadır.

### Temel (sıralı)

- [x] **YT0 — Önkoşul: #206 birleşmesi ve kapsam notu**
  - **Dal:** yok (elle) · **Bağımlı:** M7.9, M7.10 · **Süre:** 15 dk (Meyrem)
  - **Adımlar:** §2.1'deki (a)/(b) kararını ver ve #206'yı birleştir. Kararı `docs/planlar/meyrem/gunluk.md`'ye "Karar notu" olarak yaz.
  - **Kabul ölçütleri:** [ ] `git log origin/main --grep "M7.11:"` sonuç veriyor · [ ] karar notu yazılı

- [x] **YT1 — Tema temeli: renk, yazı tipi, bileşen temaları, kurallar belgesi**
  - **Dal:** `feature/yt1-tema` · **Bağımlı:** M7.11 · **Süre:** 1 oturum (2–3 saat)
  - **Ekranlar:** `index.html` → 00 Tasarım sistemi; kontrol için 08, 13, 19
  - **Dosyalar:** `lib/app/theme.dart`, `pubspec.yaml` (yalnızca `fonts:`), `assets/fonts/*` (yeni 6 TTF + 2 lisans), `docs/ui/tasarim-kurallari.md`, `.claude/rules/tasarim.md`, `test/widget/theme_test.dart`, `lib/showcase/gorunum_galerisi.dart` (yalnızca renk/yazı örnekleri derlenecek kadar)
  - **Adımlar:**
    1. §4.2: fontları indir, boyutlarını kontrol et, `pubspec.yaml`'a ekle. `flutter pub get` sonrası `pubspec.lock` **değişmemeli**.
    2. §4.1: `AppColors`'u yeni değerlerle yaz; `rose` → `clay` (`git grep -n "AppColors.rose"` → tek kullanım, düzelt). `ColorScheme`'i tablodaki gibi kur.
    3. §4.3: `TextTheme`'i kur. `ThemeData(fontFamily: 'DMSans', scaffoldBackgroundColor: AppColors.canvas, …)`.
    4. §5.2'deki 15 bileşen temasını yaz.
    5. `docs/ui/tasarim-kurallari.md`'yi yeni palete göre **baştan** yaz. Yapı korunur: §1 Palet (yeni tablo ve kontrastlar §4.1'den), §2 ColorScheme, §3 Biçim (§4.4), §4 Yasaklar (aynı, artı "kil yalnızca şimdi/bugün"), §5 Ekran örnekleri (yeni tasarıma bağlantı), §6 Kontrol (aynı grep'ler). Belgenin başındaki "Durum" satırına "2026-11-29: yeni tasarım v1.3 (karar: Meyrem)" ekle. Belge sahibi Büşra Yaşar'a PR'da haber ver.
    6. `.claude/rules/tasarim.md`'yi yeni palet ve biçimle yeniden yaz (aynı uzunlukta, aynı başlıklar; yasaklar aynen).
    7. `theme_test.dart`: mevcut beklentiler (`deep`, `ink`) geçmeli. Yeni test ekle: `scaffoldBackgroundColor == AppColors.canvas`, `colorScheme.secondaryContainer == AppColors.seafoam`, `textTheme.headlineMedium!.fontFamily == 'Fraunces'`, `textTheme.bodyMedium!.fontFamily == 'DMSans'` ve `bodyMedium.fontSize == 16`.
    8. Türkçe glif testi: `Text('ĞÜŞİÖÇ ğüşıöç', style: headlineMedium)` ve `bodyMedium` ile `pumpWidget`; `tester.takeException()` null. (Widget testleri gerçek fontu yüklemez; bu test çökme denetimidir. Asıl denetim emülatörde göz ile: PR'a ekran görüntüsü.)
    9. Bütün testleri çalıştır. Renk değişince kırılan test **olmamalı** (adlar aynı); kırılan varsa nedenini incele, testi değil kodu şüphelen.
  - **Kabul ölçütleri:** [ ] uygulama açılınca zemin kâğıt, butonlar çam, başlıklar Fraunces (emülatör ekran görüntüsü PR'da) · [ ] `pubspec.lock` değişmedi · [ ] `tasarim-kurallari.md` ve `.claude/rules/tasarim.md` yeni paleti anlatıyor · [ ] `flutter test` yeşil · [ ] `/verify` PASS
  - **Tuzaklar:** §5.1-3 (kullanımdan kalkmış API), §5.2 (hepsi), §5.3-5 (w500)

- [x] **YT2.1 — Temel ortak bileşenler**
  - **Dal:** `feature/yt2-bilesenler-1` · **Bağımlı:** YT1 · **Süre:** 1 oturum
  - **Ekranlar:** 08, 11, 13, 19, 26, 27, 28 ve `index.html` → Bileşenler panosu
  - **Dosyalar:** `core/widgets/app_card.dart`, `app_button.dart`, `info_banner.dart`, `icon_badge.dart`, `section_header.dart`, `app_text_field.dart`, `empty_state.dart`, `error_state.dart`, `async_value_view.dart`; yeni: `eyebrow.dart` (+ `trUpper`), `disclaimer_text.dart`, `bottom_action_bar.dart`, `app_segmented.dart`; `test/widget/core/widgets/*`, `test/unit/core/tr_upper_test.dart`, `lib/showcase/gorunum_galerisi.dart`
  - **Adımlar ve sözleşme:**
    - `AppCard`: `enum AppCardTone { plain, peach, sky, honey, mint, sand, dark }`. `plain` = beyaz + `stone` kenarlık; diğerleri kenarlıksız: `peach`, `aqua`, `butter`, `seafoam`, `paper`, `deep`. `dark`'ta içerik metni beyaz (`DefaultTextStyle` ve `IconTheme` ile). Köşe 24, iç boşluk varsayılan 20. Eski `color:` parametresi kalır (verilirse `tone`'u ezer).
    - `AppButton`: `enum AppButtonVariant { primary, secondary, text, tonal, danger }`; yeni değerler sona eklenir. `icon` parametresi (isteğe bağlı, metnin solunda, 20). `size: AppButtonSize.regular|small`. Yükleniyor durumu varsa korunur.
    - `InfoBanner`: `enum InfoBannerTone { info, warning, note, outline }`: `aqua`, `peach`, `butter`, saydam + `stone` kenarlık. Köşe 16, iç boşluk 14×16, ikon 20 `deep`, metin 14/20 `ink`.
    - `IconBadge`: `tone` (`mint` varsayılan: `seafoam` zemin + `primaryDark` ikon; `peach`, `sky`, `honey`, `sand`, `dark`) ve `large: bool`. Eski `color:` çalışır.
    - `SectionHeader`: başlık `titleLarge`; isteğe bağlı `actionLabel` + `onAction` (sağda metin buton, 13 punto). Üst 28, alt 12 boşluğu **içermez** (çağıran verir).
    - `Eyebrow(text)`: `labelMedium`, `trUpper(text)`. `Semantics(label: text)` ile sarılır.
    - `DisclaimerText(text, {icon = Icons.info_outline})`: ikon 15 `muted` + `bodySmall` (12/17). Bütün `Disclaimers.*` gösterimleri buna geçer (ekran görevlerinde).
    - `BottomActionBar(child)`: §5.5-7.
    - `AppSegmented<T>(segments, selected, onChanged)`: `paper` zemin, köşe 14, iç boşluk 4; seçili parça beyaz + `stone` 1 px kenarlık, metin `deep` w600 14; diğerleri `muted`. Her parça en az 48 yükseklik (görsel 40 + dokunma alanı). İsteğe bağlı sayaç ("Senin için 9/14"). `Semantics(selected: …)`.
    - `AppTextField`: etiket alanın üstünde (§5.2-4). `labelText` kaldırılır; testler `find.text('<etiket>')` ile bulmaya devam eder. `find.widgetWithText(TextFormField, '<etiket>')` kullanan test varsa kırılır, `find.byKey` ya da `find.ancestor` ile güncelle.
    - `EmptyState`: isteğe bağlı `title`, `actionLabel`/`onAction`, `illustration` (varsayılan: gök daire içinde 48'lik outlined ikon). Mevcut `message` + `icon` çağrıları çalışır.
    - `ErrorState`: beyaz kart içinde `paper` ikon kutusu (`Icons.cloud_off_outlined`), başlık "Kayıtlar yüklenemedi" **yerine mevcut `message`**, "Yeniden dene" ikincil küçük buton (mevcut etiket neyse o).
    - `AsyncValueView` `_Loading`: dönen çark yerine iskelet: 3 adet `paper` renkli yuvarlatılmış kutu (yükseklik 16/28/110), opaklık 1.0 ↔ 0.55 arası 1,6 sn `AnimationController` (degrade/shimmer **yok**). `MediaQuery.disableAnimationsOf(context)` true ise animasyon yok. Bu widget'ı bulan testler (`find.byType(CircularProgressIndicator)`) varsa güncelle.
    - Galeri (`gorunum_galerisi.dart`): her yeni bileşenin her tonu bir örnekle.
  - **Kabul ölçütleri:** [ ] her bileşenin widget testi (ton → renk, ikonlu buton, segment seçimi, trUpper) · [ ] eski çağrılar derleniyor, mevcut testler yeşil · [ ] galeri testleri yeşil · [ ] `/verify` PASS
  - **Tuzaklar:** §5.3-1 (testte büyük harf), §5.5-13 (geri uyumluluk)

- [x] **YT2.2 — Özel bileşenler: halka, değer, şiddet, tarih kutusu, adımlar, büyük düğme**
  - **Dal:** `feature/yt2-bilesenler-2` · **Bağımlı:** YT2.1 · **Süre:** 1 oturum
  - **Ekranlar:** 03 (adımlar), 08 (halka), 13 (değer), 15–16 (şiddet), 17 (tarih kutusu), 30–31 (büyük düğme)
  - **Dosyalar (yeni):** `core/widgets/week_ring.dart`, `value_text.dart`, `severity_bars.dart`, `date_box.dart`, `step_progress.dart`, `big_circle_button.dart` + testleri + galeri
  - **Sözleşme:**
    - `WeekRing(weeks, size = 228)`: §5.5-3. `child` parametresi ortada (Stack).
    - `ValueText(value, unit, {large = false})`: değer 17 (large: Fraunces 32) w600 `deep` tabular + 2 boşluk + birim 12 `muted`. Metni hazırlama işi çağıranın (`measurement_format.dart`).
    - `SeverityBars(level, {onDark = false})`: 5 çubuk, genişlik 5, yükseklik 6/9/12/15/18, aralık 3, köşe 2. `i < level` → `deep` (onDark: beyaz), diğer → `pebble` (onDark: beyaz %30). `Semantics(label: severityLabel(level))`. **Renk ölçeği yok.**
    - `DateBox(date, {dim = false, compact = false})`: 56 genişlik, köşe 16, beyaz + `stone` kenarlık; ay kısaltması 11 w700 `clay` (dim: `muted`) **trUpper ile** ("ARA"), gün Fraunces 26 tabular, gün adı 11 `muted` ("Per"). Ay ve gün kısaltmaları `DateFormat('MMM', 'tr_TR')` ve `DateFormat('E', 'tr_TR')` ile; Türkçe kısaltmalar 3 harften uzun olabilir ("Ağu", "Pzt"). Tasarımdaki "Per" için `E` biçimi "Per" verir; doğrula.
    - `StepProgress(current, labels)`: 3 eşit çubuk (4 yükseklik, köşe 2, aralık 6), `<= current` → `primary`, diğer `stone`; altında etiketler, geçerli olan `primary` w600.
    - `BigCircleButton(label, {sublabel, timeText, running = false, size = 188, onPressed})`: daire `primary` (running: `deep`), dışında 12 px boşlukla 1.5 px halka (`stone`; running: `clay` ve 1,6 sn'lik ölçek + opaklık nabzı, `disableAnimations` ise sabit). Basınca 0.94 ölçek. `Semantics(button: true, label: …)`. Dokunma alanı dairenin tamamı.
  - **Kabul ölçütleri:** [ ] `WeekRing` için `CustomPainter` birim testi: 0, 1, 24, 40, 45 haftada doğru renk listesi (boyama mantığını `List<Color> tickColors(int weeks)` gibi saf bir fonksiyona ayır ve onu test et) · [ ] diğer bileşenlerin widget testleri · [ ] galeri güncel · [ ] `/verify` PASS

- [x] **YT3 — Beşinci sekme: Araçlar**
  - **Dal:** `feature/yt3-araclar-sekmesi` · **Bağımlı:** YT2.2 · **Süre:** 1 oturum
  - **Ekranlar:** 08 (sekme çubuğu), 29
  - **Dosyalar:** `lib/app/router.dart`, `lib/app/app_shell.dart`, `lib/app/redirect.dart` (gerekirse), `features/home/presentation/home_screen.dart` (Araçlar bağlantısı), `features/tools/presentation/tools_screen.dart` (rota önekleri), ilgili testler, `integration_test/app_flow_test.dart`, `docs/architecture.md` (rota listesi)
  - **Adımlar:**
    1. Router'da `/ana-sayfa` dalının içindeki `araclar` alt ağacını çıkar; yeni `StatefulShellBranch` (indeks 2) olarak `/araclar` kökü (`ToolsScreen`) ve aynı alt rotalar.
    2. `git grep -n "ana-sayfa/araclar"` ile bütün kullanımları `/araclar` yap (§5.4-3).
    3. `AppShell`: 5 hedef. İkonlar (seçili ve seçilmemiş aynı, outlined): `Icons.home_outlined`, `Icons.monitor_heart_outlined`, `Icons.grid_view_outlined`, `Icons.event_outlined`, `Icons.person_outline`. Etiketler: "Ana sayfa", "Takip", "Araçlar", "Randevular", "Profil". Etiket kuralı §5.4-2. Üst kenarlık §5.2-3.
    4. Sayısal sekme indekslerini düzelt (§5.4-1). Redirect (§5.4-5).
    5. Ana sayfadaki eski "Araçlar" kartı bu görevde **yalnızca rotası değişir**; kaldırılması YT5.1'in işi.
    6. Testler: sekme sayısı 5; "Araçlar"a dokununca `ToolsScreen`; geri tuşu davranışı; oturumsuz `/araclar` → `/giris` (R testi); eski yol `/ana-sayfa/araclar` artık yok.
  - **Kabul ölçütleri:** [ ] 5 sekme, etiketler 360 dp'de görünüyor · [ ] Araçlar alt ekranları `/araclar/...` ile açılıyor · [ ] Randevular ve Profil sekmeleri doğru dalı açıyor · [ ] redirect testi yeşil · [ ] `architecture.md` rotaları güncel · [ ] `/verify` PASS
  - **Tuzaklar:** §5.4 (hepsi)

### Ekranlar (YT3 sonrası paralel)

- [x] **YT4 — Giriş akışı: açılış, giriş, kayıt, şifre, rıza, başlangıç**
  - **Dal:** `feature/yt4-giris-akisi` · **Bağımlı:** YT3 · **Süre:** 1 oturum
  - **Ekranlar:** 01, 02, 03, 04, 05, 06, 07
  - **Dosyalar:** `lib/app/splash_screen.dart`, `features/auth/presentation/*_view.dart`, `auth_form_layout.dart`, `features/consent/presentation/consent_view.dart`, `features/pregnancy/presentation/onboarding_view.dart` + testleri
  - **Adımlar:**
    - **Açılış (01):** tam ekran `primary`, ortada işaret (iki daire: büyük `peach` r19, küçük `clay` r11, aralarında `primary` 4 px kenar; `CustomPainter`, 112×112), "Yanıbaşı" Fraunces 46 `canvas` rengi, "Her hafta, yanı başında." 16 `seafoam`; altta "Öğrenci projesi · yalnızca sentetik veri" 12. Üç nokta nabzı (`disableAnimations` ise sabit). Durum çubuğu açık (§5.5-8). Android yerel açılış rengi (`android/app/src/main/res/values/colors.xml` ya da `launch_background.xml`) **isteğe bağlı**; dokunursan yalnızca rengi `#2F5D50` yap.
    - **Giriş (02):** üstte 212 yükseklikte `peach` panel (köşe 28): işaret + "Yanıbaşı" + kısa cümle + soyut daireler (`CustomPainter`; düz şekiller, degrade yok). Başlık "Tekrar hoş geldin" yalnızca bu yeni öğeyse ekle; mevcut başlık metni varsa onu koru. Alanlar `AppTextField`. "Şifremi unuttum" sağa hizalı metin buton. Öğrenci notu `InfoBanner(note)`. **Klavye açılınca üst panel gizlenir** (`MediaQuery.viewInsetsOf(context).bottom > 0`).
    - **Kayıt (03), Rıza (06), Başlangıç (07):** üstte `StepProgress` (Hesap/Rıza/Gebelik; 0, 1, 2). Ana buton `BottomActionBar` içinde.
    - **Rıza (06):** uzun metin yerine dört satırlı liste (Ne işlenir? / Nerede saklanır? / Kim görür? / Geri alabilir miyim?). **Cevap metinleri `consent_texts.dart`'taki metinden alınır**; tam metin "Tam metni oku" ile açılan bölümde (`ExpansionTile` ya da `AnimatedCrossFade`) **aynen** durur. Onay kutusu satırının tamamı dokunulabilir. Kutu işaretlenmeden buton pasif (mevcut davranış). Rıza metni ve sürümü (`currentConsentVersion`) **değişmez**.
    - **Başlangıç (07):** iki seçenek radyo kartı (seçili kart `primary` 1.5 px kenarlık); tarih seçimi için gömülü **`CalendarDatePicker`** (Flutter'ın kendi widget'ı, tema ile); seçim anında `seafoam` sonuç kartı ("Bu tarihe göre" / "24 hafta 3 gün" / tahmini doğum). Hesap mevcut domain fonksiyonuyla (`GestationalAge`), view içinde değil screen/controller'da. `firstDate`/`lastDate` mevcut doğrulamayla aynı (`pregnancy_validators.dart`). Bugünkü tarih seçici diyaloğunu bekleyen test varsa güncelle.
    - **Şifre (04–05):** başarı durumu ayrı görünüm (mevcut durum bayrağıyla): çizim, "E-postanı kontrol et", girilen adres kalın, "Girişe dön" ikincil buton. Geri sayımlı "tekrar gönder" **yeni davranıştır, kapsam dışı**; çizme.
  - **Kabul ölçütleri:** [ ] 7 ekran PNG ile uyumlu · [ ] mevcut auth, rıza, onboarding testleri yeşil (güncellenen test nedeniyle birlikte PR'da) · [ ] klavye açıkken giriş formu taşmıyor (360×640) · [ ] `/verify` PASS
  - **Tuzaklar:** §3-2 (metinler), §5.3-4, rıza metni değişmez

- [x] **YT5.1 — Ana sayfa**
  - **Dal:** `feature/yt5-ana-sayfa` · **Bağımlı:** YT3 · **Süre:** 1 oturum
  - **Ekranlar:** 08, 28 (iskelet)
  - **Dosyalar:** `features/home/presentation/home_view.dart`, `home_screen.dart`, `pregnancy/presentation/pregnancy_progress_card.dart`, `content/presentation/weekly_content_card.dart` + testleri
  - **Yapı (yukarıdan aşağıya, yalnızca bu 4 bölüm):**
    1. Üst: `Eyebrow(tarih)` ("Pazar, 29 Kasım": `DateFormat('EEEE, d MMMM', 'tr_TR')`), altında `headlineMedium` selamlama (§5.5-2) + ad. Sağda 44'lük daire profil kısayolu (baş harf, Fraunces 18, beyaz + `stone` kenarlık) → `/profil`.
    2. Gebelik kartı: `AppCard(tone: peach)`: sol üstte "2. trimester" rozeti (beyaz, `stone` kenarlık), sağ üstte "Takvim ›" bağlantısı; ortada `WeekRing(weeks)` ve içinde `Eyebrow('Bu hafta')`, `displayLarge` hafta sayısı (ölçek sınırlı, §5.3-4), "hafta · 3 gün"; altında ince ayırıcı ve iki sütun "Tahmini doğum / 18 Mart 2027" | "Kalan / 109 gün". Kartın altında `DisclaimerText(Disclaimers.estimate)`. **Trimester çubukları yok** (v1.2'de kaldırıldı).
    3. Sıradaki randevu: `AppCard(tone: sky)` tek satır: `DateBox` + "Sıradaki randevu · 4 gün sonra" (12 w600) + başlık (titleLarge) + "10:30 · 3 soru hazır" + sağ ok. Randevu yoksa bu kart yerine **beyaz** kart: "Henüz randevun yok" + "Randevu ekle" metin butonu. Soru sayısı veriden geliyorsa göster; gelmiyorsa yalnızca saat (yeni sorgu ekleme).
    4. Bu hafta okuyabileceğin: beyaz kart, `Eyebrow`, `headlineSmall` başlık, 2 satır özet (`maxLines: 2`, `ellipsis`), "Haftayı oku →".
    5. Kayıt ekle: `SectionHeader('Kayıt ekle')` + 4 eşit beyaz kare düğme (Kilo, Tansiyon, Belirti, Soru); ikon `primary` 20, etiket 13 w600. Kilo ve Tansiyon `/takip/yeni`'ye; ölçüm formu tür parametresini (query ya da `extra`) **zaten destekliyorsa** türü ilet, desteklemiyorsa ekleme, yalnızca formu aç ve günlüğe yaz. Belirti `/takip/belirti/yeni`. Soru: sıradaki randevunun detayı (yoksa `/randevular/yeni`).
  - **Kaldırılanlar:** son ölçümler listesi, araç/kısayol ızgarası, eski "Araçlar" kartı, trimester çubukları. Bunları bulan testler silinmez, **güncellenir** (ilgili ekranın kendi testine taşınır ya da beklenti `findsNothing` olur) ve PR'da listelenir.
  - **Kabul ölçütleri:** [ ] PNG 08 ile uyumlu · [ ] renkli kart yalnızca iki (gebelik, randevu) · [ ] selamlama saate göre (birim testi) · [ ] gebelik yoksa ve randevu yoksa durumları · [ ] 1.3 ölçekte taşma yok · [ ] `/verify` PASS

- [x] **YT5.2 — İçerik ekranları: hafta, takvim, çanta, tehlike işaretleri**
  - **Dal:** `feature/yt5-icerik` · **Bağımlı:** YT5.1 · **Süre:** 1 oturum
  - **Ekranlar:** 09, 10, 11, 12
  - **Adımlar:**
    - **Hafta (09):** üstte yatay kaydırılan hafta çipleri (4–40; bu hafta `clay` 6 px nokta); `Eyebrow('2. trimester · bu hafta')`; `headlineMedium` başlık; "Bebeğin" `AppCard(peach)` ve "Sen" `AppCard(sky)` (içlerinde beyaz ikon kutusu); "Bu hafta için" numaralı liste (numara Fraunces 22 `clay`); öneri metni Randevular'dan söz ediyorsa ve mevcut kodda bir "Soru ekle" eylemi varsa tonal küçük buton; yoksa ekleme. Kaynaklar ve yazar satırı; `DisclaimerText(Disclaimers.contentReview)`; altta `BottomActionBar` içinde önceki/sonraki hafta ikincil butonları. İçerik `weekly_tr.json`'dan, değişmez.
    - **Takvim (10):** üstte `peach` özet kartı (hafta, `LinearProgressIndicator`, başlangıç ve tahmini doğum); açıklama satırı (Geçti / Bu hafta / Randevu / Tahmini doğum); 3 trimester ızgarası (`GridView`, 7 sütun, aralık 6, `shrinkWrap`, `NeverScrollableScrollPhysics`): geçmiş `seafoam` zemin + `primaryDark` rakam; bu hafta `primary` + beyaz; gelecek beyaz + `stone`; 40. hafta `clay` **kesikli** kenarlık (`CustomPainter` ya da `DottedBorder` yerine basit kesikli çizim; paket yok); randevulu haftada `clay` 5 px nokta. Kareye dokununca `/ana-sayfa/hafta/<n>` (içerik olan haftalarda; 1–3'te içerik yoksa dokunulamaz). Altta "Sırada" listesi (mevcut veriyle).
    - **Çanta (11):** `AppCard(honey)` sayaç (Fraunces 48 "17" + "/ 30" + "öğe hazır" + ilerleme + kalan gün cümlesi **yalnızca mevcut kodda varsa**); `AppSegmented` kategori + sayaç; "Yalnızca eksikleri göster" anahtarı **yeni davranıştır**: basit bir filtre, kalıcı değil; eklemek istemezsen atla ve günlüğe yaz. Liste: satırın tamamı dokunulabilir, işaretli satır `muted` + üstü çizili (`TextDecoration.lineThrough`, `decorationColor: pebble`).
    - **Tehlike (12):** `AppCard(tone: dark)`: beyaz-saydam ikon kutusu, `headlineSmall` beyaz başlık (`Disclaimers.dangerSignsTitle`), açıklama, beyaz zeminli "112'yi ara" (`deep` metin) ve **altında** çerçeveli "<Ad>'i ara" (mevcut `contact_call_button.dart`; kişi yoksa "Acil durum kişisi ekle" → `/araclar/yakin`). Liste numaralı (01–13, tabular, `muted`). Kaynak satırı.
  - **Kabul ölçütleri:** [ ] 4 ekran PNG ile uyumlu · [ ] tehlike ekranında 112 ve yakın düğmeleri çalışıyor (mevcut testler) · [ ] takvimde randevu noktası açıklamasıyla birlikte · [ ] `/verify` PASS

- [x] **YT5.F1 — Kalan eksikler (sıradaki ilk iş)** (#215: çanta kategorileri; #216: hafta noktası, takvim özeti, yalnızca eksikler, açılış rengi)
  - **Dal:** `feature/yt5-f1-eksikler` · **Bağımlı:** YT5.2 · **Süre:** yarım oturum
  - **Adımlar:** (1) `ToolsView` geçici girişlerini koru ama YT6.1'de PNG 29'a göre yeniden çiz (112 kaybolmasın). (2) Hafta çiplerine kullanıcının haftası (kil nokta): `WeekDetailScreen` `pregnancySummaryProvider`'dan `currentWeek` versin; testlerde sağlayıcı override'ı. (3) Takvim: özet kartı (hafta, ilerleme, başlangıç, tahmini doğum) ve randevulu haftada kil nokta + açıklama satırı. (4) Çanta: `AppSegmented` kategori ve (karar §3.3-2 onaylanırsa) "yalnızca eksikleri göster". (5) Açılış rengi (karar §3.3-6). Kararlar [devir-ve-kararlar.md](devir-ve-kararlar.md) §3.3'te; **onay yoksa ilgili adımı atla**.
  - **Kabul ölçütleri:** [ ] yapılan adımlar PNG 09–11 ile uyumlu · [ ] ilgili testler güncel
  - **Test kuralı (Meyrem):** İş başına tam test koşusu **yapma** (≈10 dk). Birkaç ekranı bitir, **oturumu kapatmadan ve push etmeden önce tek sefer** `dart format lib test && flutter analyze && flutter test -j 12` koştur, hataları düzelt, öyle push et.

- [x] **YT6.1 — Araçlar sekmesi ve doğuma hazırlık araçları** (#215; #216: nefes ekranı açık kalır; #218: tekme zaman şeridi)
  - **Dal:** `feature/yt6-araclar-1` · **Bağımlı:** YT3 · **Süre:** 1 oturum
  - **Ekranlar:** 29, 30, 31, 32
  - **Dosyalar:** `features/tools/presentation/tools_screen.dart`, `contraction_timer_view.dart`, `kick_counter_view.dart`, `breathing_view.dart` + testleri
  - **Adımlar:**
    - **Araçlar (29):** sekme kökü (AppBar yok): `Eyebrow(hafta)` + `headlineMedium('Araçlar')`. En üstte `AppCard(dark)` acil kartı: "Acil durumda tek dokunuş" + iki düğme yan yana (92 px "112", kalan genişlikte "<Ad>'i ara"; `white-space` karşılığı `maxLines: 1`, `overflow: ellipsis`); kişi yoksa ikinci düğme "Yakınını ekle". Gruplar: "Doğuma yaklaşırken" (kasılma geniş `peach` kart; tekme `sky` ve nefes `mint` yan yana), "Hazırlık" (çanta ilerlemeli, doğum planı), "Her gün" (su, rutin), "Kendin için" (bebek isimleri), "Bilgi" (tehlike, rapor). **M7.10'daki araç listesinde ne varsa hepsi** burada; liste PNG'de görünenden uzunsa aynı satır kalıbıyla ekle.
    - **Kasılma (30):** üstte `stat3` kartı (Kasılma / Ort. süre / Ort. aralık; değer Fraunces 28); ortada `BigCircleButton` (çalışıyorken `deep` + canlı süre + "Kasılma bitti"; değilken `primary` + "Kasılma başladı"); liste: her satır sol `clay` (sürüyor) / `pebble` nokta, "N. kasılma", alt satır "HH:MM · öncekinden M:SS sonra" (koddaki biçim neyse), sağda süre `ValueText`; "Sıfırla" AppBar eylemi. Metinler ve `Key('contraction-live')` korunur. M7.11 geçmişi varsa ("önceki kayıtlar") aynı liste kalıbıyla, `Eyebrow` tarih başlıklı gruplar halinde.
    - **Tekme (31):** sayı `displayLarge` 128 punto (ölçek sınırlı); "İlk tekmeden bu yana" kartında süre (Fraunces 22) ve **zaman şeridi** (tekmelerin zamanına göre nokta dizisi; `CustomPainter`; noktalar `deep`, "şimdi" çizgisi `clay`); `BigCircleButton(size: 168)` "Tekme"; altta "Geri al" ve "Sıfırla" ikincil butonlar (Sıfırla metni `muted`). Şerit veri modelinde tekme zamanları yoksa şeridi çizme ve günlüğe yaz (model değiştirme).
    - **Nefes (32):** tam ekran `primary` zemin, açık durum çubuğu; ortada kesikli beyaz halka içinde `peach` daire 0.56 ↔ 1.0 ölçekte (mevcut `breathing_pattern.dart` evreleri: 4 al, 4 tut, 6 ver); daire içinde evre adı (Fraunces 28 `deep`) ve geri sayım; altta 4:4:6 oranlı üç ilerleme çubuğu ve etiketleri; beyaz "Durdur/Başla" butonu; not metni. Ekran açıkken kapanmasın istenirse **paket gerekir → yapma**. `disableAnimations` → daire sabit, yazı ve çubuklar ilerler.
  - **Kabul ölçütleri:** [ ] 4 ekran PNG ile uyumlu · [ ] `tools_views_test`, `local_tools_test`, `tools_domain_test` yeşil · [ ] sayılar renksiz, yorum yok · [ ] `/verify` PASS

- [x] **YT6.2 — Yerel araçlar: doğum planı, su, rutin, isimler, acil kişi** (#218)
  - **Dal:** `feature/yt6-araclar-2` · **Bağımlı:** YT6.1 · **Süre:** 1 oturum
  - **Ekranlar:** 33, 34 (yalnızca su kartı), 36, 38, 39
  - **Adımlar:**
    - **Doğum planı (33):** üstte `peach` kart ("Tercihlerin, tek sayfada" + kısa cümle + **"Doktor raporuna ekle" anahtarı yalnızca YT6.3 birleştiyse**; değilse kartta anahtar yok). "Tercihlerin · 4/5 cevaplandı". Her `BirthPlan.questions` maddesi bir beyaz kart: başlık titleMedium + tek seçimli `ChoiceChip`'ler (mevcut seçim davranışı). "Notlarım" alanı + "Notu kaydet" (mevcut). Not metni koddan.
    - **Su (34, üst kart):** `AppCard(sky)`: başlık + (YT10 sonrası anahtar), Fraunces 44 sayı "/ 8 bardak bugün", 8 bardak simgesi (dolu: beyaz kutu + `primary` ikon; boş: beyaz %50 + `muted` ikon), "Bir bardak ekle" ana buton + geri al ikon butonu (mevcut etiketler: "Bir bardak ekle", "Bir bardak geri al"). Hedef kullanıcının (mevcut model). Hatırlatıcı bölümü YT10'da.
    - **Rutin (38):** `AppCard(honey)` sayaç "2 / 4 bugün tamam" (mevcut metin biçimi) + ilerleme; liste satırı: onay kutusu + madde + sil ikon butonu (tooltip mevcut); en altta alan + "Ekle". Not metni koddan.
    - **İsimler (39):** üstte alan + "Ekle"; "Favoriler" ve "Diğer adaylar" `Eyebrow`'lu iki liste; isim Fraunces 20; favori yıldızı (`Icons.star` dolgulu `clay` / `Icons.star_border` `muted`). Bu, uygulamadaki tek dolgulu ikondur (seçili durumu anlatır). Silme mevcut davranışla (kaydırma ya da düğme).
    - **Acil kişi (36):** alanlar Ad, **Yakınlık** (çipler: Eşim, Annem, Kardeşim, Arkadaşım, Diğer), Telefon; "Rehberden seç" **paket gerektirir → çizme**. "Böyle görünecek" önizlemesi (Araçlar acil kartının küçük kopyası). Gizlilik notu ("Numara yalnızca bu telefonda saklanır. Düğme arama ekranını açar; kendiliğinden arama yapmaz.").
      - **Veri değişikliği (izinli):** `EmergencyContact`'a isteğe bağlı `String? relation`. JSON'a `relation` anahtarı; **eski JSON relation'sız okunur** (§5.6-1). Düğme etiketi `relation` varsa "<Ad>'i ara · <yakınlık küçük harf>". Birim testleri: eski JSON, yeni JSON, boş relation.
      - **Türkçe ek:** "Mehmet'i ara", "Ayşe'yi ara", "Elif'i ara". Ünlü uyumuna göre `'i/'ı/'u/'ü/'yi/'yı/'yu/'yü` gerekir. Mevcut kod bunu çözüyorsa (`contact_call_button.dart`) aynen kullan. Çözmüyorsa **ek yazma**, "Ara: Mehmet" biçimini kullan. Yanlış ek ("Ayşe'i") görünmemeli.
  - **Kabul ölçütleri:** [ ] 5 ekran PNG ile uyumlu · [ ] eski acil kişi kaydı uygulama güncellenince kaybolmuyor (birim testi) · [ ] `local_tools_test` yeşil · [ ] `/verify` PASS

- [x] **YT6.3 — Doğum planı raporda** (#218)
  - **Dal:** `feature/yt6-dogum-plani-rapor` · **Bağımlı:** YT6.2, YT9 · **Süre:** 1 oturum
  - **Ekranlar:** 24 (Ek bölümler: "Doğum planı"), 25 (PDF'te "Doğum planı" bölümü), 33 (anahtar)
  - **Adımlar:** `ReportOptions`'a `includeBirthPlan` (varsayılan `false`; `==`/`hashCode`/`copyWith` varsa güncelle). Rapor seçeneklerinde anahtar "Doğum planı · N tercih" (plan boşsa pasif + "Henüz tercih yok"). Doğum planı ekranındaki "Doktor raporuna ekle" anahtarı yerelde saklanır ve rapor ekranında varsayılanı belirler. `report_pdf_builder.dart`: "Doğum planı" başlığı; cevaplanan sorular "Soru: Seçenek" satırları; not varsa son satır. Veri `LocalStore`'dan (screen/provider katmanında okunur, builder'a parametre olarak verilir).
  - **Güvenlik:** PDF zaten cihazda üretiliyor; doğum planı da cihazdan çıkmaz, ancak kullanıcı paylaşırsa gider. Rapor seçeneklerindeki gizlilik notu yeterli. `/threat-model` gerekmez (yeni veri cihaz dışına otomatik gitmiyor), ATDD'de not et.
  - **Kabul ölçütleri:** [ ] anahtar kapalıyken PDF'te bölüm yok, açıkken var (birim testi: builder çıktısı metin içeriği) · [ ] plan boşken anahtar pasif · [ ] `/verify` PASS

- [x] **YT7 — Takip: ölçümler ve belirtiler** (#215; #216: tür ön seçimi, `BigValueField`)
  - **Dal:** `feature/yt7-takip` · **Bağımlı:** YT3 · **Süre:** 1 oturum
  - **Ekranlar:** 13, 14, 15, 16, 27
  - **Adımlar:**
    - **Liste (13, 15):** sekme kökü başlığı (`Eyebrow(hafta)` + "Takip"), sağda 44'lük rapor kısayolu (mevcut rapor rotası). `AppSegmented` Ölçümler/Belirtiler (bugün nasıl geçiş yapılıyorsa o: ayrı rota ise `context.go`). Filtre çipleri yatay kaydırılır (`measurement_filter.dart`). Kilo grafiği beyaz kartta (§5.5-4), başlıkta son değer Fraunces 32. Liste güne göre gruplu: `Eyebrow('Bugün')`, `Eyebrow('Dün · 28 Kasım')`, sonra tarih; gruplama mantığı yoksa **view'da** tarih karşılaştırmasıyla (now screen'den gelir). Satır: ikon kutusu (tür ikonu: kilo `Icons.monitor_weight_outlined`, tansiyon `Icons.speed_outlined`, nabız `Icons.favorite_outline`, kan şekeri `Icons.water_drop_outlined`) + tür adı + saat (+ kan şekeri bağlamı, + "Not var") + sağda `ValueText`. Belirti satırı: ad + saat + (not varsa `paper` zeminli alıntı) + sağda `SeverityBars` ve şiddet adı. "Son 7 gün" şeridi (gün başına nokta) **mevcut veriden** hesaplanabiliyorsa; değilse atla. FAB extended (§5.5-6). `DisclaimerText`.
    - **Ölçüm formu (14):** tür seçimi 4 kare (seçili `seafoam` + `primary` kenarlık); tansiyonda iki büyük alan yan yana (değer Fraunces 48, birim altında), diğer türlerde tek büyük alan; aralık bilgisi yardım metni (`measurement_limits.dart`'tan); tarih ve saat alanları; not alanı (500 sayaç); `BottomActionBar('Kaydet')`. Doğrulama mesajları mevcut. Sayısal klavye (`TextInputType.numberWithOptions(decimal: true)` kiloda). "Büyük değer 3 hane olunca odak küçüğe geçer" **isteğe bağlı**; yaparsan `FocusNode` ile ve testli.
    - **Belirti formu (16):** 10 belirti büyük çip (`ChoiceChip`, 44); şiddet seçici 5 kare düğme (her birinde `SeverityBars` + rakam; seçili `deep` zemin, beyaz çubuk ve rakam), altında uçlarda "Çok hafif"/"Çok şiddetli", ortada seçilenin adı; **şiddet ≥ 4 seçilince** `InfoBanner(warning)`: `Disclaimers.symptoms` metni + "Tehlike işaretlerine bak ›" bağlantısı (kayıt engellenmez). "Ne zaman?" çipleri (Şimdi / …) mevcut tarih seçimini değiştirmeyecek şekilde: "Şimdi" varsayılan, diğeri mevcut tarih-saat alanını açar. Not alanı.
    - **Hata (27):** `ErrorState` (YT2.1) liste yerine; başlık ve bölümlü kontrol yerinde kalır.
  - **Kabul ölçütleri:** [ ] 5 ekran PNG ile uyumlu · [ ] grafik tek renk, degrade yok · [ ] şiddet ≥ 4 notu çıkıyor, ≤ 3 çıkmıyor (widget testi) · [ ] mevcut ölçüm/belirti testleri yeşil · [ ] `/verify` PASS

- [x] **YT8 — Randevular** (#217)
  - **Dal:** `feature/yt8-randevular` · **Bağımlı:** YT3 · **Süre:** 1 oturum
  - **Ekranlar:** 17, 18, 19, 26
  - **Adımlar:**
    - **Liste (17):** başlık; iki haftalık mini takvim (bu hafta + gelecek hafta, Pzt başlangıçlı; bugün `clay` 1.5 px halka; randevulu gün `aqua` daire + `clay` nokta; geçmiş günler soluk); `AppSegmented` Yaklaşan (N) / Geçmiş (N) (mevcut sekme ya da filtre neyse); en yakın randevu `AppCard(sky)`, diğerleri beyaz kart: `DateBox` + göreli zaman ("4 gün sonra") + durum rozeti + başlık + "saat · doktor" + yer + "N soru hazır ›"; "Son geçenler" kompakt liste. Boş durum (26): `EmptyState` çizimli + "Randevu ekle".
    - **Durum rozeti (`appointment_status_badge.dart`):** Planlandı (`aqua`, `Icons.schedule`), Tamamlandı (`seafoam`, `Icons.check`), İptal (`paper`, `Icons.close`, metin `muted`); 26 yükseklik, ikon 15, metin 12 w600. Mevcut etiket metinleri korunur.
    - **Detay (18):** rozet, `headlineMedium` başlık, tarih cümle gibi ("3 Aralık Perşembe, 10:30": `DateFormat("d MMMM EEEE, HH:mm", 'tr_TR')`), altında "4 gün sonra · 25. hafta" (hafta hesaplanabiliyorsa); bilgi listesi (doktor, yer, hatırlatma: `reminderOffsetLabel` + tam zaman); "Doktoruna soracakların" başlığı + "N / M soruldu"; kesikli kenarlıklı "Yeni bir soru yaz" alanı (mevcut ekleme davranışı); sorular onay kutulu (mevcut `isAsked`; cevap notu mevcut davranışla); "Notlar" `paper` kart; alt çubukta "Tamamlandı olarak işaretle" tonal (mevcut eylem). İptal/sil AppBar'daki menüde (mevcut eylemler).
    - **Form (19):** başlık alanı + altında hazır başlık çipleri (Rutin kontrol, Ultrason, Kan tahlili: dokununca alana yazar; **yeni, basit**); tarih + saat yan yana; doktor ve yer (isteğe bağlı etiketi); hatırlatma çipleri (`reminderOffsetOptions`) + altında "Bildirim: 2 Aralık Çarşamba, 10:30" (hesap `reminder_time.dart`'taki fonksiyonla); not; `BottomActionBar('Randevuyu kaydet')` (mevcut etiket neyse).
  - **Kabul ölçütleri:** [ ] 4 ekran PNG ile uyumlu · [ ] durum rozetinde ikon + kelime · [ ] hatırlatma yardım metni doğru zamanı gösteriyor (widget testi, sabit saatle) · [ ] mevcut randevu testleri yeşil · [ ] `/verify` PASS

- [x] **YT9 — Profil, gebelik bilgileri, rapor** (#217)
  - **Dal:** `feature/yt9-profil-rapor` · **Bağımlı:** YT3 · **Süre:** 1 oturum
  - **Ekranlar:** 20, 21, 22, 23, 24, 25
  - **Adımlar:**
    - **Profil (20):** başlık; kimlik satırı (64'lük `peach` daire baş harf, ad, **maskeli e-posta**: ilk 2 karakter + `•••••` + `@alan`; maskelemeyi saf fonksiyon + birim test); gebelik özeti `AppCard(peach)`; gruplu listeler (`Eyebrow` başlıklı): Gebelik (gebelik bilgileri, doktor raporu), Gizlilik ve veri (açık rıza: "Verildi · tarih · sürüm"; "Rızamı geri al" metni `error`), Ayarlar (acil durum kişisi, hatırlatıcılar [YT10 sonrası], bağlı kaynaklar [YT12 sonrası]: **henüz olmayan satırları ekleme**), Uygulama (kaynaklar, hakkında); "Çıkış yap" ikincil buton (`sign_out_button.dart`).
    - **Gebelik bilgileri (21):** üstte `seafoam` "Şu anki hesap" kartı (canlı güncellenir; hesabın kaynağı "SAT'ten"/"doktor tarihinden"); tarih alanları; `DisclaimerText(Disclaimers.estimate)`; ayırıcı; "Takibi sonlandır" bölümü ve `danger` buton; `BottomActionBar('Değişiklikleri kaydet')` (mevcut etiket).
    - **Takibi sonlandır (22):** `AlertDialog` yerine `showModalBottomSheet`: ikon kutusu, başlık, açıklama, "Doğum gerçekleşti" (ana), "Takibi sonlandır" (ikincil), "Vazgeç" (metin). **Dönüş değerleri ve metinler aynı kalır** (çağıran kod `PregnancyStatus` ya da benzeri bekliyor; `end_pregnancy_dialog.dart` imzasını koru). Testler `find.byType(AlertDialog)` kullanıyorsa güncelle.
    - **Rızayı geri al (23):** diyalog kalır; ikon kutusu, başlık, metin; düğmeler alt alta: "Rızamı geri al" (`danger`) üstte, "Vazgeç" (ana, dolgulu) altta. Dönüş değerleri aynı.
    - **Rapor seçenekleri (24):** başlık "Doktoruna götür" (yeni öğe) + açıklama; dönem çipleri + tarih aralığı yardım metni; ölçüm türü onay kutulu liste (sağda "N kayıt" **veri kolayca geliyorsa**, yoksa yazma); ek bölümler anahtarlı; gizlilik notu `InfoBanner(outline)`; `BottomActionBar('Önizle')` (mevcut etiket).
    - **Önizleme (25):** zemin `paper`; PDF önizlemesi beyaz kâğıt kartta; alt çubukta "İndir" (ikincil, 120) + "Paylaş" (ana). Mevcut önizleme mekanizması (`pdf` görüntüsü ya da metin özet) değişmez; yalnızca çerçeve. PDF'in kendi renkleri (başlık `#2F5D50`, tablo çizgileri) **isteğe bağlı**: `report_pdf_builder.dart`'ta `PdfColor.fromInt(0xFF2F5D50)` (bu dosya PDF paketidir, `Color(0x` yasağı Flutter `Color` için; yine de `/verify` grep'i takılırsa sabiti `report_format.dart`'a al ve `Color` değil `int` tut).
  - **Kabul ölçütleri:** [ ] 6 ekran PNG ile uyumlu · [ ] sonlandırma ve rıza geri alma akışları önceki gibi çalışıyor (mevcut testler + güncellenen tür aramaları) · [ ] e-posta maskeleme birim testi · [ ] `/verify` PASS

- [x] **YT10 — Su ve vitamin hatırlatıcıları** (#219)
  - **Dal:** `feature/yt10-hatirlaticilar` · **Bağımlı:** YT6.2 · **Süre:** 1–2 oturum
  - **Ekranlar:** 34 (vitamin kartı, su kartındaki anahtar ve "Hatırlat/Sonraki" satırları, sessiz saatler), 35 (yalnızca görünüm; metin §5.7-4)
  - **Kapsam:** Kullanıcının açıp kapattığı iki hatırlatıcı: **Su** (başlangıç–bitiş saati, aralık: 1/2/3 saat; varsayılan 09:00–21:00, 2 saat) ve **Vitamin** (günde bir saat; varsayılan 09:00) + **sessiz saatler** (varsayılan 22:00–08:00). Vitamin kartında "Bugün aldım" (yerel, günlük) ve 7 günlük alındı/alınmadı şeridi (alınmayan gün "–", kırmızı yok).
  - **Adımlar:**
    1. Domain (saf, testli): `DailyReminderSettings` (JSON, eski/boş JSON güvenli), `waterReminderTimes(settings) → List<TimeOfDayLike>` (sessiz saatleri çıkarır), `VitaminLog` (tarih kümesi; son 7 gün).
    2. Data: `DailyReminderScheduler` (yeni dosya `features/tools/data/daily_reminder_scheduler.dart`): `ReminderScheduler`'daki başlatma/izin kalıbını izler; kanal `daily_reminders`; kimlik aralığı §5.7-2; `matchDateTimeComponents: DateTimeComponents.time`; ayar değişince önce bu aralıktaki bütün kimlikleri iptal et, sonra yeniden kur.
    3. Presentation: su ekranına anahtar + saat ayarları (alt sayfada `showTimePicker`), vitamin kartı, sessiz saatler satırı. Metin nötr (§5.7-4).
    4. Testler: saat listesi (sessiz saat sınırları, gece yarısını geçen sessiz aralık 22:00–08:00), JSON geri uyumu, scheduler'ın doğru kimlik aralığını kullandığı (sahte plugin ile; mevcut `test/fake/` kalıbı).
    5. Belgeler: `docs/security-and-privacy.md §6.5`'e "günlük hatırlatma metinleri" satırı (Meyrem'in belgesi; Meyrem yetkili, başkası yapıyorsa PR'da Meyrem'e haber).
  - **Kabul ölçütleri:** [ ] su ve vitamin bildirimleri kurulup iptal ediliyor (birim + emülatörde bir deneme: saati 2 dk sonraya kur) · [ ] randevu hatırlatmaları etkilenmiyor (kimlik aralığı testi) · [ ] kilit ekranı metni nötr · [ ] `/verify` PASS
  - **Tuzaklar:** §5.7 (hepsi). `/threat-model` çalıştır (bildirim = gizlilik yüzeyi).

- [x] **YT11 — Son cila: durumlar, taşma, temizlik** (#219)
  - **Dal:** `feature/yt11-cila` · **Bağımlı:** YT4, YT5.2, YT6.2, YT7, YT8, YT9 · **Süre:** 1 oturum
  - **Adımlar:** Bütün ekranlarda yükleniyor/boş/hata durumlarının yeni bileşenlerle göründüğünü tara; 360×640 + 1.3 ölçek taramasını bütün rotalar için yap (mevcut taşma testlerini genişlet); `AppCard(color:)` ve `IconBadge(color:)` eski çağrılarını `tone:`'a çevir ve `color` parametresini kaldır; kullanılmayan eski widget/stil artıklarını sil; `lib/showcase/gorunum_galerisi.dart` son hali; `docs/architecture.md` ve README ekran görüntüleri (varsa) güncelle.
  - **Kabul ölçütleri:** [ ] `git grep -n "color: AppColors" -- lib/core/widgets` yalnızca bileşen içinde · [ ] taşma testleri bütün ekranlarda yeşil · [ ] `/verify` PASS

- [x] **YT12 — Health Connect ekranları ve "Bağlı kaynaklar"** (#220)
  - **Dal:** `feature/yt12-baglantilar` · **Bağımlı:** BT7.H4, YT9 · **Süre:** 1 oturum
  - **Sahip:** Büşra Tıraş (Health Connect onun işi; BT7.H1–H5). Başkası yapacaksa Büşra Tıraş'a haber verilir.
  - **Ekranlar:** 37, 40
  - **Adımlar:**
    - **Aktarım (37):** BT7.H4'ün ekranını yeni görünüme çevir: yön çizimi (Health Connect → Yanıbaşı), açıklama, (sahte kaynakta) "Prototip" notu, **tür çipleri** (Kilo / Tansiyon / Kan şekeri / Nabız, sayılarıyla), seçilebilir liste (değer `ValueText`, kaynak uygulama adı; zaten kayıtlı ve aralık dışı satırlar soluk ve seçilemez, nedeni yazılı), kan şekerinde bağlam seçimi, `BottomActionBar('Seçilenleri ekle (N)')`. İzin yok / Health Connect yok durumları `EmptyState` ile (metinler BT7.H4'ten).
    - **Bağlı kaynaklar (40, yeni rota `/profil/baglantilar`):** Health Connect kartı (durum rozeti; okuma izinleri dört çip: verilen `seafoam` + tik, verilmeyen beyaz + çarpı + `muted`; "Son okuma"; "Şimdi oku" → aktarım ekranı; "İzinler" → Health Connect izin ekranı (`health` paketinin izin isteme fonksiyonu)); "Veriyi Health Connect'e yazanlar" açıklama listesi (yalnızca bilgi, **cihaz taraması yok**); bilgi notu; "Yakınına haber ver" satırı yalnızca YT-S2 birleştiyse. Profil'e "Bağlı kaynaklar" satırı.
    - "Son okuma" zamanı yerelde (`LocalStore`) saklanır; sağlık değeri saklanmaz.
  - **Kabul ölçütleri:** [ ] iki ekran PNG ile uyumlu · [ ] izin durumu doğru gösteriliyor (sahte kaynakla widget testi) · [ ] BT7.H4 testleri yeşil · [ ] `/verify` PASS

- [x] **YT.F1 — Tehlike işaretleri kartı (YT.K farkı)** (#222)
  - **Dal:** `feature/yt-grup8` · 112 ve yakın kişi düğmeleri koyu kartta (beyaz ana, çerçeveli ikincil), liste satırları ayırıcılı ve kalın ([fark-listesi.md](../../ui/yeni-tasarim/fark-listesi.md) 12).

- [x] **YT.F2 — Randevu detayında soru listesi (YT.K farkı)** (feature/yt-f2-sorular)
  - **Dal:** `feature/yt-f2-sorular` · **Bağımlı:** YT.K · **Süre:** yarım oturum
  - **Adımlar:** PNG 18'e göre kesikli kenarlıklı "Yeni bir soru yaz" alanı (dokununca mevcut ekleme davranışı), onay kutulu kompakt satırlar, soru görünümü iç kaydırma yerine sayfayla birlikte. Ekleme, işaretleme, sıralama, cevap notu davranışı değişmez.
  - **Kabul ölçütleri:** [ ] PNG 18 ile uyumlu · [ ] `appointment_detail_screen_test.dart` ve `appointment_questions_view_test.dart` yeşil · [ ] `/verify` PASS

- [x] **YT.K — Yeni tasarım kontrolü** (#222)
  - **Dal:** `chore/ytk-kontrol` · **Bağımlı:** YT11 · **Süre:** 1 saat
  - **Adımlar:** `/verify`; 42 PNG ile uygulamanın ekran görüntüleri tek tek karşılaştırılır (emülatör), farklar listesi `docs/ui/yeni-tasarim/fark-listesi.md`'ye; büyük fark varsa düzeltme görevi `YT.F<n>` olarak bu plana eklenir; `tasarim-kurallari.md` son halini alır; Gamze'ye yeni APK için haber (G7.3 sürüm kararı).
  - **Kabul ölçütleri:** [ ] fark listesi yazılı · [ ] açık düzeltme görevi yok ya da planlandı · [ ] `/verify` PASS

---

## 7. Akıllı saat ve "yakınına haber ver" (YT-S)

### 7.1 Gerçek durum

- **Akıllı saat kodu = Health Connect.** Uygulama saate doğrudan (Bluetooth ile) bağlanmaz. Saat (Samsung Health, Fitbit, Wear OS) verisini telefondaki **Health Connect**'e yazar; uygulama oradan okur. Bugün repoda olan: `feat/health-connect-prototype` (yalnızca **kilo**, sahte kaynak varsayılan) → #206 ile `feature/m7-health-connect`'e girdi. Dört tür (kilo, tansiyon, kan şekeri, **nabız**) Büşra Tıraş'ın **BT7.H1–H5** görevleri; henüz yapılmadı. Gerçek telefonda hiç denenmedi (BT7.H5).
- **"Çalışıyor mu?"** Henüz bilinmiyor. İlk adım BT7.H5'in cihaz denemesidir. YT-S, BT7.H4 (nabız okuma) birleşmeden başlayamaz.

### 7.2 Önemli çelişkiler (karar gerekli)

| Konu | Mevcut karar | "Yakınına haber ver" ne ister |
|---|---|---|
| Okuma zamanı | Q17 / ADR-007: **yalnızca kullanıcı başlatınca, arka plan okuması yok** | Sürekli ya da periyodik okuma |
| Tıbbi sınır | Değer yorumlanmaz, eşik yok (`content-strategy §5`) | "Riskli seviye" eşiği |
| İzinler | Yalnızca okuma izinleri (`READ_*`) | Arka plan için `READ_HEALTH_DATA_IN_BACKGROUND`; otomatik SMS için `SEND_SMS` |
| Gizlilik | Sağlık verisi cihazdan çıkmaz | Üçüncü kişiye mesaj gider |
| Güvenilirlik | — | Saat nabzı hareketle, kayışla, terle bozulur; **yanlış alarm olasılığı yüksek**. Uyarının gelmemesi "her şey yolunda" anlamına gelmez |

Bu yüzden YT-S **ayrı bir kapsam kararıyla** başlar (YT-S0). Tasarım (PNG 41, 42) bu çelişkileri şu şekilde yumuşatır: **eşiği kullanıcı yazar** (uygulama değer önermez), **önce kullanıcıya sorulur** (60 sn), mesajda **sağlık değeri ve konum yok**, ekranda "tıbbi uyarı sistemi değildir" notu var.

### 7.3 İki uygulama seçeneği

| | **A: Uygulama açıkken (önerilen)** | B: Arka planda, tam otomatik |
|---|---|---|
| Ne zaman kontrol | Uygulama ön plandayken 5 dakikada bir + "Şimdi oku" sonrası | Uygulama kapalıyken de, ~15 dakikada bir (WorkManager) |
| Mesaj | Süre dolunca **SMS uygulaması mesaj yazılı halde açılır**, kullanıcı (ya da yanındaki) gönderir | SMS kendiliğinden gider |
| Yeni paket | **Yok** (`health`, `url_launcher` mevcut) | `workmanager` + SMS paketi |
| Yeni izin | Yok (yalnızca `READ_HEART_RATE`, BT7.H4'te zaten var) | `READ_HEALTH_DATA_IN_BACKGROUND`, `SEND_SMS` (Play politikası kısıtlı; öğrenci APK'sında sorun değil ama sunumda açıklanmalı) |
| Q17 değişikliği | "Arka plan yok" korunur; yalnızca "uygulama açıkken periyodik okuma" eklenir | Q17 tersine döner |
| Risk | Düşük | Yüksek: pil, izin, yanlış alarmla gerçek kişiye SMS |
| Süre | 3 oturum | 5+ oturum |

**Öneri: A.** Sunumda "B bir sonraki adım" olarak anlatılır.

### 7.4 Görevler

- [x] **YT-S0 — Kapsam kararı: yakınına haber ver** (#220)
  - **Dal:** `docs/yts0-uyari-karari` · **Bağımlı:** BT7.H0 · **Süre:** 30 dk (Meyrem + Gamze; hoca bilgilendirilir)
  - **Adımlar:** `docs/open-questions.md`'ye Q18 (A mı B mi, neden); `docs/adr/ADR-007-external-integrations.md`'ye "Uyarı" bölümü (okuma zamanı, izinler, mesaj içeriği, tıbbi sınır cümlesi); `docs/mvp-scope.md` satırı; `docs/content-strategy.md §5`'e istisna: "Kullanıcının kendi yazdığı sınır uygulamanın yorumu değildir; uygulama varsayılan sınır önermez." Rıza metni etkisi: uyarı açılınca yakının telefon numarası ve uyarı olayı **cihazda** kalır; mesaj içeriği sabit ve değersiz → rıza sürümü değişmez (A için). B seçilirse BT7.H2'deki rıza metnine ek gerekir.
  - **Kabul ölçütleri:** [ ] Q18 ve ADR-007 aynı seçeneği söylüyor · [ ] tıbbi sınır istisnası yazılı

- [x] **YT-S1 — Uyarı kuralı: model ve ayar ekranı** (#221)
  - **Dal:** `feature/yts1-uyari-ayar` · **Bağımlı:** YT-S0, YT12, YT6.2 · **Süre:** 1 oturum
  - **Ekran:** 41 (rota `/profil/baglantilar/uyari`)
  - **Adımlar:** `HeartRateAlertRule { bool enabled; int? thresholdBpm; int? minutes; }` (JSON, `LocalStore`, kullanıcıya özel anahtar). Alanlar **boş başlar**; kaydetmek için iki değer de dolu ve geçerli olmalı: nabız 60–220 (elle giriş aralığıyla tutarlı, `measurement_limits.dart`), dakika 5–60. Kişi: `EmergencyContact` (yoksa "Önce acil durum kişisi ekle" → `/araclar/yakin`). Mesaj metni sabit (`alert_texts.dart`): "<Ad>'in saatindeki nabız ölçümü <dk> dakikadır belirlediği sınırın üzerinde. <Ad>'e ulaşmayı dene. (Yanıbaşı)": **ad ekini doğru çekemiyorsan** (§YT6.2 Türkçe ek) "Saatindeki nabız ölçümü … (Yanıbaşı, <Ad>)" gibi eksiz bir kalıp kullan. Değer (bpm) ve konum **mesaja girmez**. "Deneme uyarısı gönder" → 42'yi deneme kipinde açar (SMS açmaz).
  - **Testler:** JSON geri uyumu, doğrulama sınırları (59/60/220/221, 4/5/60/61), boşken kaydetme pasif, kişi yokken yönlendirme.
  - **Kabul ölçütleri:** [ ] PNG 41 ile uyumlu · [ ] uygulama hazır değer önermiyor · [ ] `/verify` PASS

- [x] **YT-S2 — Uyarı değerlendirmesi (saf mantık)** (#221)
  - **Dal:** `feature/yts2-uyari-mantigi` · **Bağımlı:** YT-S1 · **Süre:** 1 oturum
  - **Adımlar:** `evaluateHeartRateAlert(List<HeartRateSample> samples, HeartRateAlertRule rule, DateTime now) → AlertDecision` (domain, saf). Kural: pencere `[now - minutes, now]`; pencere içinde **en az 3 örnek** var ve **bütün örnekler** `> thresholdBpm` ve örnekler pencerenin en az **%80'ini** kapsıyor (ilk ve son örnek arası süre ≥ 0.8 × minutes) → tetikle. Aksi halde tetikleme. Son tetiklemeden sonra **30 dk** içinde yeniden tetikleme yok (`lastTriggeredAt` yerelde). Seyrek veri, tek yüksek örnek, pencere dışı örnekler tetiklemez.
  - **Testler (sözleşme tablosu):** boş liste; 2 örnek; hepsi yüksek ama kapsam %50; hepsi yüksek, kapsam %90 → tetikle; biri eşit (`==` threshold) → tetikleme; biri düşük → tetikleme; 30 dk soğuma; `enabled: false`; saat dilimi (UTC örnek, yerel `now`).
  - **Kabul ölçütleri:** [ ] sözleşme tablosunun her satırı birim testli · [ ] fonksiyon Flutter/IO import etmiyor

- [x] **YT-S3 — Uyarı anı ekranı ve tetikleme (seçenek A)** (#221)
  - **Dal:** `feature/yts3-uyari-ani` · **Bağımlı:** YT-S2, BT7.H4 · **Süre:** 1 oturum
  - **Ekran:** 42
  - **Adımlar:**
    1. Tetikleyici: uygulama ön plandayken (`AppLifecycleState.resumed`) 5 dakikalık `Timer.periodic` ve "Şimdi oku" sonrası; son `minutes` + 5 dakikanın nabız örnekleri Health Connect'ten okunur (BT7.H4'ün veri kaynağı; `HEALTH_SOURCE=fake`'te sahte örnek dizisi), `evaluateHeartRateAlert` çağrılır. Arka plana geçince `Timer` iptal.
    2. Tetiklenince tam ekran rota (`/uyari`, kabuk dışında, `fullscreenDialog`): koyu zemin, "Nabzın <dk> dakikadır belirlediğin sınırın üstünde", 60 sn geri sayım halkası (`peach`, kırmızı değil), **"İyiyim, iptal et"** (en büyük, beyaz), "<Ad>'e şimdi yaz", "112". Geri tuşu = iptal.
    3. Süre dolunca ya da "şimdi yaz": `Uri(scheme: 'sms', path: phone, queryParameters: {'body': text})` ile `launchUrl` (SMS uygulaması mesaj yazılı açılır; **gönderen kullanıcı**). `canLaunchUrl` false ise "Mesaj uygulaması açılamadı" + numarayı arama düğmesi.
    4. **AndroidManifest `<queries>`:** Android 11+ paket görünürlüğü için `<intent><action android:name="android.intent.action.SENDTO"/><data android:scheme="smsto"/></intent>` ve `sms` şeması eklenmezse `canLaunchUrl` false döner. Mevcut `tel` sorgusu nasıl eklendiyse aynı yere.
    5. Olay kaydı: yalnızca "son tetikleme zamanı" yerelde; nabız değerleri saklanmaz, loglanmaz.
  - **Testler:** geri sayım biter → SMS URI'si doğru (sahte launcher); iptal → launcher çağrılmaz; arka planda zamanlayıcı çalışmaz; deneme kipinde SMS açılmaz.
  - **Kabul ölçütleri:** [ ] PNG 42 ile uyumlu · [ ] sahte kaynakla uçtan uca: yüksek nabız dizisi → ekran → iptal / SMS uygulaması · [ ] `/threat-model` yapıldı (üçüncü kişiye mesaj) · [ ] `/verify` PASS

- [x] **YT-S4 — Gerçek telefonda uyarı denemesi** (#225; telefonda sahte nabız verisiyle, 2026-11-30)
  - **Dal:** `test/yts4-uyari-cihaz` · **Bağımlı:** YT-S3, BT7.H5 · **Süre:** 30–60 dk
  - **Adımlar:** Samsung SM-A245F'te: Health Connect'e **uydurma** nabız verisi gir (Health Connect Toolbox uygulaması ya da Samsung Health elle giriş), düşük bir sınır (ör. 60 bpm, 5 dk) ile tetikle, iptal ve SMS akışını dene; mesaj **kendi telefon numarana** (gerçek bir yakına değil). Sonuç `docs/test-kayitlari/uyari.md`.
  - **Kabul ölçütleri:** [x] tetikleme, iptal ve SMS uygulamasının açılması cihazda görüldü · [x] gerçek kişiye mesaj gitmedi

---

## 8. Oturum tahmini, dağıtım ve sunum

### 8.1 Oturum sayısı

| Görev | Oturum | Paralel mi |
|---|---|---|
| YT0 | (15 dk, elle) | — |
| YT1 | 1 | Sıralı |
| YT2.1 | 1 | Sıralı |
| YT2.2 | 1 | Sıralı |
| YT3 | 1 | Sıralı |
| YT4 | 1 | Paralel |
| YT5.1 + YT5.2 | 2 | Paralel (kendi içinde sıralı) |
| YT6.1 + YT6.2 | 2 | Paralel (kendi içinde sıralı) |
| YT6.3 | 1 | YT6.2 ve YT9 sonrası |
| YT7 | 1 | Paralel |
| YT8 | 1 | Paralel |
| YT9 | 1 | Paralel |
| YT10 | 1–2 | YT6.2 sonrası |
| YT11 + YT.K | 1,5 | Son |
| YT12 | 1 | BT7.H4 sonrası |
| **Tasarım geçişi toplamı** | **≈ 17–18 oturum** | |
| YT-S0 … YT-S4 | ≈ 3,5 | BT7.H4 sonrası |
| **Hepsi** | **≈ 21 oturum** | |

- **Tek kişiyle:** 17–18 oturum ≈ 6–8 tam gün.
- **Dört kişiyle:** ilk 4 oturum sıralı (YT1 → YT3, ≈ 1 gün, Meyrem); sonra YT4–YT9 dört kişiye bölünürse ≈ 1,5–2 gün; YT6.3, YT10, YT11, YT.K ≈ 1 gün. **Toplam ≈ 3,5–4 gün.**

### 8.2 Sunum (2026-12-01 salı) gerçekçi hedefi

Bütün geçiş salıya yetişmez. Salıya **öncelik 1** (en görünür etki) hedeflenir:

| Öncelik | Görevler | Sonuç |
|---|---|---|
| **1 (salıya)** | YT1, YT2.1, YT2.2, YT3, YT5.1, YT6.1 | Yeni renk ve yazı her ekranda (YT1 hepsini bir anda değiştirir), 5 sekme, yeni ana sayfa, araçlar |
| 2 | YT4, YT5.2, YT6.2, YT7, YT8, YT9 | Ekranların tamamı |
| 3 | YT6.3, YT10, YT11, YT12, YT.K, YT-S | Yeni özellikler ve akıllı saat uyarısı |

Sunumda yetişmeyen kısım `docs/ui/yeni-tasarim/index.html` üzerinden "tasarım v1.3" olarak gösterilebilir.

### 8.3 Önerilen dağıtım

| Kişi | Görevler |
|---|---|
| Meyrem | YT0, YT1, YT2.1, YT2.2, YT3 (sıralı temel), sonra YT5.1 |
| Gamze | YT4, YT9 |
| Büşra Yaşar | YT6.1, YT6.2 (belge sahibi olarak `tasarim-kurallari.md` gözden geçirmesi) |
| Büşra Tıraş | BT7.H1–H5 (kendi planı), YT12, YT-S |
| Yetişmeyen | YT7, YT8, YT5.2: ilk boşalan `/durum <ad> <ID>` ile devralır |

---

## 9. Açık kararlar

| Konu | Kim | Ne zaman | Not |
|---|---|---|---|
| #206'nın Health Connect prototipiyle birleşmesi (§2.1 a/b) | Meyrem | YT0 | |
| "Yakınına haber ver" A mı B mi (§7.3) | Meyrem + Gamze (hoca bilgilendirilir) | YT-S0 | **Onaylandı: A** (Büşra Tıraş bildirdi, 2026-11-29; Q18) |
| devir-ve-kararlar §3.2 ve §3.3 | Meyrem + Gamze | 2026-11-29 | **Onaylandı:** §3.2 (a), §3.3 öneriler (Q18) |
| `tasarim-kurallari.md`'nin yeni palete geçişi | Büşra Yaşar (sahip) haberdar edilir | YT1 | Karar Meyrem'in (2026-11-29); bu yalnızca bilgilendirme |
| Android yerel açılış rengi | YT4'ü yapan | YT4 | **Onaylandı:** `#2F5D50` (§3.3-6; YT5.F1 kalanlarıyla) |
