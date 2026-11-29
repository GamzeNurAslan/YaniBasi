#!/usr/bin/env sh
# Sunumu tek HTML dosyasında birleştirir. Kullanım: sh docs/sunum/final/kaynak/derle.sh
# Slayt sırası aşağıdaki listededir; listede olmayan slayt dosyaları (kurtarici-*, rapor-giris,
# rapor-guvenlik, hazirlik, kalite, teslim, sinirlar, ekip, yolculuk, demo) Meyrem'in isteğiyle çıkarıldı.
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
} > "$out"
echo "Yazıldı: $out"
