---
name: Tasarım kuralları
paths:
  - "lib/app/theme.dart"
  - "lib/app/app_shell.dart"
  - "lib/core/widgets/**"
  - "lib/**/presentation/**"
  - "docs/ui/**"
---

# Tasarım

> **2026-11-29: Yeni tasarım v1.3 (YT1).** Tasarım: `docs/ui/yeni-tasarim/`, geçiş planı: `docs/planlar/yeni-tasarim/plan.md`.

Tek kaynak: `docs/ui/tasarim-kurallari.md`. Uygulamanın hissi: **sakin, sıcak, yumuşak**; gebelik sürecindeki birini yormayan düz renkler.

## Palet (yalnızca bunlar)

`AppColors.primary #2F5D50` (çam) · `primaryDark #21443A` · `seafoam #DFEAE4` (çam açığı) · `clay #A85C24` (kil: **yalnızca "şimdi/bugün"**) · `peach #F5E4DA` (ten) · `aqua #E0EBEF` (gök) · `butter #F9E3C3` (bal) · `canvas #FBFAF7` (sayfa zemini) · `white` (kart) · `paper`/`mist #F3EFE8` (kum) · `stone #E8E3DA` (kenarlık) · `pebble #D3CCBF` (**metin değil**) · `deep #1D2624` (başlık ve sağlık değerleri) · `ink #3D4643` (gövde) · `muted #5F6763` (yardımcı metin) · `error #A8323E` / `errorSoft #F8E1E3` (yalnızca form hatası).

## Yasak

- Mor, eflatun, lavanta, indigo, menekşe tonları: `Colors.purple`, `deepPurple`, `indigo`, `pink` ve benzeri hex değerleri.
- `ColorScheme.fromSeed` ve colorScheme'siz `ThemeData()`. Tema açık `ColorScheme(...)` ile kurulur, `surfaceTint: Colors.transparent`.
- Degrade (`LinearGradient`, `RadialGradient`, `SweepGradient`), `BackdropFilter`, bulanıklık, renkli veya parlayan gölge.
- Yapay zekâ çağrıştıran her şey: `Icons.auto_awesome`, `Icons.smart_toy`, `Icons.psychology`, robot/beyin/sihirli değnek görseli, "asistan" balonu, "AI", "yapay zekâ", "akıllı öneri" ifadeleri.
- Neon renkler, kırmızı alarm rengi, sağlık değerlerini renkle yorumlamak, arayüzde emoji ikon, kil'i süs için kullanmak.

## Biçim

Yazı: başlık **Fraunces** (`w400`/`w600`, `w500` yok), gövde **DM Sans** 16 sp. Köşe: kart 24, alan 14, buton 16 (yükseklik 52). Gölge yok (ayrım `stone` kenarlık); FAB `elevation: 1`. Boşluk 4'ün katları, ekran kenarı 20. 1.3 yazı ölçeğinde taşma yok. Outlined ikonlar. Dokunma alanı en az 48 dp. Her ekranda yükleniyor / boş / hata / veri durumu.
