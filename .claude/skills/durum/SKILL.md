---
name: durum
description: Ekip üyesinin plandaki sıradaki işine geçer veya ekip ilerlemesini özetler
argument-hint: [isim]
disable-model-invocation: true
---

# /durum

Argüman: `$ARGUMENTS`

Bu komut, Yanıbaşı ekibindeki bir kişinin planındaki **sıradaki uygun işi** baştan sona yapar. Kullanıcıdan ek açıklama isteme; plan, belgeler ve bu talimat yeterlidir. Yalnızca aşağıda "dur" denen durumlarda dur ve kullanıcıya bildir.

Önce `.claude/CLAUDE.md` dosyasındaki kuralları uygula. Bu talimatla çelişen hiçbir şey yapma.

## 1. İsim eşleme

Argümanı küçük harfe çevir, baştaki ve sondaki boşlukları at, Türkçe karakterleri dikkate alarak eşle:

| Yazılan | Klasör |
|---|---|
| `gamze` | `gamze` |
| `büşra t`, `busra t`, `tıraş`, `tiras`, `büşra tıraş`, `busra tiras` | `busra-tiras` |
| `büşra y`, `busra y`, `yaşar`, `yasar`, `büşra yaşar`, `busra yasar` | `busra-yasar` |
| `meyrem`, `meryem`, `şenge`, `senge` | `meyrem` |

- Yalnızca `büşra` / `busra` yazıldıysa: "Büşra Tıraş mı (`/durum büşra t`), Büşra Yaşar mı (`/durum büşra y`)?" diye sor ve dur.
- Argüman boşsa: **özet modu** (§2).
- Eşleşme yoksa: geçerli isimleri listele ve dur.
- `gülbahar`, `gulbahar`, `çavlı`, `cavli` yazıldıysa: "Gülbahar'ın görevleri devredildi (`docs/planlar/ANA-PLAN.md §2.2`)." de ve dur.
- İsimden sonra bir görev kimliği geldiyse (`/durum gamze BT3.2`): **devralma modu** (§4.1).

Plan dosyası: `docs/planlar/<klasör>/plan.md`. Günlük: `docs/planlar/<klasör>/gunluk.md`.

## 2. Özet modu (argüman yok)

