# Büşra Yaşar — Günlük

En yeni girdi en üstte. Biçim:

```markdown
## YYYY-AA-GG · <ID> · <dal>
- **Yapılan:** …
- **Testler:** `flutter test` → N/N geçti; `supabase test db` → …
- **Sorun / karar:** … (yoksa "Yok")
- **Sıradaki:** <ID>
```

---

## 2026-10-18 · BY0.1 · chore/busra-yasar-baslangic
- **Yapılan:** Ortam kontrol edildi: Flutter 3.47.7 stable kurulu, `core.hooksPath = .github/hooks`, `.env.local.json` oluşturulmuş (commit'lenmedi), Android emülatörü (Pixel 7) hazır. `flutter pub get` sorunsuz.
- **Testler:** `dart format` → değişiklik yok; `flutter analyze` → No issues found!; `flutter test` → 1/1 geçti; `supabase test db` → N/A (supabase/ değişmedi)
- **Sorun / karar:** Karar notu: Kökteki izlenmeyen `supabase/` klasörü yalnızca Supabase CLI'nin yerel geçici dosyalarını (`.temp/`, `.branches/`, boş `snippets/`) içerdiği için bu PR'a eklenmedi; `supabase init` Büşra Tıraş'ın planında yapılacak.
- **Sıradaki:** BY1.2 (G1.1 bekleniyor); BY1.1 G1.1 ve GC1.2'yi bekliyor

---

## 2026-10-18 · — · —
- **Yapılan:** Plan oluşturuldu (2026-10-18): [plan.md](plan.md).
- **Testler:** —
- **Sorun / karar:** Yok
- **Sıradaki:** BY0.1
