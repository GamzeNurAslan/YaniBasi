# Meyrem — Devir ve kontrol listesi (2026-10-25)

Büşra Tıraş PR #7'yi (`feature/bt1-profiles-tablosu`: drop_legacy_tables düzeltmesi) bitirip birleştirince aşağıdakiler sırayla yapılır. Hepsi internetsiz yazıldı, **hiçbiri çalıştırılmadı**.

## Dallar (zincir)

`main` ← `feature/bt1-profiles-tablosu` (#7, Büşra) ← `feature/m1-profiles-rls` (M1.1+M1.2, **push edildi**) ← `chore/m2-ci-veritabani` (M2.2, **yalnızca yerelde, push edilmedi**)

`chore/meyrem-baslangic` (M0.1) ayrı: PR açılıp birleştirilebilir.

## 1. #7 birleşince dalları main'e taşı

```bash
git fetch origin
# eski ucu not et: git rev-parse origin/feature/bt1-profiles-tablosu (squash'tan önce) — gerekirse reflog'dan bul
git switch feature/m1-profiles-rls
git rebase --onto origin/main <#7-dalının-eski-ucu>
```

- Squash sonrası bt1 commit'leri main'de farklı hash'le durur; `--onto` bu yüzden gerekli.
- `docs/planlar/meyrem/gunluk.md` çakışırsa iki girdiyi de koru.
- Büşra'nın düzeltmesi `20261023135300_drop_legacy_tables.sql` ekler; benim migration'ım (`20261025120000_rls_profiles.sql`) sonra gelir, sıra bozulmaz.

## 2. Wi-Fi'de doğrulama (M1.1, M1.2)

```bash
supabase start                  # 1,5–3 GB, yalnızca Wi-Fi
supabase db reset && supabase test db
supabase test db                # ikinci kez: iz bırakmıyor (M1.1 ölçütü)
```

Bakılacaklar:
- `000-setup-tests-hooks.sql` hatasız yükleniyor mu (`\echo` satırı çıkarıldı, `create extension pgtap` eklendi). Hata verirse ilk şüphe: pgtap'ın `extensions` şeması, yardımcıların `search_path`'i.
- `020-profiles.test.sql` 20/20: özellikle `is_empty(format(...))` çağrıları, `throws_ok(..., '42501', null, ...)` imzası ve `tests.create_supabase_user` metadata parametresi.
- `010-rls-enabled`: ilerde RLS'siz tablo eklenirse kırmızı olur, beklenen davranış.
- Hepsi yeşilse planda M1.1 ve M1.2 → `[~]`, kabul ölçütleri işaretle, günlüğe "Testler: supabase test db → N/N" yaz, PR aç (başlık `M1.1, M1.2: pgTAP altyapısı ve profiles RLS` — `/durum` her ID için ayrı commit başlığı arar; gerekirse squash mesajına iki satır `M1.1:` ve `M1.2:` koy).
- `supabase/README.md` (BT1.1) gelince `supabase/tests/database/README.md` bağlantısı oraya eklenir.
- Plan M1.1 adım 1'deki "dosya sonundaki tek testlik doğrulama bloğu" eklenmedi; `001-smoke` yeterli sayıldı. Karar notu günlükte.

## 3. M2.2 (CI veritabanı işi)

- `.github/workflows/ci.yml`'e `database` işi eklendi (CLI `2.122.0`, `dorny/paths-filter`). Dal `chore/m2-ci-veritabani`, **push edilmedi**.
- M1 dalı main'e taşındıktan sonra: `git rebase --onto origin/main feature/m1-profiles-rls chore/m2-ci-veritabani` (M1 dalı rebase'ten önceki ucuyla), push, PR.
- Kabul ölçütleri (CI'da görülmesi gerekir): `database` işi yeşil; bir testi bilerek bozunca kırmızı, sonra geri al (PR açıklamasında belirt).
- `ci.yml` Gamze'nin dosyası; planın dediği gibi `database` işini zorunlu status check yapmasını iste ve günlüğe yaz (Meyrem'in PR'ını kendisi birleştirir, ama dal koruması ayarını Gamze yapar).
- Dikkat: `supabase db start` bazı CLI sürümlerinde migration'ları uygular; uygulamıyorsa adımı `supabase db reset` ile değiştir.

## 4. Sunum notu (Hafta 2)

Söylenebilir: M1.2'nin migration'ı ve 20 testlik yetki seti yazıldı, CI veritabanı işi hazır. **Söylenemez:** "pgTAP yeşil" (henüz hiç çalışmadı).
