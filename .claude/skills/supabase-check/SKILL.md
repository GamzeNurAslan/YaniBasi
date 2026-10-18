---
name: supabase-check
description: Supabase'e dokunan her değişiklik için zorunlu doğrulama — migration yerelde baştan uygulanıyor mu, pgTAP yeşil mi, repository'deki kolon adları migration'la birebir aynı mı, gerçek bir istek yerel veritabanında gerçekten okuyup yazıyor mu ve (main'e birleşmişse) bulutta uygulanmış mı. verify tarafından çağrılır. Kod yazmaz.
argument-hint: "(boş = mevcut dal) | <tablo adı>"
---

# /supabase-check — testler yeşil, ama gerçekten çalışıyor mu?

Argüman: `$ARGUMENTS`

## Neden var

Widget ve controller testleri fake repository kullanır. Kolon adı yazım hatası (`measured_at` yerine `measuredAt`), eksik GRANT veya RLS yüzünden sessizce 0 satır dönen bir sorgu **bütün testler yeşilken** üretimde bozuk olabilir. RLS açıkken eksik yetki bazen hata değil **boş sonuç** döndürür. Bu skill o boşluğu kapatır.

## Ne zaman zorunlu

- `supabase/migrations/` veya `supabase/tests/` değişti, ya da
- `lib/features/*/data/*_repository.dart` içinde bir Supabase çağrısı eklendi/değişti (tablo, kolon listesi, filtre, yazılan alanlar).

İkisi de yoksa "N/A: Supabase'e dokunan değişiklik yok" yaz.

## Adımlar

1. **Yerel şema baştan kuruluyor mu?** `supabase db reset` → hatasız. Docker/CLI yoksa bunu açıkça yaz ve sonucu **INCONCLUSIVE** say; PASS deme.
2. **pgTAP:** `supabase test db` → bütün dosyalar yeşil.
3. **Kolon eşleşmesi (statik):** her değişen repository için `_columns` sabitindeki ve `insert/update` gövdelerindeki her kolon adını, ilgili `*_create_<tablo>.sql` dosyasındaki kolonlarla karşılaştır. Migration'da olmayan kolon = FAIL. `select('*')` = FAIL ([kod-kaliplari §4](../../../docs/kod-kaliplari.md#4-repository)). `user_id` gönderiliyorsa = FAIL.
4. **Yetki var mı:** tablo yeni ise `*_rls_<tablo>.sql` migration'ı var mı? Yoksa tablo kilitlidir; repository'yi kullanan ekran gerçek veritabanında `42501` alır — bu görevin bağımlılığı (Meyrem'in RLS görevi) eksik demektir. FAIL ve nedenini yaz.
5. **Gerçek istek (yerel):** uygulamayı `flutter run --dart-define-from-file=.env.local.json` ile çalıştırıp değişen akışı bir kez dene **ya da** `/authz-test`'teki `curl.exe` kalıbıyla bir test kullanıcısının token'ıyla değişen tabloya bir `insert` ve bir `select` at. Yazılan satırın Studio'da (`http://127.0.0.1:54323`) göründüğünü kontrol et. Kanıtı (maskelenmiş) rapora yaz.
6. **Bulut (yalnızca ilgili migration `main`'e birleştiyse):** `supabase migration list --linked` → yerel ve uzak sütunları aynı mı? Değilse buluta uygulamak **Büşra Tıraş'ın** işidir (BT1.6 prosedürü, yalnızca `main`'den); sen `db push` yapma, ona bildir.
7. **Temizlik:** oluşturduğun test kullanıcılarını sil veya `supabase db reset`.

## Rapor

| Kontrol | Sonuç | Kanıt |
|---|---|---|
| db reset | PASS/FAIL/INCONCLUSIVE | |
| test db | | `N/N` |
| Kolon eşleşmesi | | dosya:satır |
| Yetki migration'ı | | |
| Gerçek istek | | maskelenmiş istek/yanıt |
| Bulut | PASS/FAIL/N/A | |

## Kural

Kod yazmaz, düzeltmez; bulguyu ve sahibini raporlar. Bulut veritabanına yazma yapmaz.
