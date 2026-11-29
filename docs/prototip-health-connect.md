# Prototip: Health Connect'ten kilo okuma

- **Dal:** `feat/health-connect-prototype`. **`main`'e birleştirilmez**; Büşra Tıraş'ın isteğiyle hazırlanmış bir denemedir.
- **Kapsam:** [mvp-scope](mvp-scope.md) sağlık platformlarından otomatik veri almayı kapsam dışı sayar. Birleştirmek için önce Meyrem ve Gamze'nin kapsam kararı gerekir.

## Akış

Takip → indirme simgesi ("Kilo aktar") → "Kiloları oku" → seçim → "Seçilenleri ekle" → `MeasurementRepository.create` → `health_measurements` (`type = 'weight'`).

- Yeni tablo, kolon ya da migration yok; RLS ve `user_id` davranışı değişmedi.
- Kullanıcı onaylamadan hiçbir şey kaydedilmez. Arka plan okuması yok.
- Son 30 gün (gebelik başlangıcından önce değil), 20–300 kg. Aynı dakikada aynı kiloya sahip kayıt tekrar eklenmez.
- Kaynak bilgisi `note` alanında: "Health Connect'ten aktarıldı".

## Veri kaynağı

| Kaynak | Ne zaman |
|---|---|
| `FakeHealthConnectDataSource` | Varsayılan. Uydurma üç kilo; ekranda belirtilir |
| `DeviceHealthConnectDataSource` (`health` 13.3.2) | Yalnızca `--dart-define=HEALTH_SOURCE=health_connect` |

Gerçek kaynakla denerken telefona yalnızca **uydurma** kilo gir.

## Android değişiklikleri

`minSdk` 24 → 26 (Android 8'in altı desteklenmez), `MainActivity` → `FlutterFragmentActivity`, yalnızca `READ_WEIGHT` izni.

`health` 14.0.0 yerine 13.3.2: 14.0.0 `compileSdk 37` istiyor, Flutter 3.47.7'nin varsayılanı 36. Debug APK 13.3.2 ile derlendi; Flutter, paketin eski Kotlin eklentisini kullandığı için ileride derlenmeyebileceği uyarısını veriyor.

## Birleştirmeden önce gerekenler

1. Kapsam kararı ve ADR-007 güncellemesi.
2. Rıza metnine yeni veri kaynağı, yeni rıza sürümü.
3. Android'in izin gerekçesi bağlantısı şimdilik uygulamayı açıyor; ayrı bir gizlilik ekranı gerekir.
4. Tekrar denetimi uygulamada; kesin garanti için `source` + `external_id` ve benzersizlik kısıtı (migration).
5. Gerçek telefonda deneme. Bu dalda yapılmadı.
