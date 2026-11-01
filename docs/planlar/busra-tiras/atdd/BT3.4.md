---
gorev: BT3.4
sahip: busra-tiras
dal: feature/bt3-belirti-tablosu
oncelik: orta
threat_model: done
test_katmanlari: [R]
etkilenen_dosyalar:
  - supabase/migrations/20261101125713_create_symptom_logs.sql
  - docs/data-model.md
---

# ATDD — BT3.4 (S): `symptom_logs` tablosu

> Paket S kararı: **yapılacak** (Meyrem, proje yöneticisi, 2026-11-01; ANA-PLAN hafta 3 ve karar kaydı Q8). Q8'in koşulu sağlanmıştı: BY3.1, BT3.2, M3.1 `main`'de.

## Persona ve hedef
Gebe kullanıcı bulantı, baş ağrısı gibi belirtilerini şiddetiyle kaydeder (BT3.5, BY3.2). Bu görev yalnızca tabloyu kilitli olarak kurar; yetki ve politikalar M3.3'tedir.

## Kabul ölçütleri
1. [Kritik] AC-1: `supabase db reset` hatasız; `supabase test db` yeşil (R14: RLS açık).
2. [Kritik] AC-2: Tablo kilitli: RLS açık, politika yok, `anon` ve `authenticated` için yetki yok.
3. [Kritik] AC-3: Bileşik FK `(pregnancy_id, user_id) → pregnancies(id, user_id) on delete cascade`: başkasının veya olmayan gebeliğe bağlama `23503`; `user_id` başkasına çevrilemez (`23503`); gebelik silinince kayıtlar silinir.
4. [Yüksek] AC-4: `symptom` yalnızca 10 anahtardan biri (BY3.2 `SymptomType` ile aynı, küçük harf); başka değer `23514`.
5. [Yüksek] AC-5: `severity` 1–5 ve zorunlu: 0, 6 → `23514`; `null` → `23502`.
6. [Orta] AC-6: `note` ≤ 500 karakter (Türkçe karakter dahil); 501 → `23514`. `logged_at` zorunlu (`23502`). `user_id` varsayılanı `auth.uid()`.
7. [Orta] AC-7: `updated_at` trigger çalışır; indeksler `(user_id, logged_at desc)` ve `(pregnancy_id, user_id)`.
- AC-S1: Hassas sağlık verisi: tabloda tanı/yorum alanı yok; serbest metin sınırlı.

## Davranış sözleşmesi
| # | Durum | Sonuç | AC |
|---|---|---|---|
| 1 | Geçerli satır, her 10 anahtar | eklenir | AC-4 |
| 2 | severity 0 / 6 / null | `23514` / `23514` / `23502` | AC-5 |
| 3 | `bleeding`, `Nausea` | `23514` | AC-4 |
| 4 | not 500 / 501 | eklenir / `23514` | AC-6 |
| 5 | A → B'nin gebeliği, olmayan gebelik | `23503` | AC-3 |
| 6 | `user_id` B'ye güncellenir | `23503` | AC-3 |
| 7 | Gebelik silinir | kayıtlar silinir | AC-3 |
| 8 | Güncelleme | `updated_at` yenilenir | AC-7 |

## Test eşlemesi
| AC | Test | Tür |
|---|---|---|
| AC-1 | `supabase db reset` + `supabase test db` | veritabanı |
| AC-2…AC-7 | geçici kısıt denemesi (işlem geri alınır, günlük) | R |
| RLS matrisi | M3.3 `050-symptom-logs.test.sql` (Meyrem) | pgTAP |

## Tasarım kararları
- Her satır tek belirti (dizi kolonu yok): şiddet belirtiye ait, filtre ve sayım basit, `CHECK` doğrudan.
- `other` için zorunlu not yok: BY3.2 form sözleşmesini değiştirir; gerekirse ileride yeni migration.
- Gelecek tarih kısıtı yok: `health_measurements` ile aynı yaklaşım, arayüz doğrular.
- `(id, user_id)` unique yok: alt tablo yok.
