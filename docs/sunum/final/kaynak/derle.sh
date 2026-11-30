#!/usr/bin/env sh
# Sunumu tek HTML dosyasında birleştirir. Kullanım: sh docs/sunum/final/kaynak/derle.sh
# Slayt sırası aşağıdaki listededir; listede olmayan slayt dosyaları (kurtarici-*, rapor-giris,
# rapor-guvenlik, hazirlik, kalite, teslim, sinirlar, ekip, yolculuk, demo) Meyrem'in isteğiyle çıkarıldı.
# `src="gorsel/<ad>.png"` görselleri tek dosya olsun diye data URI olarak gömülür (perl, MIME::Base64).
set -e
cd "$(dirname "$0")"
out=../Yanibasi-Final-Sunumu.html
{
  cat viewer-head.html
  cat deck.css
  printf '</style>\n</head>\n<body>\n<div id="stage">\n'
  for s in cover ekip-isler rakamlar randevu hatirlatma rapor-akis araclar-takip araclar-gunluk saglik-aktarma arayuz guvenlik uctan-uca yol-haritasi kapanis; do
    cat "slides/$s.html"
  done
  cat viewer-tail.html
} | perl -MMIME::Base64 -pe 's{src="(gorsel/[A-Za-z0-9._-]+\.png)"}{ open my $h, "<:raw", $1 or die "$1: $!"; local $/; my $d = encode_base64(<$h>, ""); close $h; qq{src="data:image/png;base64,$d"} }ge' > "$out"
echo "Yazıldı: $out"
