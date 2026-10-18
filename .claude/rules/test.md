---
name: Test kuralları
paths:
  - "test/**"
  - "integration_test/**"
  - "supabase/tests/**"
---

# Testler

Ayrıntı: `docs/testing-strategy.md`, `docs/kod-kaliplari.md §8, §10`.

## Öncelik

1. **Yetkilendirme (pgTAP, R1–R16):** gerçek yerel veritabanında, iki kullanıcıyla. Mock'lu yetkilendirme testi kanıt sayılmaz.
2. **Domain kuralları:** gebelik hesabı (U1), tarih (U2), doğrulamalar (U3, U4), model dönüşümleri (U5), hata eşleme (U6).
3. **Widget:** her ekran için yükleniyor, boş, hata, veri (W1–W9). Fake repository `implements` ile yazılır; mock paketi yok.
4. **Uçtan uca:** E1–E8, yalnızca yerel Supabase'e karşı (URL koruması).

## Kurallar

- Her test, atdd dosyasındaki bir kabul ölçütüne veya sözleşme satırına bağlanır (`docs/planlar/<kişi>/atdd/<ID>.md`).
- Saat ve tarih `FixedClock` ile sabitlenir; testler makinenin saat dilimine bağlı olmaz.
- Kırılan testi **değiştirme** veya silme; önce kodun mu testin mi yanlış olduğunu anla. `skip` ile gizleme yok (gerçekten gerekiyorsa issue bağlantısıyla).
- pgTAP dosyası `begin; select plan(N); … select * from finish(); rollback;` biçimindedir. "0 satır" testinde sahibinin satırının var olduğu da doğrulanır; anon için boş liste değil `42501` beklenir.
- Testlerde gerçek kişi verisi yok.
