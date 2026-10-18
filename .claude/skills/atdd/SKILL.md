---
name: atdd
description: Bir plan görevini (örn. BT1.3) veya plan dışı bir isteği koda başlamadan önce kabul testine dönüştürür — Given/When/Then kabul ölçütleri, zorunlu "hangi durumda ne döner" davranış sözleşmesi tablosu, U/W/R/E test eşlemesi, tehdit modeli kontrolü. Çıktı docs/planlar/<kişi>/atdd/<ID>.md dosyasıdır ve PR ile birlikte commit'lenir. /durum her kod görevine bununla başlar; tek başına /atdd <ID> ile de çalışır.
argument-hint: "<görev ID, örn. BT1.3> | <plan dışı istek>"
---

# /atdd — önce kabul testi, sonra kod

Argüman: `$ARGUMENTS`

Önce `.claude/CLAUDE.md` kurallarını uygula. Bu skill **kod veya test yazmaz**; yalnızca `atdd/<ID>.md` dosyası üretir.

## Neden var

Plan maddeleri "ne yapılacağını" söyler; hata durumlarında **ne döneceğini** her zaman söylemez. En pahalı hata sınıfı "başarı bildiren ama hiçbir şey yapmayan" çağrıdır (örn. RLS sessizce 0 satır güncelledi, ekran "Kaydedildi" dedi). Bu skill, her hata durumunun davranışını koddan **önce** sabitler; testler bu tablodan yazılır.

## Ne zaman

- `/durum` tarafından: kod içeren her görevde (`lib/`, `supabase/`, `test/` değişen görevler), uygulamaya başlamadan önce. **Atlanır:** yalnızca belge/içerik görevleri (`docs/…`, `content/…` dalları), elle yapılan görevler, K maddeleri.
- Tek başına: `/atdd <ID>` veya `/atdd <plan dışı istek>`.

## Adımlar

1. **Görevi bul.** Argüman bir görev kimliğiyse (`[A-Z]+\d\.[A-Z0-9]+`), `docs/planlar/*/plan.md` içinde ara; görev satırını ve bütün alt maddelerini (Dal, Bağımlı, Amaç, Adımlar, Kabul ölçütleri, Testler, Referans) oku. Kimlik değilse plan dışı istektir: kullanıcının adını (`/durum` bağlamından veya `git config user.name`) kullanarak dosya adını `atdd/plan-disi-<kısa-slug>.md` yap.
2. **Bağlamı oku.** Görevin **Referans** belgeleri + `docs/kod-kaliplari.md` + değişecek mevcut dosyalar. Görev ekran içeriyorsa `docs/ui/tasarim-kurallari.md` ve `docs/ui/ekran-akislari.md` (varsa).
3. **Netleştirme soruları — kullanıcıya sorma, belgelerden cevapla.** Aşağıdaki kategorilerin her biri için cevabı plan ve belgelerden çıkar ve kaynağını yaz (`(plan.md BT1.3)`, `(data-model §5.2)`):
   - Kim kullanıyor (persona), neden (hedef)
   - Happy path (adım adım, somut girdi/çıktı)
   - En az 2 hata/sınır senaryosu
   - Davranış sözleşmesi (adım 4) — **atlanamaz**
   - Kapsam dışı (ne yapılmayacak)
   - Etkilenen dosyalar, bağımlı görevler
   - Güvenlik/gizlilik kısıtı (RLS, log, rıza)
   - Test katmanları (U/W/R/E kimlikleri, `docs/testing-strategy.md`)

   Belgelerde cevabı **olmayan** bir soru kalırsa uydurma: ADR'lerle tutarlı en makul varsayımı **Varsayımlar** bölümüne "varsayım" diye yaz. Varsayım veri modelini, RLS'yi veya tarih hesabını değiştiriyorsa (🔒 kararlar) **dur** ve kullanıcıya sor.
