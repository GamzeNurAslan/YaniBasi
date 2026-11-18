# Veri katmanı regresyonu — hafta 6 (BT6.1)

- **Yapan:** Büşra Tıraş (Claude Code ile)
- **Tarih:** 2026-11-17 (bulut adımı 2026-11-18)
- **Kod:** `main` @ `53274ef`
- **Ortam:** Windows 11, Flutter 3.47.7, Supabase CLI 2.122.0, yerel Supabase (Docker)

## Özet

| # | Adım | Sonuç |
|---|---|---|
| 1 | Temiz klonda `supabase db reset` + `supabase test db` | ✅ Geçti: kurulum hatasız, pgTAP 208/208 |
| 2 | `supabase db diff --linked` (bulut ile migration farkı) | ✅ Fark yok (2026-11-18; proje önce `INACTIVE` idi, Gamze yeniden açtı) |
| 3a | Her özellik için CRUD, **yerel** | ✅ Geçti: 7/7 |
| 3b | Her özellik için CRUD, **bulut** | ⏸ Yapılmadı: bulut giriş bilgisi yok (bkz. 3. bölüm) |
| 4a | Ağ kesintisi, veri katmanı | ⚠️ Çökme yok, `NetworkFailure` geliyor; ancak okumalarda yaklaşık 15 sn gecikme var (bulgu B1) |
| 4b | Ağ kesintisi, ekranlar (widget testleri) | ✅ Geçti: 12/12 test dosyası; hata mesajı ve "Tekrar dene" çalışıyor |
| 4c | Ağ kesintisi, emülatörde uçak modu | ⏭ Atlandı: yerel emülatör çöktü; 4b'deki 12/12 otomatik ekran testi bu davranışı zaten sınıyor |

## 1. Temiz klon

- **Yöntem:** depo, ayrı bir klasöre `git clone --no-hardlinks` ile kopyalandı. Kurulum ve testler o klasörden çalıştırıldı.
- **Kurulum:** `supabase db reset`: 16 migration ve `seed.sql` hatasız uygulandı.
- **Testler:** `supabase test db`: `Files=10, Tests=208, Result: PASS`.

## 2. Bulut şema farkı

- **İlk deneme (2026-11-17):** `supabase db diff --linked` iki kez `DbConfigLoginRoleStatusError` (bağlantı zaman aşımı) verdi. Neden: `supabase projects list` projeyi `INACTIVE` (paused) gösteriyordu; ücretsiz planda kullanılmayan projeler duraklatılıyor.
- **İkinci deneme (2026-11-18):** Gamze projeyi yeniden açtı (`ACTIVE_HEALTHY`).
  - `supabase migration list --linked`: yerel ve bulut 16/16 aynı.
  - `supabase db diff --linked`: 16 migration gölge veritabanına uygulandı, sonuç **"No schema changes found"**. Bulut şeması migration'larla birebir aynı.

## 3. CRUD (yerel)

Yeni bir test kullanıcısıyla (`@test.com`) gerçek repository'ler üzerinden yapıldı. Deneme dosyası commit'lenmedi.

| Özellik | Adımlar | Sonuç |
|---|---|---|
| Profil | oku, adı güncelle | ✅ |
| Gebelik | ekle, oku, tarih güncelle, sonlandır | ✅ |
| Ölçüm | ekle, listele, düzenle, sil | ✅ |
| Belirti | ekle, listele, sil (düzenleme kapsam dışı) | ✅ |
| Randevu | ekle, listele, düzenle, durum değiştir, sil | ✅ |
| Randevu sorusu | ekle, metni düzenle, cevap notu yaz, işaretle, sil | ✅ |
| Hazırlık listesi | işaretle, oku, işareti kaldır | ✅ |

**Bulut (3b) yapılmadı.** Repoda yalnızca yerel yapılandırma (`.env.local.json`) var. Bulut demo hesaplarının şifreleri özel kanalda tutuluyor (`supabase/README.md`). Bulutta yeni bir test kullanıcısı açmak ise ortak veritabanında, gizli anahtar olmadan silinemeyen bir kayıt bırakırdı.

Bulut şemasının ve yetkilerinin yerelle aynı olduğu 2. adımda doğrulandı. Yerelde aynı şema üzerinde CRUD 7/7 geçti. Bulutta elle bir deneme isteniyorsa demo hesabıyla uygulamadan yapılabilir (GC6.2 cihaz testleri).

## 4. Ağ kesintisi

### 4a. Veri katmanı

- **Yöntem:** istemci dinlenmeyen bir yerel bağlantı noktasına (`http://127.0.0.1:9`) yönlendirildi.
- **Sonuç:** gebelik, ölçüm, belirti, randevu, soru ve hazırlık listesi okumalarının hepsi `NetworkFailure` döndürdü. Hiçbiri çökmedi.
- **Süre:** her biri yaklaşık **15 sn** sürdü. Bkz. **B1**.
- **Profil:** `UnauthorizedFailure` döndürdü (7 ms). Bu bir hata değil: deneme istemcisinde oturum yoktu ve `fetchMine` oturumu ağa çıkmadan kontrol ediyor.

### 4b. Ekranlar

Ağ hatasında hata mesajını ve "Tekrar dene" düğmesini sınayan widget testleri (12 dosya):

- Ana sayfa
- Gebelik takvimi
- Haftalık içerik
- Ölçüm listesi ve formu
- Belirti listesi
- Randevu listesi ve detayı
- Hazırlık listesi
- Profil
- Ortak bileşenler: `AsyncValueView`, `ErrorState`

12/12 dosyanın hepsi `flutter test` içinde geçiyor.

Yalnızca gönderim yapan formlar (giriş, kayıt, şifre sıfırlama, rıza, gebelik düzenleme, belirti ekleme) hatayı formun içinde `userMessageOf` ile gösteriyor.

### 4c. Emülatörde uçak modu

**Atlandı.** Elle emülatör testi denendi, ancak yerel Android emülatörü (Medium Phone API 37) açılırken çöktü ("closed unexpectedly"; düşük RAM uyarısı ve OpenGL hatası). Vakit kaybetmemek için bu adım atlandı. Aynı davranış (ağ hatasında çökme yok, hata mesajı ve "Tekrar dene") 4b'deki 12/12 otomatik ekran testiyle zaten sınanıyor. Gerçek cihazda deneme Büşra Yaşar'ın GC6.2 (cihaz testleri) görevinde yapılabilir.

## Bulgular

| # | Öncelik | Modül | Bulgu | Issue |
|---|---|---|---|---|
| B1 | orta | veri / arayüz | Ağ yokken her okuma yaklaşık 15 sn sonra hata veriyor. postgrest 2.9.1 başarısız okumaları kendiliğinden yeniden deniyor (`PostgrestClientOptions.retryEnabled`, varsayılan açık). Kullanıcı bu sürede yükleniyor göstergesi görüyor. | [#130](https://github.com/GamzeNurAslan/YaniBasi/issues/130) |
| B2 | düşük | gebelik | `PregnancyEditScreen` (`/profil/gebelik`) gebelik hiç yüklenemezse hata mesajı ya da "Tekrar dene" yerine sürekli yükleniyor göstergesi gösterecek. Pratikte bu duruma ulaşılamıyor: router, gebelik yüklenmeden bu rotayı açmıyor (`pregnancyGateProvider`). Issue açılmadı; düzeltme **GC6.1 (arayüz cilası, Büşra Tıraş)** görevine bırakıldı: ekran `AsyncValueView` ile hata ve "Tekrar dene" gösterecek. | GC6.1 |
