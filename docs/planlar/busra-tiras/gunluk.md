# Büşra Tıraş — Günlük

En yeni girdi en üstte. Biçim:

```markdown
## YYYY-AA-GG · <ID> · <dal>
- **Yapılan:** …
- **Testler:** `flutter test` → N/N geçti; `supabase test db` → …
- **Sorun / karar:** … (yoksa "Yok")
- **Sıradaki:** <ID>
```

---
## 2026-10-19 · BT0.1 · chore/busra-tiras-baslangic
- **Yapılan:** Git, Flutter 3.47.6, Docker Desktop ve Supabase CLI 2.121.0 kuruldu. Repo klonlandı, `core.hooksPath` ayarlandı, `.env.local.json` oluşturuldu.
- **Testler:** `flutter test` → 1/1 geçti; `docker info` ve `supabase --version` çalışıyor.
- **Sorun / karar:** Flutter sürümüm 3.47.6, planda 3.47.7 yazıyor; testler geçiyor, sürüm geçişi için Gamze'ye soracağım.
- **Sıradaki:** BT1.1

## 2026-10-23 · BT1.2 · feature/bt1-profiles-tablosu
- **Yapılan:** `set_updated_at` ortak fonksiyonu ve `profiles` tablosu migration olarak yazıldı; kayıt anında profil oluşturan `handle_new_user` trigger'ı eklendi; tablo RLS açık ve anon/authenticated yetkisi kapalı bırakıldı. PR #7 açıldı, Meyrem etiketlendi.
- **Testler:** `flutter test` → 1/1 geçti; `supabase db reset` → hatasız; `supabase test db` → henüz test yok (pgTAP testlerini Meyrem M1.2'de yazıyor)
- **Sorun / karar:** BT1.2, BT1.1'e bağlı olduğu için BT1.2 dalı BT1.1 dalından açıldı; PR #7 iki görevin kayıtlarını birlikte içeriyor. Karar notu: G0.4 listesindeki `profiles` için `drop_legacy_tables` eklendi (gözden geçirme düzeltmesi, Meyrem ile birlikte).
- **Sıradaki:** BT1.3

## 2026-10-20 · BT1.1 · feature/bt1-supabase-yerel
- **Yapılan:** `supabase init` yapıldı; `config.toml` düzenlendi (project_id, Postgres 17, şifre uzunluğu 8, e-posta doğrulaması kapalı, 6 haneli kod); `recovery.html` şablonu ve `seed.sql` eklendi; yerel Supabase çalıştırıldı. `supabase/README.md` 25 Ekim'de eklendi.
- **Testler:** `flutter test` → 1/1 geçti; `supabase db reset` → hatasız; `supabase test db` → henüz test yok
- **Sorun / karar:** Yok
- **Sıradaki:** BT1.2

## 2026-10-19 · BT0.1 · chore/busra-tiras-baslangic
- **Yapılan:** Git, Flutter 3.47.6, Docker Desktop ve Supabase CLI 2.121.0 kuruldu. Repo klonlandı, `core.hooksPath` ayarlandı, `.env.local.json` oluşturuldu.
- **Testler:** `flutter test` → 1/1 geçti; `supabase test db` → henüz test yok; `docker info` ve `supabase --version` çalışıyor.
- **Sorun / karar:** Flutter sürümüm 3.47.6, planda 3.47.7 yazıyor; testler geçiyor, sürüm geçişi için Gamze'ye soracağım.
- **Sıradaki:** BT1.1

## 2026-10-18 · — · —
- **Yapılan:** Plan oluşturuldu (2026-10-18): [plan.md](plan.md).
- **Testler:** —
- **Sorun / karar:** Yok
- **Sıradaki:** BT0.1