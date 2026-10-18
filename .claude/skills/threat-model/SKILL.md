---
name: threat-model
description: Bir görevin kabul ölçütlerini koda başlamadan önce kötüye kullanım senaryolarına çevirir ve test edilebilir güvenlik kabul ölçütleri (AC-S) üretir. Auth, kullanıcıya ait tablo, sağlık verisi, kullanıcı girdisi, bildirim, PDF/paylaşım veya log'a dokunan görevlerde atdd tarafından çağrılır; tek başına da kullanılabilir. Kod veya test yazmaz.
argument-hint: "<görev ID> | <özellik açıklaması>"
---

# /threat-model — güvenliği sonradan aramak yerine baştan gereksinim yap

Argüman: `$ARGUMENTS`

Bu skill yalnızca **gereksinim** üretir. Kod ve test yazmaz.

## Ne zaman

Şunlardan biri varsa: kimlik doğrulama, kullanıcıya ait Supabase tablosu veya RLS, kullanıcı girdisi (form), sağlık verisi (ölçüm, belirti, randevu notu), yerel bildirim, PDF üretme/paylaşma, log/hata mesajı, oturum değişimi. Hiçbiri yoksa "tetikleyici yok" diye tek satır yaz ve dur.

## Yöntem

1. **Varlıklar ve sınırlar.** Hangi veri (kimin?), hangi güven sınırı: uygulama → Supabase (publishable key + kullanıcı JWT'si), kullanıcı A → kullanıcı B, cihaz → kilit ekranı (bildirim), cihaz → başka uygulama (paylaşım). Proje tehdit modeli: [docs/security-and-privacy.md §1](../../../docs/security-and-privacy.md#1-kapsam-ve-tehdit-modeli).
2. **STRIDE-lite** — her kategoride tek soru; uymayanı atla ve atladığını yaz:

   | Kategori | Bu projede soru | Tipik açık |
   |---|---|---|
   | **S** Kimlik sahteciliği | Oturum kimden geliyor? | `user_id` istemciden gönderilip güveniliyor |
   | **T** Kurcalama | İstemciden gelen neye güveniyoruz? | `user_id`, `pregnancy_id` (başkasının), `status` alanı |
   | **R** İnkâr | — | MVP'de denetim kaydı yok; kabul edilmiş risk olarak yaz |
   | **I** Bilgi sızıntısı | Fazlası dönüyor/görünüyor mu? | `select('*')`, hata mesajında SQL, log'da ölçüm değeri, bildirimde doktor adı, PDF dosya adında isim, çıkış sonrası önceki kullanıcının verisi ekranda |
   | **D** Hizmet engelleme | Sınırsız ne var? | sayfalanmayan liste, sınırsız metin alanı (DB `char_length` yok) |
   | **E** Yetki yükseltme | Yetki nerede kontrol ediliyor? | yalnızca arayüzde gizleme; RLS politikası yok veya `with check` eksik; `anon`'a GRANT |

   Bu projede en sık gerçek açıklar **T** (bileşik FK eksikliği, istemciden `user_id`) ve **I**'dır (log, bildirim, oturum değişimi).
3. **Her tehdidi test edilebilir AC'ye çevir.** Saldırganın somut girdisi + gözlenebilir sonuç:
   - Kötü: "Yetkilendirme doğru olmalı."
   - İyi: `AC-S1: B olarak oturum açılıp A'nın ölçüm id'siyle update gönderildiğinde 0 satır etkilenir ve A olarak yeniden okununca değer değişmemiştir (pgTAP, R3).`
   - İyi: `AC-S2: A, pregnancy_id = B'nin gebeliği ile ölçüm eklerse 23503 döner (pgTAP, R7).`
   - İyi: `AC-S3: Kayıt sırasında hata olursa SnackBar'da e-posta veya sunucu mesajı görünmez; yalnızca userMessageOf metni (widget testi).`
   Mümkünse [security-and-privacy §13](../../../docs/security-and-privacy.md#13-iki-kullanıcılı-rls-test-senaryoları) R kimliklerine bağla.
4. **Çıktı.** `atdd` içinden çağrıldıysa AC-S maddelerini atdd dosyasının kabul ölçütleri bölümüne ekle ve `threat_model: done` yaz. Tek başına çağrıldıysa listeyi kullanıcıya ver.
5. **Kabul edilen riskler.** Bilinçli olarak kapsam dışı bırakılan tehdidi gerekçesiyle "Varsayımlar"a yaz (örn. "oturum `shared_preferences`'ta şifresiz; security §6.3'te kabul edilmiş risk"). Sessizce atlanan tehdit kabul edilmiş risk değildir.

Yetkilendirme AC'si çıktıysa `.claude/skills/authz-test/SKILL.md` matrisini de uygula.

## Yapmayacakların

- Genel güvenlik dersi anlatma; her madde bu göreve bağlı olsun. 3 gerçek AC, 15 genel maddeden iyidir.
- Kod veya test yazma.
