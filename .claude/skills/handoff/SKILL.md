---
name: handoff
description: Yarım kalan bir işi yeni bir Claude oturumunun (veya başka bir ekip üyesinin) kaldığı yerden sürdürebilmesi için devir notu yazar ya da günceller. Not, işi yapan kişinin klasöründe docs/planlar/<kişi>/devir.md dosyasındadır; kök dizine dosya bırakılmaz.
argument-hint: "(boş) | <kişi>"
---

# /handoff — devir notu

Argüman: `$ARGUMENTS`

1. **Kişiyi belirle:** argümandan (`/durum` isim eşlemesiyle aynı) ya da mevcut dalın ait olduğu görevin sahibinden. Belirlenemiyorsa sor.
2. **Dosya:** `docs/planlar/<kişi>/devir.md`. Varsa önce oku ve üzerine kurarak güncelle.
3. **İçerik:**
   - **Hedef:** hangi görev(ler) (`<ID>`), dal adı, bağlantılı atdd dosyası.
   - **Mevcut durum:** ne yapıldı; hangi dosyalar değişti (`git status --short`, `git log origin/main..HEAD --oneline`); commit'lenmemiş değişiklik var mı.
   - **İşe yarayanlar:** başarılı yaklaşımlar, doğrulanan komutlar.
   - **İşe yaramayanlar:** denenen ve başarısız olan yollar (tekrarlanmasın diye), hata çıktısının özeti.
   - **Açık sorular / beklenenler:** kimden ne bekleniyor (görev kimliğiyle).
   - **Sıradaki adımlar:** numaralı, somut, dosya yollarıyla.
4. Devir notunda secret, token, `.env` içeriği veya gerçek kişi verisi olmaz.
5. Kullanıcıya dosyanın tam yolunu ver: "Yeni oturumda bu dosyanın yolunu yazman yeterli." İş bitince devir notu silinir ve özeti `gunluk.md`'ye yazılır (`/durum` veya `/bitir` bunu yapar).
