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

> **2026-11-29: Yeni tasarım onaylandı.** Geçiş planı: `docs/planlar/yeni-tasarim/plan.md`, tasarım: `docs/ui/yeni-tasarim/`. YT1 birleşene kadar kod aşağıdaki eski paletle çalışır; YT işlerinde plan §4 geçerlidir.

Tek kaynak: `docs/ui/tasarim-kurallari.md`. Uygulamanın hissi: **sakin, sıcak, yumuşak**; gebelik sürecindeki birini yormayan düz renkler.

## Palet (yalnızca bunlar)

`AppColors.primary #407C87` (petrol) · `rose #89687D` (gül kurusu, az kullanılır) · `peach #FCD8CC` · `aqua #A7E0E9` · `seafoam #A5DBDD` · `mist #EEF1F6` · `paper #F7F3EE` (açık bej iç kutu) · `butter #FBEBC0` (sıcak kart) · `deep #1F3A40` (başlık) · `stone #E1DDD2` (kenarlık) · `pebble #BFBBAF` (devre dışı, **metin değil**) · `ink #555A54` (bütün metin) · `error #9C4A3F` (yalnızca form hatası). `white #FFFFFF`: sayfa zemini ve `primary` / `rose` / `error` dolgu üstündeki metin.

## Yasak

- Mor, eflatun, lavanta, indigo, menekşe tonları (`rose` dışında): `Colors.purple`, `deepPurple`, `indigo`, `pink` ve benzeri hex değerleri.
- `ColorScheme.fromSeed` ve colorScheme'siz `ThemeData()` (Material'ın varsayılan morunu getirir). Tema açık `ColorScheme(...)` ile kurulur, `surfaceTint: Colors.transparent`.
- Degrade (`LinearGradient`, `RadialGradient`, `SweepGradient`), `BackdropFilter`, bulanıklık, renkli veya parlayan gölge.
- Yapay zekâ çağrıştıran her şey: `Icons.auto_awesome`, `Icons.smart_toy`, `Icons.psychology`, robot/beyin/sihirli değnek görseli, "asistan" sohbet balonu, "AI", "yapay zekâ", "akıllı öneri" ifadeleri.
- Neon/doygun renkler, kırmızı alarm rengi, sağlık değerlerini renkle yorumlamak, arayüzde emoji ikon.

## Biçim

Köşe: kart 20, alan/buton 14. Gölge yok veya `elevation: 1`. Boşluk 8'in katları, ekran kenarı 20. Gövde metni 16 sp; 1.3 yazı ölçeğinde taşma yok. Outlined ikonlar. Dokunma alanı en az 48 dp. Her ekranda yükleniyor / boş / hata / veri durumu.
