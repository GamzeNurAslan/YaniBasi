# ADR-004: Güvenlik ve RLS yaklaşımı

- **Durum:** Accepted (2026-10-18; ekip ilk toplantıda itiraz ederse güncellenir)
- **Tarih:** 2026-10-17
- **Brif karşılaştırması:** **Modify**. Brif §3.3 ve §18'deki bütün ilkeler doğrulandı. Üç somut ekleme yapıldı: bileşik FK, açık GRANT ve SMTP kısıtına göre auth kapsamı.
- **Ayrıntı:** [security-and-privacy.md](../security-and-privacy.md)

## Bağlam

- Uygulama istemciden doğrudan Supabase'e erişiyor ([ADR-001](ADR-001-architecture-and-backend.md)). Publishable key herkese açık kabul edilmeli, dolayısıyla tek güvenlik sınırı veritabanıdır.
- Veriler sağlık verisidir (KVKK md. 6/1).
- Supabase, mevcut projelerde 30 Ekim 2026'dan itibaren yeni tablolara otomatik `anon`/`authenticated` yetkisi vermiyor.
- Supabase'in varsayılan SMTP'si yalnızca ekip adreslerine, saatte 2 e-posta gönderiyor.

## Karar

1. **RLS:** Bütün `public` tablolarında açık. İşlem başına ayrı politika, `to authenticated`, `(select auth.uid()) = user_id`; `UPDATE` için `using` + `with check`. `for all` kullanılmaz.
2. **Açık GRANT:** Her migration'da tabloya `authenticated` için yalnızca gereken işlemler verilir, `anon` için hiçbir şey verilmez. `profiles` için kolon düzeyinde `UPDATE`.
3. **Bileşik FK:** Alt kayıtlar `(parent_id, user_id) → parent(id, user_id)` ile bağlanır. Böylece başka kullanıcının üst kaydına bağlanma veritabanında engellenir.
4. **İşlem matrisi:** [security-and-privacy.md §3.1](../security-and-privacy.md#31-işlem-matrisi). Profil oluşturma trigger ile yapılır, istemciden profil eklenip silinemez, MVP'de gebelik silinemez.
5. **Fonksiyonlar:** `security definer` gerekiyorsa `set search_path = ''`, şema adıyla tablo referansı, `revoke execute` uygulanır. Görünüm gerekirse `security_invoker = true`.
6. **Migration (Q12 kararı, 2026-10-18):** Tablo migration'ı (`*_create_<tablo>.sql`, Büşra Tıraş) tabloyu RLS açık ve **kilitli** oluşturur: politika yok, `revoke all … from anon, authenticated`. GRANT, politikalar ve pgTAP testleri (`*_rls_<tablo>.sql` + `supabase/tests/database/`, Meyrem) ayrı bir PR ile, tablo PR'ı birleştikten sonra gelir. Tablo kilitli başladığı için iki PR arasında güvenlik açığı oluşmaz; yalnızca tablo istemciden henüz kullanılamaz.
7. **Anahtarlar:** İstemcide yalnızca publishable key. Secret key yalnızca ileride Edge Function ortamında. Sızıntıda anahtar döndürülür.
8. **Auth:** E-posta + şifre. E-posta doğrulaması kapalı; şifre sıfırlama e-postayla gelen kodla (Q4 kararı). Çıkışta kullanıcıya özel durum ve yerel bildirimler temizlenir.
9. **Gizlilik:** Minimum veri, açık rıza kaydı (`profiles.health_data_consent_at`), sentetik test/demo verisi, sağlık verisinin loglanmaması, MVP'de analitik ve hata izleme servisi yok.

## Alternatifler

| Seçenek | Neden seçilmedi / seçildi |
|---|---|
| Yalnızca RLS (bileşik FK yok); `insert` politikasında `exists(select … from pregnancies where user_id = auth.uid())` | Çalışır, ama her alt tabloda alt sorgulu politika yazmayı gerektirir; daha yavaş ve yanlış yazmaya açık. FK, kuralı bildirimsel olarak koyuyor. |
| `for all` tek politika | Supabase belgeleri niyeti gizlediği için işlem başına politika öneriyor |
| Sahipliği yalnızca istemcide atama (`user_id` istemciden) | Güvenilmez. `default auth.uid()` + `with check` seçildi. |
| Otomatik GRANT'lara güvenme | 30 Ekim 2026 sonrası yeni tablolarda çalışmaz; mevcut tablolarda ise `anon` rolüne gereksiz yetki bırakır |
| Profili istemcide `upsert` ile oluşturma | E-posta doğrulaması açıkken kayıt anında oturum yok; trigger daha güvenilir |
| `pregnancy_members` ile paylaşım modeli | MVP dışı |

## Gerekçe

- Supabase RLS belgesindeki kalıplar (işlem başına politika, `to authenticated`, `(select auth.uid())`, `user_id` indeksi) doğrudan uygulandı.
- FK kontrollerinin RLS'den bağımsız çalışması, dolaylı erişim riskini gerçek kılıyor. Brif §18.3 bunu *"İlişkili tablolar üzerinden dolaylı erişim de engellenir"* olarak istiyor; bileşik FK bu gereksinimi karşılıyor.

## Sonuçlar ve ödünleşimler

- (+) Güvenlik kuralları tek bir kalıp izliyor; her tablo için aynı test şablonu kullanılabiliyor.
- (−) Her alt tabloda `user_id` tekrarı ve üst tabloda `unique (id, user_id)` gerekiyor.
- (−) Mevcut tablolar bu kalıba uymuyorsa geçiş migration'ı gerekir (Q1).
- (−) Hesap silme MVP'de manuel kalıyor.

## Güvenlik ve test etkileri

- pgTAP: R1–R15 ([security-and-privacy.md §13](../security-and-privacy.md#13-iki-kullanıcılı-rls-test-senaryoları)), yerel Supabase'de, CI'da `supabase/**` değiştiğinde.
- Uygulama: W8 ve E8 (kullanıcı değişimi).
- Kod incelemesi kontrol listesi: yeni tablo → RLS açık mı, 4 işlem değerlendirildi mi, `with check` var mı, GRANT açık mı, `anon` için yetki yok mu, test var mı?

## Sonuç (2026-11-19)

Karar uygulandı. Public tablolar migration'lar, RLS politikaları, açık GRANT'lar
ve pgTAP testleriyle korunuyor. Güncel R1–R16 matrisi 11 dosya ve 224 testle
yerel Supabase üzerinde geçti; kullanıcı değişiminde istemci önbelleğinin
temizliği ayrıca Flutter testleriyle kapsanıyor.

## Kaynaklar

| Başlık | URL | Kontrol | Desteklediği karar | Sınırlama |
|---|---|---|---|---|
| Supabase: Row Level Security | https://supabase.com/docs/guides/database/postgres/row-level-security | 2026-10-17 | Karar 1, 5 | — |
| Supabase: Securing your API | https://supabase.com/docs/guides/api/securing-your-api | 2026-10-17 | Karar 2, 6 (GRANT ve RLS aynı migration'da) | — |
| Supabase Discussion #45329 | https://github.com/orgs/supabase/discussions/45329 | 2026-10-17 | 30 Ekim 2026 değişikliği | — |
| Supabase: API keys | https://supabase.com/docs/guides/api/api-keys | 2026-10-17 | Karar 7 | — |
| Supabase: Custom SMTP | https://supabase.com/docs/guides/auth/auth-smtp | 2026-10-17 | Karar 8 | Limit değişebilir |
| Supabase: Advanced pgTAP testing | https://supabase.com/docs/guides/local-development/testing/pgtap-extended | 2026-10-17 | Test yaklaşımı | — |
| 6698 sayılı KVKK | https://www.mevzuat.gov.tr/mevzuatmetin/1.5.6698.pdf | 2026-10-17 | Karar 9 | Hukuki görüş değildir |

## Yeniden değerlendirme koşulları

- Partner paylaşımı veya herhangi bir kullanıcılar arası paylaşım eklenirse → politikalar üyelik tablosuna göre yeniden yazılır; özyinelemeli politika riski için `security definer` yardımcı fonksiyon gerekir.
- Storage kullanılmaya başlanırsa → `storage.objects` politikaları ayrı ADR olarak yazılır.
- Gerçek kullanıcıya açılma kararı alınırsa (Q5) → KVKK değerlendirmesi ve hesap silme MVP'ye taşınır.
