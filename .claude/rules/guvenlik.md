---
name: Güvenlik ve gizlilik kuralları
paths:
  - "lib/features/auth/**"
  - "lib/features/consent/**"
  - "lib/features/profile/**"
  - "lib/features/report/**"
  - "lib/features/appointments/data/**"
  - "lib/core/supabase/**"
  - "lib/core/errors/**"
  - "lib/app/redirect.dart"
  - "lib/app/router.dart"
  - "supabase/migrations/**"
  - "supabase/tests/**"
---

# Güvenlik ve kişisel veri

Bu dosyalarda bağlamı kısma; gerekirse `docs/security-and-privacy.md` ilgili bölümünü oku.

- Uygulamada yalnızca **publishable key**. Secret / `service_role` anahtarı hiçbir dosyada, testte veya CI'da yok.
- Güvenlik sınırı veritabanıdır (RLS). Arayüzde gizlemek ve router yönlendirmesi yetkilendirme değildir.
- `user_id` istemciden gönderilmez (`default auth.uid()`).
- Çıkışta: kullanıcıya özel sağlayıcılar `currentUserIdProvider` ile sıfırlanır, yerel bildirimler `cancelAll` ile iptal edilir, router `/giris`'e götürür.
- Bildirim metni nötr: "Yaklaşan randevun var: 14:00". Başlık, doktor, yer, not yok.
- PDF: cihazda üretilir, sunucuya yüklenmez; dosya adı `yanibasi-rapor-YYYYMMDD.pdf`; paylaşımdan önce bilgilendirme; geçici dosya silinir.
- Loglanmaz: ölçüm değeri, not, soru, tarih, e-posta, token, oturum nesnesi. Kullanıcıya `e.toString()` gösterilmez.
- Rıza: onay kutusu işaretsiz başlar; sürüm `2026-12-v2` (Health Connect paragrafı; v1 `2026-10-v1`); geri alınabilir. Kayıt ve rıza ekranında "öğrenci projesi" uyarısı.
- Yalnızca sentetik veri: demo e-postaları `<ad>.demo@example.com`, test e-postaları `@test.com`.

## Doğrulama

Bu dosyalarda değişiklik → `/verify` (gizli bilgi ve log kapıları); tablo veya politika değiştiyse `/authz-test`. Kullanıcı değişimi davranışı değiştiyse W8 testi (`test/widget/security/session_switch_test.dart`).
