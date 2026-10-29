---
gorev: BT4.1
sahip: busra-tiras
dal: feature/bt4-randevu-tablolari
oncelik: yuksek
threat_model: done
test_katmanlari: [R]
etkilenen_dosyalar:
  - supabase/migrations/<zaman>_create_appointments.sql
  - supabase/migrations/<zaman>_create_appointment_questions.sql
  - supabase/migrations/<zaman>_create_checklist_progress.sql
---

# ATDD — BT4.1: Randevu, soru ve hazırlık listesi tabloları

## Kabul ölçütleri
1. [Kritik] AC-1: Given temiz veritabanı, When `supabase db reset`, Then üç migration sırayla hatasız uygulanır ve mevcut pgTAP testleri (42; `010-rls-enabled` dahil) yeşil kalır.
2. [Yüksek] AC-2: `appointments` kolonları, türleri, kısıtları ve indeksi [data-model §5.4](../../../data-model.md#54-appointments) ile birebir; `unique (id, user_id)` soruların bileşik FK hedefidir.
3. [Yüksek] AC-3: `appointment_questions` [data-model §5.5](../../../data-model.md#55-appointment_questions) ile birebir; randevu silinince sorular silinir.
4. [Yüksek] AC-4: `checklist_progress` [data-model §5.6](../../../data-model.md#56-checklist_progress) ile birebir; ortak alanlardan yalnızca `id` ve `created_at` (satır güncellenmez, `updated_at` ve trigger yok); aynı madde iki kez işaretlenemez.
- AC-S1 [Kritik]: Üç tablo kilitli: RLS açık, `anon` ve `authenticated` için hiçbir GRANT yok (yetki ve politika `rls_*` migration'larında, M4.1).
- AC-S2 [Kritik]: `user_id` istemciden gelmez (`default auth.uid()`); kayıt başkasının üst kaydına bağlanamaz: randevu ve liste `(pregnancy_id, user_id) → pregnancies(id, user_id)`, soru `(appointment_id, user_id) → appointments(id, user_id)`, hepsi `on delete cascade`.
- AC-S3: Serbest metinler sınırlı: `title` 1–120 (boşluk kırpılmış), `doctor_name` ≤ 120, `location` ≤ 200, `notes` ≤ 2000, `question` 1–500 (kırpılmış), `answer_note` ≤ 2000; `item_key` yalnızca `^[a-z0-9_]{1,64}$`.

## Davranış sözleşmesi
| # | Durum | Dönen / hata | AC |
|---|---|---|---|
| 1 | Migration'lar uygulanır | üç tablo oluşur, RLS açık; `appointments` ve `appointment_questions`'ta `updated_at` trigger'ı bağlı | AC-1 |
| 2 | `anon`/`authenticated` erişimi | `42501` (GRANT yok; M4.1 testlerinde) | AC-S1 |
| 3 | Boş/yalnız boşluk `title` veya `question`, sınır aşan metin, geçersiz `status`, `reminder_offset_minutes` < 0 veya > 10080, geçersiz `list_key` / `item_key` | `23514` | AC-2–4, AC-S3 |
| 4 | Başkasının `pregnancy_id`'si veya `appointment_id`'si / olmayan üst kayıt | `23503` | AC-S2 |
| 5 | Aynı `(pregnancy_id, list_key, item_key)` ikinci kez | `23505` | AC-4 |
| 6 | Gebelik silinir | randevular, sorular ve liste işaretleri silinir; randevu silinince soruları silinir | AC-3, AC-S2 |
| 7 | `status` verilmez / `is_asked`, `position` verilmez / `completed_at` verilmez | `'planned'` / `false`, `0` / `now()` | AC-2–4 |

Davranış testleri (R1–R16, satır 2–6) Meyrem'in M4.1 görevindedir; bu PR tabloları getirir. Satır 1 ve 3–7 yerelde geri alınan bir işlemle elle denenir (günlük).

## Test eşlemesi
| AC | Test kimliği | Dosya | Tür |
|---|---|---|---|
| AC-1 | R14 | `supabase db reset && supabase test db` (`010-rls-enabled.test.sql`) | veritabanı |
| AC-2–4, AC-S1–S3 | R | M4.1: `supabase/tests/database/` altında randevu, soru ve liste testleri | pgTAP |

## Kapsam dışı
- GRANT, politikalar ve yetkilendirme testleri (M4.1).
- Modeller, repository'ler (BT4.2, BT4.3); hastane çantası şablonu `assets/checklists/hospital_bag_tr.json` (BY4.2).
- Bildirim zamanlama (cihazda; DB yalnızca `reminder_offset_minutes` saklar).