1. `git fetch origin` çalıştır.
2. Dört aktif planın (gamze, busra-tiras, busra-yasar, meyrem) her birinde `- [x]`, `- [ ]`, `- [-]` ile başlayan **görev satırlarını** say (kabul ölçütü alt maddelerini sayma; görev satırı `- [ ] **<ID> — …**` biçimindedir).
3. Her kişi için sıradaki işi bul (§4'teki seçim kuralıyla, ama hiçbir şeyi değiştirmeden).
4. Şu tabloyu göster:

   | Kişi | Biten `[x]` | Açık PR (`gh pr list`) | Kalan `[ ]` | İptal `[-]` | Sıradaki iş | Bekledikleri |
   |---|---|---|---|---|---|---|

5. `docs/planlar/ANA-PLAN.md §4` içindeki kilometre taşlarından içinde bulunulan haftanın işaretli/işaretsiz olanlarını özetle.
6. `[ ]` olup `origin/main`'de birleşmiş görünen (`git log --grep "<ID>:"`) işler varsa "Bu işler birleşmiş ama planda hâlâ `[ ]`: …" diye belirt.
7. **Hiçbir dosyayı değiştirme, commit veya push yapma.**

## 3. Hazırlık (isimli mod)

1. `git fetch origin`. Kişinin planının başındaki `**Duyuru (YYYY-AA-GG):**` satırlarından 14 günden eski olmayanları kullanıcıya **aynen** göster ve durmadan devam et; ekip haberleri bu satırlarla iletilir.
2. `git status --porcelain` çıktısını kontrol et. Çalışma ağacında başka bir işe ait commit'lenmemiş değişiklik varsa **dur**: değişen dosyaları listele ve kullanıcıdan commit'lemesini, `git stash` yapmasını ya da vazgeçmesini iste.
3. Kişinin planındaki her `[ ]` görev için: `git log origin/main --oneline -F --grep "<ID>:"`. Sonuç varsa bu görev birleşmiştir; `[x]` yapılacaklar listesine al (dosyayı §8'de, yeni dalda güncelleyeceksin).
4. `[ ]` olup elle yapılan (dalı "yok" yazan) görevler için kullanıcıya sor: "<ID> tamamlandı mı?" Evet derse `[x]` listesine al.

## 4. Seçim

1. Plandaki görevleri **yukarıdan aşağıya** sırayla dolaş. İlk `[ ]` görev adaydır.
2. Görevin **Bağımlı** alanındaki her kimlik için `git log origin/main --oneline -F --grep "<ID>:"` çalıştır. Hepsi sonuç veriyorsa görev uygundur. "Bağımlı: —" ise koşul yoktur. Kişinin kendi `[x]` listesindeki kimlikler de sağlanmış sayılır.
3. Görevde **En erken:** tarihi varsa ve bugün o tarihten önceyse görev uygun değildir.
4. Uygun değilse bir sonraki `[ ]` göreve geç.
5. Görev **(P)** veya **(S)** etiketliyse: `docs/planlar/ANA-PLAN.md §6` tablosunda ve §4 kilometre taşlarında o paketin kararı verilmiş mi bak.
   - Karar "yapılacak" ise görevi normal ele al.
   - Karar "ertelendi/iptal" ise görevi atla (Gamze'nin planı bunları `[-]` yapar; sen başkasının planını işaretleme, yalnızca kendi kişinin planında `[-]` yap ve günlüğe nedenini yaz).
   - Karar henüz yoksa görevi atla.
6. Hiçbir görev uygun değilse **dur** ve şunu bildir: hangi görevlerin hangi kimlikleri beklediği, bu kimliklerin sahibi (kimlik harfine değil, görevin `[ ]` satırının bulunduğu plana bak; GC görevleri artık dağıtıldı) ve "Bunlardan birini `/durum <adın> <ID>` ile devralabilirsin. Bu sırada açık PR'ları gözden geçirebilirsin: https://github.com/GamzeNurAslan/YaniBasi/pulls".
7. Seçtiğin görevi kullanıcıya tek satırda söyle ("Sıradaki iş: BT1.3 — Auth repository ve controller") ve **onay beklemeden** devam et.

### 4.1 Devralma modu (`/durum <isim> <ID>`)

`docs/planlar/ANA-PLAN.md §2.1` kuralı geçerlidir.

1. `docs/planlar/*/plan.md` içinde `- [ ] **<ID> ` satırını bul. Yoksa veya görev `[x]`, `[-]` ise bildir ve dur.
2. Görevin bağımlılıklarını §4 madde 2'deki gibi denetle. Birleşmemiş bağımlılık varsa hangisi olduğunu söyle ve dur; kullanıcı onu devralabilir.
3. Plandaki **Dal** için `git ls-remote origin <dal>` ve `gh pr list --head <dal>` çalıştır. Açık PR varsa dur. Uzak dalda yarım iş varsa §5 madde 3'e göre üstüne devam et.
4. Yetki sınırı: içerik inceleme görevinde (`reviewed_by`) kullanıcı metnin yazarıysa dur. Görevin dışında buluta `supabase db push` yapma.
5. Onay beklemeden §5'ten devam et. Dalı açar açmaz §8'deki plan işaretiyle ilk commit'i yapıp push et; başkası aynı işi `git ls-remote` ile dolu görür.
6. Plan dosyasına dokunma; devralmayı günlük girdisine `(devralındı → <ad>, YYYY-AA-GG)` diye yaz. ATDD dosyası görevin planının klasöründe kalır, günlük girdisi işi yapanın günlüğüne yazılır.

## 5. Dal

1. Planda görevin **Dal** alanı yazar.
2. Dal yerelde veya `origin`'de yoksa: `git switch -c <dal> origin/main`.
3. Dal varsa: `git switch <dal>` ve `git rebase origin/main`. Çakışma olursa çözmeyi dene; çözemezsen **dur** ve çakışan dosyaları bildir.
4. Dal "yok (elle)" ise kod değişikliği yapılmaz: §6.5'e göre kullanıcıya talimat ver.

## 6. Uygulama

1. Görevin **Referans** alanındaki belgeleri ve her zaman `docs/kod-kaliplari.md` dosyasını oku; ekran içeren görevlerde `docs/ui/tasarim-kurallari.md` dosyasını da oku. Değiştireceğin dosyaların mevcut hâlini oku.
2. **Kod görevlerinde önce ATDD:** görev `lib/`, `supabase/` veya `test/` altında değişiklik gerektiriyorsa `.claude/skills/atdd/SKILL.md` talimatını **/durum modunda** uygula (onay beklemeden): `docs/planlar/<klasör>/atdd/<ID>.md` dosyası yazılır, tehdit modeli kontrolü yapılır. Ardından **önce testleri** (kabul ölçütleri ve sözleşme satırlarından) yaz, kırmızı olduklarını gör, sonra kodu yaz. Belge/içerik görevlerinde, elle yapılan görevlerde ve K maddelerinde bu adım atlanır.
3. **Adımlar**'ı sırayla uygula. Dosya yolları, sınıf ve fonksiyon adları, imzalar planda yazdığı gibi olmalı.
4. **Kapsam dışına çıkma.** Başka bir görevin işini yapma. Gerekli bir şey eksikse (bağımlılık birleşmiş ama beklenen sınıf yoksa) dur ve bildir.
5. Belgede olmayan küçük bir karar gerekiyorsa ADR'lerle ve `kod-kaliplari.md` ile tutarlı seçeneği seç; günlüğe **"Karar notu:"** satırıyla yaz ve PR açıklamasında belirt.
6. Elle yapılması gereken adımlar varsa (GitHub ayarları, Supabase Dashboard, gerçek cihaz, e-posta kontrolü): kullanıcıya **numaralı** talimat ver, her adımın sonunda neyi görmesi gerektiğini yaz ve "Bitince 'tamam' yaz" de. Kullanıcı onaylayana kadar o adımı tamamlanmış sayma.
7. Paket eklemek gerekiyorsa yalnızca planda yazan `flutter pub add …` komutunu kullan.

## 7. Doğrulama

1. Önce `dart format lib test` (ve varsa `integration_test`) çalıştırıp biçimi düzelt.
2. `.claude/skills/verify/SKILL.md` kapılarının hepsini çalıştır (format, analyze, test, Supabase, yetkilendirme, gizli bilgi, log, kod kalıpları, tasarım yasakları, tıbbi sınır, ATDD kapsamı). `supabase/` değiştiyse `supabase-check` zorunludur; Docker veya Supabase CLI yoksa bunu açıkça bildir ve işi `[~]` yapma.
3. Görevin **Testler** alanındaki testlerin gerçekten yazıldığını ve çalıştığını kontrol et.
4. **Öz-inceleme:** `.claude/skills/red-team/SKILL.md` alanlarını kendi diff'ine uygula. Kritik veya yüksek bulgu varsa düzelt ve 2. adımı tekrarla. Kalan orta/düşük bulguları PR açıklamasının "Bilinen eksikler" bölümüne yaz.
5. Bir kapı başarısızsa düzelt. Düzeltemiyorsan: PR **açma**, durumu günlüğe "Sorun:" olarak yaz, değişiklikleri commit'leyip dalı push et (PR açılmaz) ve kullanıcıya hatanın çıktısıyla bildir.
6. Testi geçirmek için beklenen sonucu zayıflatma, testi silme veya `skip` ekleme.
7. Makinede Flutter 3.47.7 yoksa `.claude/CLAUDE.md` "Ortam" bölümündeki kopya yöntemini kullan.

## 8. Kayıt

1. **Görev PR'ında, 2. maddedeki `[x]` işaretleri dışında plan dosyasına dokunma** (`[~]` yok; çakışmayı önlemek için). Görevin bittiği PR'ın birleşmesiyle `git log`'dan anlaşılır.
2. §3'te birleşmiş bulduğun görevleri `[x]` yap.
3. `gunluk.md` dosyasının **en üstüne** (başlığın hemen altına) girdi ekle:

   ```markdown
   ## YYYY-AA-GG · <ID> · <dal>
   - **Yapılan:** …
   - **Testler:** `flutter test` → N/N geçti; `supabase test db` → …
   - **Sorun / karar:** … (yoksa "Yok")
   - **Sıradaki:** <bir sonraki uygun ID>
   ```

4. Başkasının `plan.md` veya `gunluk.md` dosyasını düzenleme (devralma modunda yalnızca devralınan görevin satırı hariç). `ANA-PLAN.md` dosyasını yalnızca Gamze'nin K maddelerinde düzenle.

## 9. Commit ve push

1. `git add -A` (önce `git status` ile `.env.*.json` gibi commit'lenmemesi gereken dosya olmadığını kontrol et).
2. `git commit -m "<ID>: <kısa özet>"`.
3. `git push -u origin <dal>`.
4. **Asla** `main`'e push, merge veya force push yapma. Kendi dalında gerekiyorsa yalnızca `git push --force-with-lease`.
5. `pre-push` kancası push'u reddederse kancayı atlatma (`--no-verify` kullanma); dal adını kontrol et.

## 10. Rapor

Kullanıcıya şunları ver:

1. Ne yapıldı (madde madde).
2. `/verify` rapor tablosu (kapı, sonuç, kanıt).
3. PR açma bağlantısı: `https://github.com/GamzeNurAslan/YaniBasi/compare/main...<dal>?expand=1`
4. Önerilen PR başlığı (`<ID>: …`) ve şablona göre doldurulmuş PR açıklaması (atdd dosyasının bağlantısı dahil).
5. Önerilen gözden geçirici (`docs/planlar/ANA-PLAN.md §8`) ve ona not: "İncelemek için `/red-team <dal>` kullanabilirsin."
6. Elle yapılacak kalan adımlar varsa liste.
7. Sıradaki iş ve neyi beklediği.

## 11. K maddeleri (haftalık kontrol)

Seçilen görev bir K maddesiyse (`<harf><hafta>.K`):

1. Dal: planda yazan (`chore/<id>-kontrol`), `origin/main`'den.
2. O haftanın **her** görevinin kabul ölçütlerini `main` üzerinde tek tek dene: dosya var mı, test var mı ve geçiyor mu, davranış belgedeki gibi mi. Elle denenmesi gerekenler için kullanıcıya numaralı talimat ver.
3. Testleri çalıştır (§7).
4. Eksik veya hatalı bulduğun her şey için plana, o haftanın K maddesinden hemen önce yeni bir düzeltme görevi ekle: `- [ ] **<harf><hafta>.F<n> — <başlık>**` (Dal, Bağımlı, Amaç, Adımlar, Kabul ölçütleri, Testler alanlarıyla).
5. Günlüğe haftalık özet yaz: ne bitti, ne eksik, hangi F görevleri açıldı.
6. Gamze'nin K maddesindeysen ayrıca `ANA-PLAN.md §4` o haftanın kilometre taşlarını işaretle.
7. K maddesi için de plana dokunmadan commit'le, push et, PR bağlantısını ver (§9, §10).
