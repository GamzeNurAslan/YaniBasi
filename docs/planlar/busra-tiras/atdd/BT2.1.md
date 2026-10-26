---
gorev: BT2.1
sahip: busra-tiras
dal: feature/bt2-pregnancies-tablosu
oncelik: yuksek
threat_model: done
test_katmanlari: [R]
etkilenen_dosyalar:
  - supabase/migrations/20261026150951_create_pregnancies.sql
---

# ATDD — BT2.1: `pregnancies` tablosu

Not: Büşra Tıraş'ın yerine, Meyrem'in isteğiyle Meyrem'in oturumunda yapıldı.

## Kabul ölçütleri
1. [Kritik] AC-1: Given temiz veritabanı, When `supabase db reset`, Then migration hatasız uygulanır ve mevcut pgTAP testleri (24) yeşil kalır.
2. [Yüksek] AC-2: Tablo, kısıt adları ve indeksler [data-model §5.2](../../../data-model.md#52-pregnancies) ve [kod-kaliplari §9](../../../kod-kaliplari.md#9-migration-büşra-tıraş-ve-rls-meyrem) ile birebir aynıdır.
- AC-S1 [Kritik]: Tablo kilitli: RLS açık, `anon` ve `authenticated` için hiçbir GRANT yok (yetki ve politika `rls_pregnancies` migration'ında, M2.1).
- AC-S2: `user_id` varsayılanı `auth.uid()`; `profiles(id)` FK'si `on delete cascade`.

## Davranış sözleşmesi
| # | Durum | Dönen / hata | AC |
|---|---|---|---|
| 1 | Migration uygulanır | tablo oluşur, RLS açık | AC-1 |
| 2 | `anon`/`authenticated` erişimi | `42501` (GRANT yok; M2.1 testlerinde) | AC-S1 |
| 3 | Tarihsiz kayıt / `doctor_due_date <= lmp_date` / durum-`ended_on` uyumsuz | `23514` | AC-2 |
| 4 | İkinci aktif gebelik | `23505` | AC-2 |

Davranış testleri (R1–R13) Meyrem'in M2.1 görevindedir (`030-pregnancies.test.sql`); bu PR yalnızca tabloyu getirir.
