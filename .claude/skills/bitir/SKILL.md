---
name: bitir
description: Elle (veya /durum dışında) yapılan bir plan görevini kapatır — /verify kapılarını çalıştırır, planda maddeyi [~] yapar, günlüğe girdi ekler, yalnızca ilgili dosyaları commit'ler, kendi dalına push eder ve PR bağlantısını verir. main'e asla push etmez.
disable-model-invocation: true
argument-hint: "(boş = daldan bul) | <görev ID>"
---

# /bitir — görevi kapat

Argüman: `$ARGUMENTS`

`.claude/CLAUDE.md` kurallarını uygula.

## Sıra

1. **Görevi bul.** Argüman yoksa dal adından (`git branch --show-current`) planlarda **Dal** alanı bu ada eşit olan görevi bul (`docs/planlar/*/plan.md`). Mevcut dal `main` ise **dur**: "main üzerinde çalışılmaz; önce plandaki dala geç" de.
2. **Doğrula.** `.claude/skills/verify/SKILL.md` kapılarını çalıştır. Herhangi biri FAIL ise **dur, commit atma**: çıktıyı göster ve ne yapılacağını sor.
3. **Planı ve günlüğü güncelle** (yalnızca görevin sahibinin dosyaları):
   - Plan dosyasına dokunulmaz (`[~]` kullanılmaz); birleşmiş görevler bir sonraki `/durum` ile `[x]` yapılır.
   - Plan dışı bir şey yapıldıysa (ek dosya, ek karar) günlüğe "Karar notu:" olarak yaz; sessizce geçme.
   - `gunluk.md` en üstüne girdi (biçim: `/durum` SKILL.md §8).
4. **Gizli bilgi kontrolü.** Commit'lenecek dosyalarda `.env.*.json`, anahtar, token, şifre, gerçek kişi verisi var mı? Şüphe varsa **commit atma**, sor.
5. **Commit.**
   - Dosyaları **adıyla** ekle (`git add <dosya> …`); `git add -A` / `git add .` kullanma. Listeyi göster.
   - Mesaj: `$ARGUMENTS` bir mesaj içermiyorsa `<ID>: <görev başlığı>`.
6. **Push:** `git push -u origin <dal>`. Kanca reddederse `--no-verify` kullanma; dalı kontrol et. `main`'e push, merge, force push **yok** (kendi dalında gerekirse `--force-with-lease`).
7. **Özet** (tek blok, fazlası yok):

   ```
   Kapatıldı: <ID> <başlık>
   Doğrulandı: <kapı özeti, örn. format ✓ analyze ✓ test 42/42 ✓ pgTAP 18/18 ✓>
   Commit: <kısa hash> <mesaj>
   PR: https://github.com/GamzeNurAslan/YaniBasi/compare/main...<dal>?expand=1
   Gözden geçirici: <ANA-PLAN §8>
   Sıradaki: <plandaki bir sonraki uygun görev>
   ```
