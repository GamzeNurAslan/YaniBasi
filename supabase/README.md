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

## Buluta gönderme
Buluta yalnızca Büşra Tıraş main'den push eder. (Bu bölüm BT1.6'da doldurulacak.)