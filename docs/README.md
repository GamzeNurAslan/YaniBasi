# Yanıbaşı — Teknik Dokümantasyon

Bu klasör projenin mimari kararlarını, kurallarını ve ekip planlarını içerir. Mimari araştırma 2026-10-17'de yapıldı; açık kararlar **2026-10-18**'de karara bağlandı ([karar kaydı](open-questions.md)).

> ADR'lerin ve konu belgelerinin durumu **Accepted**'tır. Ekip ilk toplantıda bir karara itiraz ederse ilgili belge bir PR ile güncellenir; kararlar sessizce değiştirilmez.

## Nereden başlamalı?

1. Kendi planın: [planlar/](planlar/ANA-PLAN.md) → `planlar/<adın>/plan.md`
2. Kod yazmadan önce: [kod-kaliplari.md](kod-kaliplari.md)
3. Merak ettiğin konu için aşağıdaki tablo.

## Belgeler

| Belge | Ne anlatır |
|---|---|
| [planlar/ANA-PLAN.md](planlar/ANA-PLAN.md) | Ekip kuralları, takvim, haftalık kilometre taşları, iş sırası, ortak dosya sahipleri, gözden geçirme eşleşmeleri, uygulamanın telefonda gösterimi |
| `planlar/<kişi>/plan.md`, `gunluk.md` | Herkesin adım adım görev listesi ve çalışma günlüğü ([Gamze](planlar/gamze/plan.md), [Büşra Tıraş](planlar/busra-tiras/plan.md), [Büşra Yaşar](planlar/busra-yasar/plan.md), [Meyrem](planlar/meyrem/plan.md), [Gülbahar: görevleri devredildi](planlar/gulbahar/plan.md)) |
| [kod-kaliplari.md](kod-kaliplari.md) | Model, repository, controller, view/screen, test, migration ve RLS için uyulacak kalıplar; git akışı |
| [architecture.md](architecture.md) | Mevcut kodun incelemesi, mimari, dizin ağacı, rotalar ve yönlendirme kuralları |
| [data-model.md](data-model.md) | Tablolar, kısıtlar, tarih/gebelik hesaplama kuralları, mevcut şemanın incelenmesi |
| [security-and-privacy.md](security-and-privacy.md) | Anahtarlar, Auth, tablo bazında RLS, iki kullanıcılı izolasyon testleri (R1–R16), KVKK notları |
| [testing-strategy.md](testing-strategy.md) | Birim (U), widget (W), RLS (R), uçtan uca (E) ve manuel testler; CI |
| [content-strategy.md](content-strategy.md) | Haftalık içerik kaynakları, JSON biçimi, gözden geçirme süreci, tıbbi sınırlar |
| [ui/tasarim-kurallari.md](ui/tasarim-kurallari.md) | Renk paleti (kontrast tablosuyla), biçim, tasarım yasakları |
| [mvp-scope.md](mvp-scope.md) | Özelliklerin MVP / koşullu / sonraki sürüm / kapsam dışı sınıflandırması |
| [open-questions.md](open-questions.md) | Karar kaydı (Q1–Q16), ek kararlar ve riskler |
| [adr/](adr/) | Tekil karar kayıtları (ADR-001 … ADR-007) |
| [arsiv/](arsiv/) | Tarihî belgeler: ilk mimari brif ve görev dağılımının güncellenmiş özeti |

Görevler ilerledikçe şu belgeler eklenecek: `ortam.md` (G0.3), `mevcut-sema/katalog.md` (G0.4), `ui/ekran-akislari.md` (GC1.0), `guvenlik/` (Meyrem), `test-kayitlari/` (hafta 6), `kurulum.md` (BT7.1), `kullanici-rehberi.md` (BY7.1), `demo-senaryosu.md` (G7.2).

## Brif karşılaştırma etiketleri

ADR'lerde her önemli karar, ilk mimari brife ([arsiv/mimari-brif.md](arsiv/mimari-brif.md)) göre şu etiketlerden biriyle işaretlenmiştir:

- **Agree**: Brifteki öneri araştırmayla doğrulandı.
- **Modify**: Öneri kısmen değiştirildi.
- **Disagree**: Daha uygun bir alternatif bulundu.
- **Open**: Karar için bilgi eksikti (bu etiketli konular 2026-10-18'de karara bağlandı).

## Şu ana kadar yapılanlar (2026-10-18)

- Mimari araştırma, 7 ADR, kod kalıpları, karar kaydı, ana plan ve 5 kişisel plan.
- `.github/`: CI (`flutter` işi: format, analyze, test), PR şablonu, `main`'e doğrudan push'u engelleyen `pre-push` kancası.
- `.claude/`: proje kuralları (`CLAUDE.md`), dosya türüne göre kurallar (`rules/`) ve komutlar: `/durum`, `/atdd`, `/threat-model`, `/authz-test`, `/supabase-check`, `/verify`, `/red-team`, `/bitir`, `/handoff`.
- Tasarım kuralları ve yumuşak renk paleti; kullanılmayan `linux/`, `macos/`, `windows/`, `web/` klasörleri kaldırıldı.
- Küçük kod düzeltmeleri: bozuk widget testi, release derlemede INTERNET izni, uygulama etiketi "Yanıbaşı", `.env.example.json`.
- **Henüz yapılmayanlar:** Supabase migration'ları, RLS politikaları ve uygulama özellikleri. Belgelerdeki SQL ve Dart parçaları, ilgili görevler yapılana kadar yalnızca kalıp niteliğindedir.
