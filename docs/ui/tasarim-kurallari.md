# Tasarım Kuralları

- **Durum:** Accepted (2026-10-18; 2026-11-24: renkli kartlar, koyu başlık tonu `deep`, `butter`, ikon rozeti; zemin ve kart rengi 2026-11-22'de güncellendi: krem yerine beyaz zemin, bej kart — karar: Meyrem, "uygulama karartıcı duruyor"). Bu belge renk, biçim ve görsel dil için **tek kaynaktır**.
- **Sahibi:** Büşra Yaşar (tema ve bileşenler). Her ekran PR'ında gözden geçirici bu belgeye göre kontrol eder; `/verify` komutu yasaklı kalıpları otomatik arar.
- **Amaç:** Uygulama, gebelik sürecindeki birine **sakin, sıcak ve güven veren** bir his vermeli. Göz yormayan, yumuşak, düz (flat) renkler; bol boşluk; net ve kısa metin.

---

## 1. Palet

Kodda renkler **yalnızca** `lib/app/theme.dart` içindeki `AppColors` sabitlerinden ve `Theme.of(context).colorScheme` rollerinden kullanılır. Başka hiçbir dosyada `Color(0x…)` veya `Colors.<renk>` yazılmaz (`Colors.transparent` hariç).

### Ana palet

| Sabit (`AppColors.`) | Hex | Ad | Kullanım |
|---|---|---|---|
| `primary` | `#407C87` | Petrol | Ana eylem butonları, seçili sekme, ilerleme çubuğu, büyük/kalın vurgu metni, ikonlar |
| `rose` | `#89687D` | Gül kurusu | İkincil vurgu; **az** kullanılır (ör. gebelik kartındaki hafta rozeti, ikincil dolgu buton) |
| `peach` | `#FCD8CC` | Şeftali | Sıcak kart zemini (gebelik kartı), uyarı kutusu zemini |
| `white` | `#FFFFFF` | Beyaz | Sayfa zemini (`scaffoldBackgroundColor`, `surface`); `primary`, `rose` ve `error` dolgular üzerindeki metin |
| `aqua` | `#A7E0E9` | Açık su | Bilgi kutusu zemini, takvimde "bu hafta" zemini |
| `seafoam` | `#A5DBDD` | Deniz köpüğü | Seçili çip zemini, `primaryContainer` |
| `butter` | `#FBEBC0` | Tereyağı | Sıcak kart zemini (randevu kartı); `ink` ile kontrast ≈ 5.9 |
| `mist` | `#EEF1F6` | Sis | Giriş alanı dolgusu, ikincil yüzey |

### Yumuşak tonlar

| Sabit | Hex | Ad | Kullanım |
|---|---|---|---|
| `paper` | `#F7F3EE` | Açık bej | İç kutu ve diyalog zemini (2026-11-24: `#EDE5DA` çok koyu ve kremsi göründüğü için açıldı) |
| `stone` | `#E1DDD2` | Taş | Kenarlık, ayırıcı çizgi |
| `pebble` | `#BFBBAF` | Çakıl | Devre dışı öğe, pasif ikon, boş ilerleme izi. **Metin rengi olarak kullanılmaz** |
| `ink` | `#555A54` | Mürekkep | Gövde metni, ikonlar |
| `deep` | `#1F3A40` | Koyu petrol | Başlıklar (`headlineMedium/Small`, `titleLarge/Medium`); beyaz üstünde ≈ 12:1, pastel kartlar üstünde ≥ 9:1 |

### Tek ek renk: hata

| Sabit | Hex | Kullanım |
|---|---|---|
| `error` | `#9C4A3F` | Yalnızca form hata metni ve hatalı alanın kenarı. Paletteki tonlarla uyumlu, yumuşak bir kiremit. Kırmızı/alarm rengi **kullanılmaz** |

Beyaz (`#FFFFFF`) sayfa zemini ve `primary`, `rose`, `error` dolgular **üzerindeki metin** için kullanılır. Krem (`#FFF7EC`) 2026-11-22'de kaldırıldı.

### Kontrast (WCAG AA, hesaplandı)

| Metin / zemin | Oran | Sonuç |
|---|---|---|
| `ink` / beyaz, `paper`, `mist` | 5.7–7.1 | Her boyutta metin ✓ |
| `ink` / `peach`, `aqua`, `seafoam`, `stone` | 4.6–5.3 | Her boyutta metin ✓ |
| Beyaz / `primary` | 4.72 | Buton metni ✓ |
| Beyaz / `rose` | 4.84 | Buton metni ✓ |
| `error` / beyaz | 6.06 | Hata metni ✓ |
| `primary` / beyaz | 4.72 | Her boyutta metin ✓ |
| `primary` / `paper` | 3.78 | Yalnızca **büyük** (≥ 18 sp) veya **kalın** (≥ 14 sp) metin ve ikon |
| `pebble` / beyaz | 1.92 | Metin ✗, yalnızca süsleme |

## 2. `ColorScheme` (Material 3)

`ColorScheme.fromSeed` **kullanılmaz**: tohum renkten türetilen `tertiary` ve yüzey tonları paletin dışına (çoğunlukla mor-mavi tonlara) kayar. Tema, bütün rolleri açıkça yazan `ColorScheme(...)` kurucusuyla kurulur:

| Rol | Renk | Rol | Renk |
|---|---|---|---|
| `primary` | `primary` | `onPrimary` | beyaz |
| `primaryContainer` | `seafoam` | `onPrimaryContainer` | `ink` |
| `secondary` | `rose` | `onSecondary` | beyaz |
| `secondaryContainer` | `peach` | `onSecondaryContainer` | `ink` |
| `tertiary` | `primary` | `onTertiary` | beyaz |
| `tertiaryContainer` | `aqua` | `onTertiaryContainer` | `ink` |
| `error` | `error` | `onError` | beyaz |
| `errorContainer` | `peach` | `onErrorContainer` | `ink` |
| `surface` | beyaz | `onSurface` | `ink` |
| `surfaceContainerLowest` | beyaz | `surfaceContainerLow` | `paper` |
| `surfaceContainer` | `paper` | `surfaceContainerHigh` | `mist` |
| `surfaceContainerHighest` | `stone` | `onSurfaceVariant` | `ink` |
| `outline` | `pebble` | `outlineVariant` | `stone` |
| `surfaceTint` | `Colors.transparent` | `shadow` | `ink` |
| `inverseSurface` | `ink` | `onInverseSurface` | beyaz |
| `inversePrimary` | `seafoam` | `scrim` | `ink` |

`surfaceTint` saydam yapılır; böylece Material 3'ün yükseltilmiş yüzeylere bindirdiği renk tonu (çoğunlukla morumsu) oluşmaz.

## 3. Biçim

- **Köşeler:** kartlar ve diyaloglar 20, giriş alanları ve butonlar 14, çipler tam yuvarlak.
- **Gölge:** yok ya da en fazla `elevation: 1`. Ayrım kenarlık (`stone`) ve zemin farkıyla yapılır.
- **Boşluk:** 8'in katları (8, 16, 24, 32). Ekran kenar boşluğu 20.
- **Yazı:** sistem yazı tipi (Roboto). Gövde 16 sp, satır yüksekliği 1.4; başlıklar en fazla `FontWeight.w600`. Yazı ölçeği 1.3'te taşma olmaz.
- **İkonlar:** Material **outlined** ikonlar, `ink` veya `primary` renginde.
- **Dokunma alanı:** en az 48×48 dp.
- **Durum bildirimi:** renk tek başına anlam taşımaz; her durumda metin veya ikon da vardır.

## 4. Yasaklar

| Yasak | Neden | Örnek (yapma) |
|---|---|---|
| **Mor, eflatun, lavanta, indigo, menekşe** tonları (`rose` dışında) | Yapay zekâ ürünü görünümü; sakinlik hissini bozar | `Colors.purple`, `Colors.deepPurple`, `Colors.indigo`, `Color(0xFFE9E1F0)` |
| `ColorScheme.fromSeed`, renk şeması verilmemiş `ThemeData()` | Material'ın varsayılan mor tonlarını getirir | `ThemeData(useMaterial3: true)` tek başına |
| **Degrade** (gradient) | "AI arayüzü" görünümü, göz yorar | `LinearGradient`, `RadialGradient`, `SweepGradient` |
| Cam efekti, bulanıklık, parlama | Aynı neden | `BackdropFilter`, `ImageFilter.blur`, renkli `BoxShadow` |
| Yapay zekâ çağrıştıran ikon ve görseller | Uygulama yapay zekâ kullanmıyor; yanıltıcı | `Icons.auto_awesome` (✨), `Icons.smart_toy`, `Icons.psychology`, robot/beyin/sihirli değnek görselleri, 3B "blob" çizimleri |
| "Asistan" sohbet balonu arayüzü, "Yapay zekâ", "AI", "akıllı öneri" ifadeleri | Aynı neden; ayrıca tıbbi sınır ([content-strategy §5](../content-strategy.md#5-tıbbi-sınırlar)) | "AI destekli takip" |
| Neon ve doygun renkler, koyu-neon zemin | Göz yorar | `Colors.cyanAccent`, siyah zemin + parlak vurgu |
| Kırmızı alarm rengi, değer renklendirme | Kaygı yaratır; değerler yorumlanmaz | Tansiyonu kırmızı/yeşil göstermek |
| Arayüzde emoji ikon | Tutarsız ve ciddiyetsiz | "🤰 Haftan" |

## 5. Ekran örnekleri

- **Ana sayfa:** beyaz zemin; üstte "Merhaba, Ayşe" (`ink`); gebelik kartı `peach` zeminli, hafta rozeti `rose`, ilerleme çubuğu `primary` üstünde `stone` iz; diğer kartlar `paper` + `stone` kenarlık.
- **Formlar:** alanlar `mist` dolgulu, odakta `primary` kenarlık, hata `error` metin + kenar; ana buton `primary` dolgu + beyaz metin, ikincil buton kenarlıklı.
- **Bilgi ve uyarı kutuları:** bilgi `aqua`, uyarı `peach` zemin; ikon + `ink` metin. Sorumluluk notları küçük `ink` metin.
- **Alt gezinme:** `paper` zemin, seçili sekmede `seafoam` gösterge + `primary` ikon.

## 6. Kontrol

- `/verify` komutu `lib/` altında şunları arar ve bulursa FAIL verir: `Colors.(purple|deepPurple|indigo|pink|purpleAccent|deepPurpleAccent|indigoAccent|pinkAccent)`, `fromSeed`, `Gradient(`, `BackdropFilter`, `ImageFilter.blur`, `Icons.auto_awesome`, `Icons.smart_toy`, `Icons.psychology`, `theme.dart` dışında `Color(0x`.
- Görünüm PR'larında gözden geçirici bu belgenin §4 tablosunu kontrol eder ve ekran görüntüsü ister.