4. **Davranış sözleşmesi tablosu (zorunlu).** Her yeni fonksiyon/ekran/tablo için:

   | # | Durum | Dönen değer / hata türü | Yan etki | Kullanıcı ne görür | AC |
   |---|---|---|---|---|---|
   | 1 | Happy path | | | | |
   | 2 | Girdi geçersiz/eksik | (ör. form doğrulaması; DB'de `23514` → `ValidationFailure`) | | | |
   | 3 | Kayıt yok | | | | |
   | 4 | Yetkisiz (oturum yok / başkasının kaydı / RLS) | (`42501` → `UnauthorizedFailure`; başkasının satırı → 0 satır) | | | |
   | 5 | Ağ / Supabase hatası | (`NetworkFailure`) | | | |
   | 6 | Çakışma (unique) | (`23505` → `ConflictFailure`) | | | |
   | 7 | **Kısmi başarı** (ör. kayıt oldu, bildirim kurulamadı) | | | | |
   | 8 | **Hiçbir şey olmadı ama hata da yok** (ör. update 0 satır) | | | | |

   Uygulanmayan satırı sil ve nedenini tablonun altına yaz. Kurallar:
   - **7 ve 8 pazarlıksız.** "Olmaz" yazılmaz; olursa ne döneceği yazılır. Sessiz başarı yasak.
   - **Boş sonuç ile yetkisizlik ayrılır.** `anon` için boş liste kabul edilmez (GRANT yok → `42501`). Başkasının kaydını okuma 0 satır döner (RLS); bunun "kayıt yok" ile aynı göründüğü ve testte sahibinin verisinin **var olduğunun** ayrıca doğrulanacağı yazılır.
   - **Başarı doğrulanabilir olmalı:** "kaydedildi" iddiası, yeniden okunan veriye bağlanır (controller kaydettikten sonra yeniden getirir).
5. **Tehdit modeli kontrolü (zorunlu).** Görev auth, kullanıcıya ait tablo, kullanıcı girdisi, sağlık verisi, bildirim, dosya/paylaşım (PDF) veya log'a dokunuyorsa `.claude/skills/threat-model/SKILL.md` talimatını uygula ve çıkan `AC-S<n>` maddelerini kabul ölçütlerinin **içine** ekle. Dokunmuyorsa `threat_model: not-applicable` + tek cümle gerekçe.
6. **Dosyayı yaz:** `docs/planlar/<görev sahibinin klasörü>/atdd/<ID>.md` (aşağıdaki şablon). Dosya varsa üzerine yazmadan önce oku; yalnızca eksikleri tamamla ve "Güncellendi: tarih" satırı ekle.
7. **Onay:**
   - `/atdd` tek başına çağrıldıysa: dosya yolunu ver, "Varsayımları kontrol et; onaylıyorsan `devam` yaz" de ve **dur**.
   - `/durum` içinden çağrıldıysa: durma. Kabul ölçütlerini ve sözleşmeyi uygularken **önce testleri** yaz (kırmızı), sonra kodu (yeşil). Dosya PR'a dahil edilir; gözden geçirici varsayımları PR'da kontrol eder. Adım 3'te 🔒 bir varsayım çıktıysa yine dur.

## Şablon

```markdown
---
gorev: <ID veya plan-disi-slug>
sahip: <klasör adı>
dal: <plandaki dal>
oncelik: kritik | yuksek | orta | dusuk
threat_model: done | not-applicable   # boş bırakılamaz
test_katmanlari: [U, W, R, E]          # yalnızca kullanılanlar
etkilenen_dosyalar:
  - <yol>
---

# ATDD — <ID>: <başlık>

## Persona ve hedef
<kim, hangi durumda, neden>

## Kullanıcı hikâyesi
<persona> olarak, <yetenek> istiyorum; böylece <fayda>.

## Kabul ölçütleri (öncelikli, Given/When/Then)
1. [Kritik] AC-1: Given …, When …, Then …
2. [Yüksek] AC-2: …
3. [Orta] AC-3: …
- AC-S1 (tehdit modelinden): …

## Davranış sözleşmesi
<adım 4 tablosu>
Kısmi başarı: …
Hiçbir şey olmadı ama hata yok: …
Boş sonuç ↔ yetkisizlik: …

## Test eşlemesi
| AC | Test kimliği | Dosya | Tür |
|---|---|---|---|
| AC-1 | U1 | test/unit/... | birim |

## Kapsam dışı
- …

## Varsayımlar
- … (kaynak / neden makul)

## Bilinmeyenler
- …

## Sorular ve cevaplar (kaynaklı)
1. Soru → Cevap (kaynak)
```

## Kurallar

- Planla çelişen bir kabul ölçütü yazma; plan esastır. Plan eksikse varsayım olarak yaz.
- Kabul ölçütlerinde öncelik etiketi zorunlu; en az 1 happy path + 2 hata/sınır senaryosu.
- Her sözleşme satırı en az bir teste bağlanır; tabloda olmayan hata durumu test edilmemiş sayılır.
- Gerçek kişisel veri örneği kullanma; örnek e-postalar `a@test.com`, `ayse.demo@example.com`.
