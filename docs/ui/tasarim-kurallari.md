# Tasarım Kuralları

- **Durum:** Accepted (2026-10-18). **2026-11-29: yeni tasarım v1.3** (karar: Meyrem, "Tasarımı onaylıyorum. Sarı kayısı olsun."). Çam yeşili, kâğıt zemin, Fraunces + DM Sans. Eski "renkli kartlar" paleti (petrol, gül kurusu) kaldırıldı. Bu belge renk, biçim ve görsel dil için **tek kaynaktır**; ekranlar için [yeni-tasarim/README.md](yeni-tasarim/README.md).
- **Sahibi:** Büşra Yaşar (tema ve bileşenler). Her ekran PR'ında gözden geçirici bu belgeye göre kontrol eder; `/verify` komutu yasaklı kalıpları otomatik arar.
- **Amaç:** Uygulama, gebelik sürecindeki birine **sakin, sıcak ve güven veren** bir his vermeli. Göz yormayan, düz (flat) renkler; bol boşluk; net ve kısa metin.

---

## 1. Palet

Kodda renkler **yalnızca** `lib/app/theme.dart` içindeki `AppColors` sabitlerinden ve `Theme.of(context).colorScheme` rollerinden kullanılır. Başka hiçbir dosyada `Color(0x…)` veya `Colors.<renk>` yazılmaz (`Colors.transparent` hariç).

### Ana palet

| Sabit (`AppColors.`) | Hex | Ad | Kullanım |
|---|---|---|---|
| `primary` | `#2F5D50` | Çam | Ana buton, seçili durum, grafik çizgisi, ilerleme, bağlantı metni. Beyaz üstünde 7.5:1 |
| `primaryDark` | `#21443A` | Çam koyu | Basılı buton, seçili çip metni, tonal buton metni |
| `seafoam` | `#DFEAE4` | Çam açığı | Seçili çip zemini, sekme göstergesi, geçmiş hafta, "Tamamlandı" rozeti, tonal buton |
| `clay` | `#A85C24` | Kil | **Tek vurgu, yalnızca "şimdi/bugün"**: halkadaki bu hafta, takvimde bugün, tarih kutusunda ay adı, randevu noktası, kasılma "sürüyor". Beyaz üstünde 5.0:1. Bir şeyi öne çıkarmak için kullanılmaz |
| `peach` | `#F5E4DA` | Ten | Gebelik kartı, "Bebeğin" kartı, uyarı notu zemini |
| `aqua` | `#E0EBEF` | Gök | Randevu kartı, bilgi notu, "Sen" kartı |
| `butter` | `#F9E3C3` | Bal (kayısı) | Hastane çantası, rutin, vitamin, öğrenci projesi notu |
| `canvas` | `#FBFAF7` | Kâğıt | **Sayfa zemini** (`scaffoldBackgroundColor`, `surface`) |
| `white` | `#FFFFFF` | Beyaz | Kart yüzeyi, dolgu üstündeki metin |

### Yumuşak tonlar ve metin

| Sabit | Hex | Ad | Kullanım |
|---|---|---|---|
| `paper` | `#F3EFE8` | Kum | İç kutu, bölümlü kontrol zemini, alt sayfa tutamacı |
| `mist` | `#F3EFE8` | Kum | Giriş alanı dolgusu (`paper` ile aynı değer) |
| `stone` | `#E8E3DA` | Çizgi | Kart kenarlığı, ayırıcı |
| `pebble` | `#D3CCBF` | Çizgi koyu | Boş iz, pasif çerçeve, onay kutusu kenarı. **Metin rengi değil** |
| `deep` | `#1D2624` | Mürekkep | Başlıklar ve **bütün sağlık değerleri** |
| `ink` | `#3D4643` | Gövde | Paragraf metni, ikonlar |
| `muted` | `#5F6763` | Soluk | Yardımcı metin, saat, birim, etiket. Beyaz üstünde 5.8:1, pastellerde ≥ 4.6:1 |

### Hata

| Sabit | Hex | Kullanım |
|---|---|---|
| `error` | `#A8323E` | Yalnızca form hatası (vişne kırmızısı; kilden ayrı). Beyaz üstünde 6.6:1 |
| `errorSoft` | `#F8E1E3` | `errorContainer` |

### Kontrast (WCAG AA)

| Metin / zemin | Oran | Sonuç |
|---|---|---|
| `primary` / beyaz | 7.5 | Her boyutta ✓ |
| `clay` / beyaz | 5.0 | Her boyutta ✓ |
| `muted` / beyaz | 5.8 | Her boyutta ✓ |
| `muted` / pastel kartlar (`peach`, `aqua`, `butter`, `seafoam`) | ≥ 4.6 | Her boyutta ✓ |
| `error` / beyaz | 6.6 | Her boyutta ✓ |
| `deep`, `ink` / beyaz ve pastel | > 9 | ✓ |
| `pebble` / beyaz | < 2 | Metin ✗, yalnızca süsleme |

Pastel kart üstündeki küçük metin `muted` olur; yeni renk eklenmez.

## 2. `ColorScheme` (Material 3)

`ColorScheme.fromSeed` **kullanılmaz**. Tema, bütün rolleri açıkça yazan `ColorScheme(...)` ile kurulur:

