---
name: red-team
description: Bir PR'ı (veya mevcut dalı) birleştirmeden önce bağımsız olarak inceler — plan görevinin kabul ölçütleri ve atdd sözleşmesi karşılanmış mı, güvenlik/RLS, doğruluk, kod kalıpları, tasarım kuralları, tıbbi sınır, kapsam ve gereksiz karmaşıklık. Gözden geçiricinin (1 onay kuralı) GitHub'a yapıştırabileceği bulgu listesi ve "onayla / değişiklik iste / engelle" kararı üretir. Kodu değiştirmez.
argument-hint: "<dal adı> | <PR numarası> | (boş = mevcut dal)"
---

# /red-team — birleştirmeden önce bağımsız inceleme

Argüman: `$ARGUMENTS`

Bu skill **kod yazmaz, düzenlemez.** Yalnızca okur ve bulgu üretir.

## Hazırlık

1. `git fetch origin`.
2. Hedef:
   - Dal adı → `origin/<dal>`.
   - PR numarası → `git fetch origin pull/<n>/head:pr-<n>` ve `pr-<n>`.
   - Boş → mevcut dal.
3. Diff: `git diff origin/main...<hedef>` ve `git log origin/main..<hedef> --oneline`.
4. Görev kimliğini commit/PR başlığından al (`BT1.3:`); planındaki görevi, `atdd/<ID>.md` dosyasını (varsa) ve görevin **Referans** belgelerini oku.

## İnceleme alanları

1. **Kabul ölçütleri:** plandaki her kabul ölçütü ve atdd'deki her AC karşılanmış mı? Karşılanmayanı tek tek yaz.
2. **Davranış sözleşmesi:** atdd tablosunun her satırının kodda karşılığı var mı? Üçünü ayrıca ara: **sessiz başarı** (hiçbir şey yapmadan "kaydedildi"), **boş sonuç ↔ yetkisizlik karışması**, **kısmi başarı** (yarısı olup tam başarı bildirme). atdd dosyası yoksa ve görev kod içeriyorsa bu bir `test-gap` bulgusudur.
3. **Güvenlik:** yeni tabloda RLS + GRANT + `with check` + bileşik FK; `anon`'a yetki yok; `user_id` istemciden gönderilmiyor; secret yok; log'da sağlık verisi/e-posta/token yok; kullanıcıya `e.toString()` gösterilmiyor; kullanıcıya özel sağlayıcı `currentUserIdProvider`'ı izliyor; bildirim metni nötr ([security-and-privacy](../../../docs/security-and-privacy.md)).
4. **Doğruluk:** tarih kuralları (`CalendarDate`, `clockProvider`, `date` için `toIso8601String` yok), `timestamptz` UTC yazılıp yerel okunuyor, hata eşleme `guardSupabase` ile, `ref.mounted` kontrolü.
5. **Mimari ve kalıplar:** view/screen ayrımı, Supabase yalnızca `data/` altında, elle yazılmış model + gidiş-dönüş testi, `select('*')` yok, listeler sınırlı ([kod-kaliplari](../../../docs/kod-kaliplari.md)).
6. **Testler:** U/W/R kimlikleri görevde istendiği gibi var mı; her ekranda yükleniyor/boş/hata/veri; yetkilendirme testi mock'lu değil (pgTAP); test zayıflatılmamış veya `skip` edilmemiş.
7. **Tasarım:** [tasarim-kurallari.md](../../../docs/ui/tasarim-kurallari.md) §4 yasakları (mor tonlar, `fromSeed`, degrade, yapay zekâ ikonları, değer renklendirme); renkler `AppColors`'tan; ekran görüntüsü eklenmiş.
8. **Tıbbi sınır:** tanı/yorum/tedavi ifadesi yok; uyarı metinleri `Disclaimers`'tan ([content-strategy §5](../../../docs/content-strategy.md#5-tıbbi-sınırlar)).
9. **Kapsam:** görevde olmayan değişiklik (başka görevin işi, plansız paket, başkasının `plan.md`/`gunluk.md`'si) var mı? Uygulanmış bir migration değişmiş mi (kesin engel)?
10. **Gereksiz karmaşıklık:** gereksiz soyutlama, kullanılmayan kod, spekülatif genelleme, gereksiz dosya. Daha basit bir çözüm varsa öner.

## Çıktı

```markdown
## İnceleme — <ID>: <başlık> (<dal>)
**Karar:** ✅ Onayla | ⚠️ Değişiklik iste | ⛔ Engelle

### Bulgular
| Önem | Alan | Dosya:satır | Sorun | Öneri |
|---|---|---|---|---|
| yüksek | güvenlik | lib/…:42 | … | … |

### Kabul ölçütleri
- [x] … · [ ] … (eksik: …)

### İyi yapılanlar
- …
```

- **Önem** yalnızca: `kritik`, `yüksek`, `orta`, `düşük`. **Alan** yalnızca: `kabul`, `sözleşme`, `güvenlik`, `doğruluk`, `mimari`, `test`, `tasarım`, `tıbbi-sınır`, `kapsam`, `karmaşıklık`.
- **Engelle:** kritik güvenlik/doğruluk bulgusu, uygulanmış migration değişikliği, secret, gerçek kişisel veri, kırmızı CI.
- **Değişiklik iste:** yüksek/orta bulgu.
- **Onayla:** yalnızca düşük bulgu veya hiç bulgu yok.
- Bulgu uydurma; her bulgu dosya:satır ve gerekçe içerir. Bulgu yoksa boş tablo yaz.

Kullanıcıya: kararı, tabloyu ve "Bu metni GitHub'da PR → Files changed → Review changes kutusuna yapıştırabilirsin" notunu ver. Onayı GitHub'da **gözden geçirici kendisi** verir; bu skill onay vermez.
