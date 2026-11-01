# Log ve hata mesajı denetimi (M3.2)

Tarih: 2026-11-01 · Dal: `chore/m3-log-denetimi` · Kapsam: `lib/` (BT3.3 sonrası `main`)
Kural: [security-and-privacy §12](../security-and-privacy.md#12-hata-mesajları-ve-loglar), `.claude/CLAUDE.md` kural 6.

## Yöntem

| # | Komut / kontrol | Sonuç |
|---|---|---|
| 1 | `git grep -nE "print\(\|debugPrint\(\|log\(" -- lib` | `print`/`debugPrint` yok. Tek gerçek log: `app_failure.dart:100` (aşağıda). Diğer eşleşmeler `AlertDialog(` gürültüsü. |
| 2 | `git grep -nE "toString\(\)\|\$e\b\|\$error\|\.message" -- lib/features lib/core` | Kullanıcıya ham hata gösteren yer yok. `toString()` eşleşmeleri tarih/sayı biçimlendirme (`calendar_date.dart`, `measurement_form_view.dart`). |
| 3 | `Supabase.initialize` çağrısı | **Bulgu B1** (aşağıda). |
| 4 | `AppFailure` ve `mapAuthException` mesajları | Hepsi sabit Türkçe metin; SQL, tablo adı, kod, sunucu mesajı yok. `auth_error_mapper.dart` `e.message` kullanmıyor. |
| 5 | `analysis_options.yaml` | `flutter_lints` dahil, `avoid_print` kapatılmamış. |
| 6 | Hata gösteren her ekran | Tümü `userMessageOf(error)` kullanıyor (`async_value_view`, sign_in/up, consent, onboarding, pregnancy_edit, measurement_form/list, profile, password_reset). |

## Bulgular

| ID | Dosya:satır | Önem | Sorun | Durum |
|---|---|---|---|---|
| B1 | `lib/app/bootstrap.dart:23` | Orta | `Supabase.initialize` `debug` verilmediğinde `kDebugMode` değerini alır (supabase_flutter 2.18.3); debug derlemede paket logları `debugPrint` ile konsola yazılır. | **Düzeltildi:** `debug: false`. |
| B2 | `lib/core/errors/app_failure.dart:100` | Düşük | `developer.log('${failure.runtimeType} code=$code')` yalnızca `kDebugMode`'da ve yalnızca hata türü ile SQLSTATE kodu yazar; mesaj, tablo, değer, kimlik yok. | Kabul edildi, değişiklik yok. |

Açık kritik veya yüksek bulgu yok. Başka alanın sahibine açılacak issue yok.

## Regresyon testi

`test/unit/security/log_rules_test.dart`: `lib/` altında `print`/`debugPrint` yok; `developer.log` yalnızca `app_failure.dart` içinde ve `kDebugMode` korumalı; `Supabase.initialize` `debug: false` içerir; `presentation/` altında `$e`, `$error`, `e.toString()` yok.

## Sınırlar

- Statik tarama; çalışma zamanında üçüncü taraf paketlerin (ör. `go_router` debug logları) ne yazdığı denenmedi.
- Bildirim içeriği ve PDF logları ilgili görevlerde (M4.2, M5.1) ayrıca denetlenir.
