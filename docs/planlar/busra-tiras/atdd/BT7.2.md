---
gorev: BT7.2
sahip: busra-tiras
dal: feature/bt7-demo-verisi
oncelik: orta
threat_model: done
test_katmanlari: [U, R]
etkilenen_dosyalar:
  - supabase/seed.sql
  - supabase/README.md
  - test/unit/seed/demo_seed_sync_test.dart
---

# ATDD — BT7.2: Sentetik demo verisi

> Planda bağımlılık BT6.1; gerekli bütün tablolar (`profiles`, `pregnancies`, `health_measurements`, `appointments`, `appointment_questions`, `checklist_progress`) ve politikaları `main`'de olduğu için erken yapıldı (karar notu, günlük). Hafta 6'da şema değişirse seed BT6.1'de yeniden denenir.

## Persona ve hedef
Ekip üyesi (geliştirme ve demo hazırlığı) `supabase db reset` sonrası boş bir uygulama yerine dolu bir hesapla giriş yapar: Ayşe 24. haftada, ölçümleri, randevuları ve çanta işaretleri var. Elif, iki hesabın birbirinin verisini görmediğini göstermek için ikinci hesaptır. Bütün veri uydurmadır (CLAUDE.md, security-and-privacy §11).

## Kullanıcı hikâyesi
Ekip üyesi olarak yerel veritabanını sıfırladığımda hazır demo hesaplarıyla giriş yapmak istiyorum; böylece her ekranı elle veri girmeden deneyebileyim.

## Kabul ölçütleri (öncelikli, Given/When/Then)
1. [Kritik] AC-1: Given temiz veritabanı, When `supabase db reset`, Then seed hatasız çalışır ve `supabase test db` yeşil kalır (seed satırları pgTAP sayımlarını bozmaz).
2. [Kritik] AC-2: Given seed, When uygulamanın kullandığı Auth uç noktasıyla `ayse.demo@example.com` / `Demo1234!` ve `elif.demo@example.com` / `Demo1234!` giriş yapılır, Then oturum açılır (`auth.users` + `auth.identities`, e-posta doğrulanmış). (plan BT7.2.1–2)
3. [Yüksek] AC-3: Given Ayşe ile oturum, When REST ile okunur, Then profil adı "Ayşe", geçerli rıza (`consent_version` = uygulamadaki `currentConsentVersion`), aktif gebelik `lmp_date = current_date - 168` (24+0 hafta), 10 kilo ve 3 tansiyon ölçümü, 2 randevu (biri geçmiş `completed`, biri yaklaşan `planned`) ve soruları, birkaç çanta işareti görünür. (plan BT7.2.1)
4. [Yüksek] AC-4: Given Elif ile oturum, When aynı tablolar okunur, Then yalnızca Elif'in satırları gelir; Ayşe'nin hiçbir satırı görünmez.
5. [Yüksek] AC-5: Seed'deki çanta `item_key`'leri `assets/checklists/hospital_bag_tr.json` içinde vardır; seed'deki rıza sürümü `currentConsentVersion` ile aynıdır; biri değişirse eşleşme testi kırılır.
6. [Orta] AC-6: Tarihler göreli (`current_date`, `now()`), sabit UUID'ler; seed her `db reset`'te aynı haftayı ve "yaklaşan / geçmiş" ayrımını üretir.
7. [Orta] AC-7: `supabase/README.md` "Demo hesapları" bölümü: yerelde seed hesapları; bulutta seed çalıştırılmaz, demo hesapları uygulamadan kayıtla açılır ve veri elle girilir; bulut şifreleri özel kanalda.
- AC-S1 [Kritik]: Gerçek kişi adı, telefon, adres, T.C. kimlik, gerçek sağlık verisi yok; e-postalar `@example.com`. Şifre `Demo1234!` yalnızca yerel seed içindir (plan BT7.2), bulut demo hesaplarında kullanılmaz. Meyrem seed'i onaylar (plan kabul ölçütü 2).
- AC-S2: Seed `auth.users`'a yalnızca iki satır yazar; `service_role` anahtarı veya gizli bilgi içermez.

## Davranış sözleşmesi
| # | Durum | Dönen / sonuç | AC |
|---|---|---|---|
| 1 | `db reset` | migration'lar + seed hatasız; pgTAP yeşil | AC-1 |
| 2 | Demo hesabıyla doğru şifre | oturum (`200`, `access_token`) | AC-2 |
| 3 | Demo hesabıyla yanlış şifre | `400 invalid_credentials` | AC-2 |
| 4 | Ayşe okur | yalnızca kendi verisi, AC-3'teki sayılar | AC-3 |
| 5 | Elif okur | yalnızca kendi verisi; Ayşe'nin satırı 0 | AC-4 |
| 6 | Şablondan madde silinir veya rıza sürümü değişir | eşleşme testi kırılır | AC-5 |
| 7 | Seed iki kez çalışır (ikinci `db reset`) | aynı sonuç (sıfırdan kurulur) | AC-6 |

Kısmi başarı / "hiçbir şey olmadı": seed tek işlemde çalışır; bir satır hata verirse `db reset` başarısız olur (sessiz yarım seed yok).

## Test eşlemesi
| AC | Test kimliği | Dosya | Tür |
|---|---|---|---|
| AC-1, AC-6 | — | `supabase db reset` (iki kez) + `supabase test db` | veritabanı |
| AC-2, AC-3, AC-4 | R | gerçek istek: yerel Auth + REST ile iki hesap (günlük) | veritabanı |
| AC-5 | U | test/unit/seed/demo_seed_sync_test.dart | birim |
| AC-S1, AC-S2 | — | `/verify` gizli bilgi kapısı; Meyrem incelemesi | statik |

## Kapsam dışı
- Bulut demo hesaplarının oluşturulması (elle, BT7.2.3 yalnızca belgeler); demo senaryosu (G7.2), persona metni (BY7.x).

## Varsayımlar
- Elif'in verisi plan tarafından belirtilmemiş; iki hesap ayrımını göstermek için rıza, 10. haftada bir gebelik ve 2 kilo ölçümü yeterli.
- Saatler UTC yazılır; Türkiye (UTC+3) için yaklaşan randevu 14:00 görünsün diye 11:00 UTC.
