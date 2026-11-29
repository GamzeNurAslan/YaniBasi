---
gorev: YT6.1
sahip: busra-tiras (Meyrem'den devralındı, 2026-11-29)
dal: feature/yt6-araclar-1
oncelik: yüksek
threat_model: gerekmez (yalnızca görünüm; veri değişmedi)
test_katmanlari: [W]
---

# ATDD — YT6.1: Araçlar sekmesi ve doğuma hazırlık araçları

## Kabul ölçütleri
1. AC-1 (29): Sekme kökünde AppBar yok; `Eyebrow('<n>. hafta')` + "Araçlar". Koyu acil kartı: "Acil durumda tek dokunuş", "112'yi ara" ve yakın düğmesi yan yana; yakın yoksa "Yakınını ekle" (yakın ekranını açar). Uzun ad kesilir, tam metin ipucunda.
2. AC-2 (29): Gruplar: "Doğuma yaklaşırken" (kasılma geniş ten kart; tekme gök, nefes çam açığı yan yana), "Hazırlık" (hastane çantası, doğum planı, yakınımı ara), "Her gün" (su, rutin), "Kendin için" (bebek isimleri), "Bilgi" (tehlike işaretleri, doktor raporu). Hiçbir giriş kaybolmaz; gruba atanmamış bir giriş "Diğer"e düşer.
3. AC-3 (30): Üstte üç istatistik (Kasılma / Ort. süre / Ort. aralık; yoksa "-"), ortada `BigCircleButton` ("Kasılma başladı" / çalışırken canlı süre + "Kasılma bitti"), "Kasılmalar" listesi: süren kasılma kil noktayla "Kasılma sürüyor", bitenler soluk noktayla; "Sıfırla" ve not. Metinler ve `Key('contraction-live')` korunur.
4. AC-4 (31): Sayı 128 punto (yazı ölçeği 1,15'te sınırlı), "Tekme sayısı", süre kartı (`Key('kick-elapsed')`), `BigCircleButton(size: 168)` "Tekme", "Geri al" ikincil, "Sıfırla" metin düğmesi (soluk).
5. AC-5 (32): Çam zemin, açık durum çubuğu; kesikli halka içinde ten daire 0,56 ↔ 1,0; evre adı ve geri sayım; 4:4:6 oranlı üç çubuk; "Başla/Durdur" beyaz düğme; not. "Hareketi azalt" açıksa daire sabit.
6. AC-6: Sayılar renksiz (`deep`), yorum yok.

## Yapılmayanlar (plan gereği)
- Tekme zaman şeridi: model tekme zamanlarını tutmuyor (yalnızca sayı ve ilk tekme anı); model değiştirilmedi.
- Hastane çantası satırında ilerleme ve doğum planı satırında "N tercih": araç listesi veri okumuyor; bu satırlar başlık ve açıklamayla.
- Nefes ekranının açık kalması: grup 2'de yapıldı (aşağıda).
- Kasılmada "Sıfırla" AppBar eylemi değil, listenin altında ikincil düğme: durum görünümün içinde.

## Test eşlemesi
AC-1…AC-6: `test/widget/tools/tools_views_test.dart`, `local_tools_test.dart`, `test/widget/content/yt52_icerik_test.dart` (giriş satırları tam rota), `test/unit/tools/tools_domain_test.dart`. Görsel: 360 dp'de test ortamında çizilip PNG 29–32 ile karşılaştırıldı (emülatör yok).

## Grup 2
- **AC-7 Nefes ekranı açık kalır:** Nefes ekranı açıkken ekran kararmaz, çıkınca normale döner. Yeni paket ve izin yok: `MainActivity` `yanibasi/screen` kanalında `FLAG_KEEP_SCREEN_ON` koyar/kaldırır (`lib/core/platform/screen_awake.dart`). Kanal yoksa (test) sessizce geçer.
- Tekme zaman şeridi: grup 4'te yapıldı (aşağıda; onay Büşra Tıraş, 2026-11-29).

Test eşlemesi: AC-7 `flutter build apk --debug` + nefes ekranı testleri (kanal yokken hata yok). Gerçek cihazda elle denenecek.

## Grup 4 — Tekme zaman şeridi (onay: Büşra Tıraş, 2026-11-29)
- **AC-8:** Her tekmenin saati `KickCounterState.kicks` içinde, yalnızca telefonda (yerel depo) tutulur; sunucu, migration, RLS yok. Süre kartında yatay şerit: her tekme bir nokta, kil dikey çizgi "şimdi"; altta "Son tekme mm:ss önce". Ekran okuyucu "Zaman şeridi, N tekme".
- **AC-9 Eski kayıt:** `kicks` anahtarı olmayan kayıt sorunsuz açılır (sayı ve başlangıç korunur, saat listesi boş); devam edilen tekmelerin saati tutulur.

| Durum | Sonuç |
|---|---|
| `kicks` yok / liste değil | boş liste |
| Bozuk ya da başka güne ait saat | atılır, sayı korunur |
| Saatli tekme sayısı < sayı (eski kayıt) | geri al listeyi değiştirmez |
| 200'den fazla tekme | son 200 saat tutulur |

Test eşlemesi: `test/unit/tools/tools_domain_test.dart` ("tekme saatleri" grubu: eski kayıt, gidip gelme, bozuk/başka gün, geri al); `tools_views_test.dart` ("Zaman şeridi, 2 tekme").
