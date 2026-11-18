# G6.1 uçtan uca test

Bu test yalnızca yerel Supabase yığınına sentetik iki kullanıcı ve test verisi
yazar. `SUPABASE_URL`, `http://127.0.0.1`, `http://localhost` veya
`http://10.0.2.2` ile başlamıyorsa test daha uygulamayı başlatmadan durur.

1. Docker Desktop açıkken `supabase start` çalıştır.
2. Android emülatörünü başlat.
3. Proje kökünde aşağıdaki komutu çalıştır:

```powershell
flutter test integration_test/app_flow_test.dart --dart-define-from-file=.env.local.json
```

Test E1–E8 akışını kapsar: iki kullanıcının kayıt/giriş işlemleri, rıza,
gebelik, hafta/TDT hesabı, ölçümler, randevu soruları, uygulama yeniden pump
edilmesi, çıkış ve RLS veri izolasyonu.