| Rol | Renk | Rol | Renk |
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

`secondaryContainer` **`seafoam`** olmalıdır (sekme göstergesi ve tonal buton bu rolü kullanır). `surfaceTint` saydamdır.

## 3. Biçim

- **Yazı tipleri:** başlıklar **Fraunces** (statik, `w400`; vurgu `w600`; `w500` yok), gövde ve arayüz **DM Sans**. Gövde 16 sp. Ölçek: `display*` 84/48/40, `headlineMedium` 30, `headlineSmall` 22, `titleLarge` 17, `titleMedium` 15, `titleSmall` 14, gövde 16, `bodySmall` 13, etiket 12. Değerlerde ve sayaçlarda tabular rakam. Yazı ölçeği 1.3'te taşma olmaz (yalnızca büyük dekoratif sayılar 1.15'te sınırlanır).
- **Köşeler:** kart 24; alt sayfa ve diyalog 28; giriş alanı 14; buton 16 (yükseklik 52); çip tam yuvarlak.
- **Gölge:** yok. Ayrım `stone` kenarlıkla; pastel kartlarda kenarlık yok. FAB `elevation: 1`.
- **Boşluk:** 4, 8, 12, 16, 20, 24, 28, 32. Ekran kenarı 20.
- **İkonlar:** Material **outlined**, `ink` veya `primary`.
- **Dokunma alanı:** en az 48×48 dp.
- **Durum bildirimi:** renk tek başına anlam taşımaz; ikon ve kelime de vardır.

## 4. Yasaklar

| Yasak | Neden | Örnek (yapma) |
|---|---|---|
| **Mor, eflatun, lavanta, indigo, menekşe** tonları | Yapay zekâ ürünü görünümü | `Colors.purple`, `Colors.deepPurple`, `Colors.indigo` |
| `ColorScheme.fromSeed`, renk şeması verilmemiş `ThemeData()` | Varsayılan mor tonlar | `ThemeData(useMaterial3: true)` tek başına |
| **Degrade** | "AI arayüzü" görünümü | `LinearGradient`, `RadialGradient`, `SweepGradient` |
| Cam efekti, bulanıklık, parlama | Aynı neden | `BackdropFilter`, `ImageFilter.blur`, renkli `BoxShadow` |
| Yapay zekâ çağrıştıran ikon ve görseller | Uygulama yapay zekâ kullanmıyor | `Icons.auto_awesome`, `Icons.smart_toy`, `Icons.psychology` |
| "Asistan" balonu, "Yapay zekâ", "AI", "akıllı öneri" ifadeleri | Aynı neden; tıbbi sınır | "AI destekli takip" |
| Neon ve doygun renkler | Göz yorar | `Colors.cyanAccent` |
| Kırmızı alarm rengi, sağlık değerini renklendirmek | Kaygı yaratır; değerler yorumlanmaz | Tansiyonu kırmızı/yeşil göstermek |
| Arayüzde emoji ikon | Tutarsız | "🤰 Haftan" |
| **Kil'i süs için kullanmak** | Kil yalnızca "şimdi/bugün" içindir | Bir kartı öne çıkarmak için `clay` |

## 5. Ekran örnekleri

Her ekranın tam görüntüsü ve notları: [yeni-tasarim/ekranlar/](yeni-tasarim/ekranlar/) ve [yeni-tasarim/README.md](yeni-tasarim/README.md). Geçiş planı: [planlar/yeni-tasarim/plan.md](../planlar/yeni-tasarim/plan.md) (belirteçler §4). Uygulanan hâlin PNG'lerle farkları: [yeni-tasarim/fark-listesi.md](yeni-tasarim/fark-listesi.md) (YT.K).

**Son hâl (YT.K, 2026-11-30):**

- Kart ve ikon kutusu rengi yalnızca `tone` ile verilir (`AppCardTone`, `IconBadgeTone`); `color` parametresi kaldırıldı (YT11).
- Ölçüm değeri alanı `BigValueField` (Fraunces 48, `deep`, renklendirme yok).
- Koyu kart üstündeki düğmeler: ana düğme beyaz zemin + `deep` yazı; ikincil düğme saydam + yarı saydam beyaz kenarlık (tehlike işaretleri, acil kart, uyarı anı).
- Geri sayım ve uyarı ekranında halka `peach`; kırmızı kullanılmaz.
- Dolgulu ikon yalnızca seçili durumu anlatır (isimlerde yıldız); geri kalan ikonlar outlined.
- Kullanıcının adına Türkçe ek eklenmez: "Mehmet kişisini ara", "Şimdi yaz: Mehmet".
- Ekran metinleri koddan gelir; PNG metinleri örnektir.

## 6. Kontrol

- `/verify` komutu `lib/` altında şunları arar ve bulursa FAIL verir: `Colors.(purple|deepPurple|indigo|pink|purpleAccent|deepPurpleAccent|indigoAccent|pinkAccent)`, `fromSeed`, `Gradient(`, `BackdropFilter`, `ImageFilter.blur`, `Icons.auto_awesome`, `Icons.smart_toy`, `Icons.psychology`, `theme.dart` dışında `Color(0x`.
- Görünüm PR'larında gözden geçirici bu belgenin §4 tablosunu kontrol eder ve ekran görüntüsü ister.
