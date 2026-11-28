# GC7.2 — Release APK denemesi

> Durum: APK temiz fiziksel cihazda kuruldu; bulut demo bağlantısı ve E1–E8
> uygulama akışı başarıyla doğrulandı.

## Derleme bilgisi

- Tarih: 2026-11-28
- Kaynak: `origin/main` / `d860381` (`BT7.F1: Planda [x] işareti (#193)`)
- Dal: `chore/gc7-release-apk`
- Komut: `flutter clean && flutter build apk --release --dart-define-from-file=.env.demo.json`
- APK: `build/app/outputs/flutter-apk/app-release.apk`
- Boyut: 69.620.206 bayt (66,4 MB)
- SHA-256: `41eb007e1167fdc3e6ec06df8b1acc9efadc9084eb4b747571c769be9c01409e`
- İmza doğrulaması: APK Signature Scheme v2 doğrulandı.

> Not: Mevcut `android/app/build.gradle.kts` yapılandırması release varyantını
> geçici olarak Android debug sertifikasıyla imzalıyor. Bu APK kurulabilir;
> ancak kalıcı dağıtım için üretim keystore'u tanımlanmadan GitHub Release'e
> nihai paket olarak eklenmemelidir.

## Otomatik kontroller

- `flutter analyze` → sorun yok.
- `flutter test` → 741/741 geçti.

## Fiziksel cihaz ve bulut demo doğrulaması

- Cihaz / Android sürümü: **Redmi Note 13 Pro 5G · Android 14
  (UKQ1.231003.002)**.
- APK kurulumu: **Geçti** — temiz telefonda dosya üzerinden kuruldu ve açıldı.
- Bulut demo projesine bağlantı: **Geçti** — kayıt ve giriş işlemleri başarılı.

| Adım | İşlem | Sonuç |
| --- | --- | --- |
| E1 | A kayıt olur ve giriş yapar; gebelik formu açılır | Geçti |
| E2 | A gebelik bilgisini SAT ile kaydeder | Geçti |
| E3 | Ana sayfada hafta ve TDT görünür | Geçti — `30 hafta 1 gün` gösterildi |
| E4 | A kilo ve tansiyon ölçümü ekler | Geçti — `62,5 kg` ve `110/70 mmHg, nabız 72` listelendi |
| E5 | A randevu ve iki soru ekler | Geçti — `Kontrol` randevusunda iki soru görüntülendi |
| E6 | Uygulama yeniden başlatılır; oturum ve kayıtlar korunur | Geçti |
| E7 | A çıkış yapar; giriş ekranı açılır | Geçti |
| E8 | B giriş yapar; A verileri görünmez | Geçti — B için boş başlangıç formu açıldı |

## Açık dağıtım notu

Üretim imzalı bir GitHub Release hedefleniyorsa ekip tarafından saklanacak bir
keystore ile release imzalama yapılandırması ayrıca tanımlanmalıdır. Bu not,
cihazdaki GC7.2 kabul testlerinin sonucunu değiştirmez.
