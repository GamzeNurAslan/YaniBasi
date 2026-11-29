# BT7.H5 — Health Connect gerçek telefon denemesi

> Durum: Kilo aktarımı gerçek Health Connect ile baştan sona geçti. Tansiyon,
> kan şekeri ve nabız bu telefonda Samsung Health'e elle girilemediği için
> telefonda denenmedi; bu üç tür otomatik testlerle doğrulandı.

## Ortam

- Tarih: 2026-11-29 · Deneyen: Büşra Tıraş
- Cihaz: **Samsung SM-A245F (Galaxy A24) · Android 16**; Health Connect sistemin içinde
- Derleme: `flutter run --release -d R68W90294PY --dart-define-from-file=.env.local.json`
- Kod: `feature/bt7-health-connect` (`3a642a8`, BT7.H4; `main` `88c7949` üstünde)
- Veritabanı: **yerel Supabase**, telefona USB üzerinden `adb reverse tcp:54321 tcp:54321`
- Hesap: `ayse.demo@example.com` (yerel seed, rıza v2)
- Veri kaynağı: gerçek Health Connect (`HEALTH_SOURCE` verilmedi; ekranda "Prototip" notu yok)
- Health Connect'e veri: Samsung Health'e elle **uydurma** kilo, 67,3 kg

## Sonuçlar

| # | Adım | Beklenen | Sonuç |
|---|---|---|---|
| 1 | Takip → "Health Connect'ten aktar" → **Kayıtları oku** | Health Connect izin ekranı; okuma izinleri | Geçti: izin ekranı açıldı, izinler verildi |
| 2 | Liste | Kilo çipi; 67,3 kg, kaynak Samsung Health; "Prototip" notu yok | Geçti |
| 3 | **Seçilenleri ekle (1)** | "1 kayıt eklendi."; kilo ölçüm listesinde | Geçti |
| 4 | Tekrar **Kayıtları oku** | Kayıt soluk, "Zaten eklendi", yeniden eklenemez | Geçti |
| 5 | Ayarlar → Health Connect → Yanıbaşı izinleri kapatıldı → **Kayıtları oku** | İzin ekranı yeniden; reddedince "Okuma izni verilmedi…", çökme yok | Geçti |
| 6 | Randevu hatırlatması (`FlutterFragmentActivity` sonrası) | Bildirim gelir | Geçti |
| 7 | Rapor önizleme → **Paylaş** | Paylaşım menüsü açılır | Geçti |
| 8 | Tehlike işaretleri → **112'yi ara** | Arama ekranı numara yazılı açılır (arama başlatılmadı) | Geçti |

## Telefonda denenemeyenler

| Tür | Neden | Yerine doğrulama |
|---|---|---|
| Tansiyon | Samsung Health bu cihazda yalnızca kilo ve boy için elle girişe izin veriyor | `health_import_test.dart` (sistolik/diyastolik kayıt kimliğiyle eşleşmesi, yarım kayıt, aralık), `health_import_route_test.dart` |
| Kan şekeri | Aynı | `health_import_test.dart` (mg/dL yuvarlama, aralık), `health_import_route_test.dart` (koşul seçilmeden ekleme kapalı) |
| Nabız | Aynı; cihazda nabız sensörü de yok | `health_import_test.dart` (dinlenme ve tek örnekli kayıt, seri alınmaz), `health_import_route_test.dart` |

Bu üç tür için `health` 13.3.2'nin Android kodu okundu (ADR-007 "Health Connect davranışı"); gerçek bir tansiyon aleti, glukometre ya da saatin yazdığı kayıtla deneme yapılmadı. Sunumda bu sınır söylenmeli.

## Denenmeyen ölçüt

- Health Connect izin ekranındaki "gizlilik politikası" bağlantısının Yanıbaşı gizlilik ekranını açması (BT7.H3) bu denemede raporlanmadı; açık.

## Bilinen konu

- Derlemede `health` paketi için Kotlin Gradle Plugin (KGP) uyarısı çıkıyor ("upgrade to a version that supports Built-in Kotlin"). Derlemeyi ve çalışmayı etkilemedi. Paket 13.3.2'de sabit (14.0.0 `compileSdk 37` istiyor; Flutter 3.47.7'de 36). Flutter sürümü yükseltilirse yeniden bakılmalı.
