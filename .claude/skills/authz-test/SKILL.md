---
name: authz-test
description: Kullanıcıya ait bir Supabase tablosu veya o tabloyu okuyan/yazan kod için saldırgan bakışıyla yetkilendirme matrisi çıkarır (başka kullanıcının verisi, anon erişim, sahiplik değiştirme, başkasının üst kaydına bağlanma) ve bunu yerel Supabase'de gerçek isteklerle doğrular. pgTAP testlerinin eksiksiz olup olmadığını R1–R16'ya göre denetler. Yalnızca yerel ortamda sonda atar; uygulama kodu yazmaz.
argument-hint: "<tablo adı> | <görev ID>"
---

# /authz-test — "başkasının verisini çekebiliyor muyum?"

Argüman: `$ARGUMENTS`

## Neden var

Birim ve widget testleri fake repository kullanır; fake her zaman "izin var" der. Yetkilendirme yalnızca **gerçek veritabanına, iki farklı kullanıcıyla** test edilince kanıtlanır. Bu projede bu iki yerde yapılır: pgTAP (`supabase/tests/database/`) ve yerel REST sondası.

## Matris — her kullanıcı tablosu için

En az iki kullanıcı (A, B) ve anon gerekir. Satırlar [security-and-privacy §13](../../../docs/security-and-privacy.md#13-iki-kullanıcılı-rls-test-senaryoları) R kimlikleriyle eşleşir; hangi işlemin izinli olduğu [§3.1 işlem matrisinde](../../../docs/security-and-privacy.md#31-işlem-matrisi).

| # | Aktör / eylem | Beklenen | R |
|---|---|---|---|
| 1 | A kendi satırlarını listeler | yalnızca A'nınkiler | R1 |
| 2 | B, A'nın satırını `id` ile okur | 0 satır **ve** A olarak okununca satır var (kontrol) | R2 |
| 3 | B, A'nın satırını günceller | 0 satır etkilenir **ve** A'nın verisi değişmemiş | R3 |
| 4 | B, A'nın satırını siler | 0 satır **ve** satır hâlâ var | R4 |
| 5 | A, `user_id = B` ile ekler | `42501` | R5 |
| 6 | A, kendi satırının `user_id`'sini B yapar | `42501` (`with check`) | R6 |
| 7 | A, B'nin üst kaydına bağlanır (`pregnancy_id`, `appointment_id`) | `23503` (bileşik FK) | R7, R8 |
| 8 | anon okur/yazar | `42501` — **boş liste kabul edilmez** | R9 |
| 9 | İşlem matrisinde "Yok" olan işlem (örn. gebelik silme, profil ekleme) | `42501` | R10, R11, R13 |

### İki kural

- **Boş liste geçmek değildir.** anon için `[]` dönüyorsa GRANT verilmiş ve RLS filtreliyor demektir: politika değişince sızar. anon her zaman hata almalı. B için 0 satır beklenir, ama testte A'nın satırının **gerçekten var olduğu** da doğrulanmalı (yoksa test boş tabloda yanlışlıkla geçer).
- **Yazma testinde son durumu doğrula.** Cevap yetmez; satırı sahibi olarak yeniden oku.

## Nasıl yürütülür

1. **pgTAP denetimi:** `supabase/tests/database/` içinde tablonun test dosyasını oku; matrisin her satırı için bir test var mı? Eksik satırları liste hâlinde ver (Meyrem'in planındaki ilgili `M` görevine F görevi önerisi olarak). Testleri sen yazıyorsan (`/durum meyrem`), [kod-kaliplari §10](../../../docs/kod-kaliplari.md#10-pgtap-testleri-meyrem) ve Meyrem'in planındaki kurallara uy.
2. **Çalıştır:** `supabase db reset && supabase test db`.
3. **Canlı sonda (yalnızca yerel Supabase, `http://127.0.0.1:54321`):**
   - `supabase status` → publishable key.
   - İki test kullanıcısı: Studio veya `curl.exe -X POST "http://127.0.0.1:54321/auth/v1/signup" -H "apikey: <publishable>" -H "Content-Type: application/json" -d "{\"email\":\"a@test.com\",\"password\":\"Test1234!\"}"` → yanıttaki `access_token`.
   - Satır 2, 3, 8 için: `curl.exe "http://127.0.0.1:54321/rest/v1/<tablo>?id=eq.<A_id>&select=id" -H "apikey: <publishable>" -H "Authorization: Bearer <B_token>"` → `[]`; anon için `Authorization` başlığı olmadan → `401`/`42501`.
   - Çıktılarda token ve anahtarı **maskele** (`<B_token>`).
   - Sonda bittiğinde test kullanıcılarını sil veya `supabase db reset`.
4. **Bulut demo projesine sonda atma**, gerçek ya da başkasına ait bir sisteme hiç atma.

## Rapor

Kullanıcıya ve (Meyrem'in görevi ise) `docs/guvenlik/test-sonuclari.md` dosyasına: tablo, matris satırları, her satır için PASS / FAIL / EKSİK + kanıt (test adı veya maskelenmiş istek/yanıt). Fake/mock ile yazılmış bir "yetkilendirme testi" gördüysen ayrıca belirt: kanıt sayılmaz.

## Yapmayacakların

- Uygulama kodunu (`lib/`) düzeltmez; açığı raporlar ve sahibine issue önerir.
- Politikayı "test geçsin diye" gevşetmez.
