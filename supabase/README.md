# Yerel Supabase

## Kurulum
1. Docker Desktop'ı kur ve aç.
2. Supabase CLI'yi kur (`supabase --version` ile kontrol et).
3. Proje kökünde `supabase start` çalıştır.

## Komutlar
- `supabase start`: yerel Supabase'i başlatır.
- `supabase stop`: durdurur.
- `supabase status`: adresleri ve anahtarları gösterir.
- `supabase db reset`: bütün migration'ları ve seed'i baştan uygular.
- `supabase test db`: veritabanı testlerini çalıştırır.
- `supabase migration new <ad>`: yeni migration dosyası oluşturur.

## Adresler
- Studio: http://127.0.0.1:54323
- E-posta yakalayıcı (Mailpit): http://127.0.0.1:54324
- API: http://127.0.0.1:54321

(`supabase status` çıktısındaki adreslerle karşılaştır, farklıysa onları yaz.)

## Emülatör ve gerçek telefon
- Android emülatör: `SUPABASE_URL = http://10.0.2.2:54321`
- Gerçek telefon: `SUPABASE_URL = http://<bilgisayarın yerel IP'si>:54321`

## Demo hesapları

### Yerel (seed)
`supabase db reset` sonunda `supabase/seed.sql` çalışır ve iki sentetik hesap açar. Bütün veri uydurmadır.

| Hesap | Şifre | Veri |
|---|---|---|
| `ayse.demo@example.com` | `Demo1234!` | Rıza verilmiş; 24+0 hafta; 10 kilo, 3 tansiyon; bir geçmiş, bir yaklaşan randevu (3 soru); 5 çanta işareti |
| `elif.demo@example.com` | `Demo1234!` | Rıza verilmiş; 10+0 hafta; 2 kilo. İki hesabın birbirinin verisini görmediğini göstermek için. |

- Tarihler `db reset` gününe göre hesaplanır: Ayşe her zaman 24. haftadadır, yaklaşan randevu her zaman bir hafta sonradır (14:00).
- `Demo1234!` yalnızca yerel seed şifresidir; bulutta kullanılmaz.
- Şablona yeni çanta maddesi eklenip seed'deki bir anahtar kaldırılırsa veya rıza sürümü değişirse `test/unit/seed/demo_seed_sync_test.dart` kırılır; seed'i de güncelle.

### Bulut
- Bulutta seed **çalıştırılmaz**; `supabase db push` seed uygulamaz.
- Demo hesapları uygulamadan kayıt olarak açılır (`<ad>.demo@example.com`), veriler elle girilir.
- Bulut demo hesaplarının listesi ve şifreleri repoya yazılmaz; özel kanalda paylaşılır.

## Buluta gönderme

### Kurallar
- Buluta **yalnızca Büşra Tıraş** (yedek: Gamze) migration uygular.
- **Yalnızca `main` dalından** ve temiz çalışma ağacından uygulanır; açık bir daldaki migration buluta gönderilmez.
- Her zaman **önce `--dry-run`**, sonra gerçek `db push`.
- Bulutta elle (Studio SQL ile) tablo, politika veya fonksiyon değiştirilmez; her değişiklik migration ile gelir.
- Veritabanı şifresi, erişim belirteci ve `.env.demo.json` repoya girmez. Şifre Gamze'den özel kanaldan istenir.

### Adımlar
1. `main`'i güncelle ve çalışma ağacının temiz olduğunu gör:
   ```bash
   git switch main && git pull
   git status            # "nothing to commit, working tree clean"
   ```
2. Supabase'e giriş yap (bir kez; tarayıcı açılır, kişisel erişim belirteci oluşur):
   ```bash
   supabase login
   ```
3. Bulut projesine bağlan (bir kez; `<ref>` bulut URL'sindeki alt alan adıdır, `https://<ref>.supabase.co`):
   ```bash
   supabase link --project-ref <ref>
   ```
   Veritabanı şifresi sorulur. Bağlantı bilgisi `supabase/.temp/` altında tutulur ve commit'lenmez.
4. Uygulanacak migration'ları kontrol et, sonra uygula:
   ```bash
   supabase migration list --linked   # Local / Remote sütunları
   supabase db push --dry-run         # yalnızca listeler, değiştirmez
   supabase db push
   ```
   `--dry-run` listesinde `drop_legacy_tables` varsa silinecek tabloların G0.4 listesiyle (`docs/mevcut-sema/katalog.md`) aynı olduğunu kontrol et. Beklenmeyen bir migration görürsen push etme, ekibe sor.
5. Dashboard'da kontrol et:
   - Table Editor: yeni tablolar var, eski tablolar yok; her tabloda RLS açık.
   - Authentication → Sign In / Providers: "Confirm email" kapalı.
   - Authentication → Emails → Reset password şablonunda `{{ .Token }}` var (G0.3).
   - `supabase migration list --linked` → Local ve Remote sütunları aynı.
6. Uygulamada dene: kökte `.env.demo.json` (commit'lenmez) bulut URL'si ve publishable key ile:
   ```json
   {
     "SUPABASE_URL": "https://<ref>.supabase.co",
     "SUPABASE_PUBLISHABLE_KEY": "<dashboard'daki publishable key>"
   }
   ```
   `flutter run --dart-define-from-file=.env.demo.json` ile `<ad>.demo@example.com` biçiminde bir hesapla kayıt ol; Dashboard → `profiles` tablosunda satır oluştuğunu gör.

### Ne zaman uygulanır?
- Her haftanın K maddesinde (BT1.K, BT2.K, …) o haftanın `main`'e birleşmiş migration'ları için.
- Bir migration hatayla yarıda kalırsa uygulanmış dosya değiştirilmez; düzeltme yeni migration ile `main`'e birleşir ve yeniden push edilir.