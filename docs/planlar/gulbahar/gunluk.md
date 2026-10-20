# Gülbahar Çavlı — Günlük

En yeni girdi en üstte. Biçim:

```markdown
## YYYY-AA-GG · <ID> · <dal>
- **Yapılan:** …
- **Testler:** `flutter test` → N/N geçti; `supabase test db` → …
- **Sorun / karar:** … (yoksa "Yok")
- **Sıradaki:** <ID>
```

---

## 2026-10-20 · GC1.2 · feature/gc1-gorunumler
- **Yapılan:** Büşra Tıraş, sunum öncesi ekran gösterebilmek için Gülbahar'ın GC1.2 işini G1.1'den önce yaptı: doğrulayıcılar, giriş/kayıt/şifre sıfırlama/profil/ana sayfa görünümleri, [atdd/GC1.2.md](atdd/GC1.2.md). Gereken GC1.1 parçaları (tema, AppButton, AppTextField, AppCard, InfoBanner, EmptyState, ErrorState, SectionHeader) plandaki yollarda geçici yazıldı. Sunum için `lib/main_gorunumler.dart` + `lib/showcase/` (Supabase gerektirmez).
- **Testler:** `flutter test` → 39/39 geçti; `flutter analyze` → sorun yok; `supabase/` değişmedi.
- **Sorun / karar:** Karar notu: G1.1 birleşmeden yazıldığı için `lib/app/theme.dart` ve `Disclaimers` G1.1 ile çakışabilir; Gamze birleştirirken G1.1 sürümünü esas alıp `buildAppTheme()` ve `AppColors` adlarını koruyacak. `AsyncValueView` (Riverpod gerekir), `textTheme` ayrıntıları ve GC1.1 widget testlerinin kalanı GC1.1'de yapılacak; GC1.1 `[ ]` kaldı. Rıza tarihi `intl` olmadan elle biçimlendi.
- **Sıradaki:** GC1.1 (G1.1 sonrası), GC1.0

## 2026-10-18 · — · —
- **Yapılan:** Plan oluşturuldu (2026-10-18): [plan.md](plan.md).
- **Testler:** —
- **Sorun / karar:** Yok
- **Sıradaki:** GC0.1
