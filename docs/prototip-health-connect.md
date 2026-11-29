# Health Connect aktarımı (BT7.H4)

- **Durum:** `main`'de. İlk prototip yalnızca kilo okuyordu (M7.11, #206); BT7.H4 dört türe genişletti. Kapsam kararı: [Q17](open-questions.md), [ADR-007](adr/ADR-007-external-integrations.md) "Health Connect davranışı". Kararın kaynağı: ders hocası isteği (2026-11-28).
- **Gerçek telefonda deneme:** BT7.H5 (`docs/test-kayitlari/health-connect.md`).

## Akış

Takip → indirme simgesi ("Health Connect'ten aktar", `/takip/aktar`) → "Kayıtları oku" → izin (yalnızca okuma) → tür çipleri ve liste → seçim (kan şekerinde ölçüm koşulu) → "Seçilenleri ekle (N)" → `MeasurementRepository.importFromHealthConnect` → `health_measurements` (`source = 'health_connect'`, `external_id = <tür>:<kayıt kimliği>`).

- Kullanıcı seçmeden hiçbir şey kaydedilmez. Arka plan okuması yok, Health Connect'e yazılmaz.
- Son 30 gün (gebelik başlangıcından önce değil).
- Elle girişin aralıkları geçerli (`measurement_limits.dart`); aralık dışı kayıt listede soluk, seçilemez.
- Tekrar veritabanında önlenir (`unique (user_id, source, external_id)`, BT7.H1). Daha önce aktarılanlar "Zaten eklendi" diye soluk görünür.
- Gizlilik ekranı: `/gizlilik/health-connect` (BT7.H3); Health Connect izin ekranındaki bağlantı da bunu açar.

## Türler

| Tür | Health Connect | Kural |
|---|---|---|
| Kilo | `WEIGHT` (kg) | İki ondalık |
| Tansiyon | `BLOOD_PRESSURE_SYSTOLIC` + `_DIASTOLIC` (paket tek kaydı ikiye böler) | Aynı kayıt kimliğiyle eşleşir; yarım kayıt alınmaz; nabız boş |
| Kan şekeri | `BLOOD_GLUCOSE` (mg/dL, paket çevirir) | Tam sayı; ölçüm koşulunu kullanıcı seçer (paket vermiyor) |
| Nabız | `RESTING_HEART_RATE`, `HEART_RATE` | Dinlenme nabzı ve tek örnekli kayıtlar; çok örnekli seriler (saatin sürekli takibi) aktarılmaz, ortalama üretilmez |

İzinler (manifest, `health_permissions_test.dart` denetler): `READ_WEIGHT`, `READ_BLOOD_PRESSURE`, `READ_BLOOD_GLUCOSE`, `READ_HEART_RATE`, `READ_RESTING_HEART_RATE`.

## Veri kaynağı

| Kaynak | Ne zaman |
|---|---|
| `DeviceHealthConnectDataSource` (`health` 13.3.2) | **Varsayılan** |
| `FakeHealthConnectDataSource` | `--dart-define=HEALTH_SOURCE=fake` (emülatör, demo yedeği) ve testler; ekranda "Prototip: gösterilen değerler uydurmadır." |

Gerçek kaynakla denerken telefona yalnızca **uydurma** değer gir (öğrenci projesi, Q5).

## Android

`minSdk` 26, `MainActivity` → `FlutterFragmentActivity` (M7.11). `health` 14.0.0 `compileSdk 37` istiyor, Flutter 3.47.7'nin varsayılanı 36; bu yüzden 13.3.2. Derlemede paketin eski Kotlin eklentisi için uyarı çıkar, derleme geçer.

## Sınırlamalar

- Kullanıcı izinlerin bir kısmını verirse okuma "izin verilmedi" sayılır; bütün okuma izinleri birlikte istenir.
- Sunumdaki "akıllı saat uyarısı" (YT-S) bu işin parçası değildir; ayrı karar.
