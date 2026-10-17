# Yanıbaşı | 7 Haftalık Geliştirme ve Görev Dağılımı (güncel)

> **Güncelleme: 2026-10-18.** Bu belge ekibin ilk görev dağılımının, mimari kararlarla (`docs/adr/`) uyumlu hâle getirilmiş sürümüdür. Kişi sorumlulukları **değiştirilmedi**; yalnızca içerik kararlara göre netleştirildi. Adım adım iş listeleri her kişinin planındadır: [`docs/planlar/`](../planlar/ANA-PLAN.md). Bu özet ile planlar çelişirse **planlar** geçerlidir.

## 1. Projenin amacı

Yanıbaşı, anne adaylarının gebelik sürecini takip edebildiği, kişisel sağlık kayıtlarını tutabildiği, randevularını yönetebildiği ve güvenilir bilgilere ulaşabildiği bir mobil uygulamadır.

Yedi haftalık sürecin hedefi, yalnızca ekran tasarımlarından oluşan bir prototip değil, gerçek veritabanıyla çalışan, test edilebilen ve **Android cihazda** gösterilebilen bir MVP'dir.

- Uygulama tıbbi teşhis koymaz, tedavi önermez. Sağlıkla ilgili içerikler bilgilendirme ve takip amaçlıdır.
- Bu bir okul projesidir. Uygulama **gerçek kullanıcılara açılmayacak**; geliştirme ve demo yalnızca **sentetik (uydurma) verilerle** yapılır.

### Çalışma ilkeleri

- Her haftanın sonunda `main` dalı üzerinden gösterilebilen, çalışan bir çıktı olur.
- Özellikler veri modeli, veri erişimi, arayüz, güvenlik ve testle birlikte tamamlanır.
- Herkesin bir birincil sorumluluk alanı vardır; kimse tek bir teknik işle sınırlı kalmaz.
- Yeni özellikten önce mevcut özelliklerin çalışması, birleştirilmesi ve test edilmesi önceliklidir.
- **`main` dalına doğrudan push yapılmaz.** Her iş kendi dalında yapılır, Pull Request ile ve en az bir ekip üyesinin onayıyla birleştirilir.

## 2. Ekip ve sorumluluklar

| Kişi | Alan | Sahip olduğu ortak dosyalar |
|---|---|---|
| **Gamze Nur Aslan** | Teknik koordinasyon ve uygulama mantığı: uygulama iskeleti, yönlendirme, gebelik hesaplama, ölçüm serileri, hatırlatma zamanı, rapor verisi, uçtan uca test, sürüm | `lib/main.dart`, `lib/app/router.dart`, `lib/app/bootstrap.dart`, `lib/core/config`, `lib/core/errors`, `lib/core/dates`, `lib/core/time` |
| **Büşra Tıraş** | Kimlik doğrulama ve veri işlemleri: Supabase yerel ortamı, tablo migration'ları, repository'ler, controller'lar, ekranların veriye bağlanması, buluta migration uygulama | `supabase/config.toml`, `supabase/migrations/*_create_*.sql`, `lib/core/supabase`, `lib/features/*/data` |
| **Büşra Yaşar** | Gebelik ve sağlık özellikleri, içerik: başlangıç formu, ölçüm formları ve doğrulamaları, haftalık içerik, hazırlık içerikleri, randevu soruları görünümü | `assets/content`, `assets/checklists`, `lib/features/content`, `*_validators.dart` |
| **Meyrem Şenge** | Güvenlik ve kişisel veri: RLS ve GRANT migration'ları, pgTAP testleri, açık rıza ve demo uyarısı, log denetimi, bildirim ve rapor gizliliği, güvenlik raporu | `supabase/migrations/*_rls_*.sql`, `supabase/tests`, `docs/guvenlik`, `lib/features/consent` |
| **Gülbahar Çavlı** | Kullanıcı deneyimi ve günlük kullanım: tema, ortak bileşenler, ekran görünümleri, gebelik kartı ve takvimi, ölçüm listesi ve kilo grafiği, randevu görünümleri, yerel bildirimler, hazırlık listesi, PDF üretimi, APK | `lib/app/theme.dart`, `lib/core/widgets`, `*_view.dart` dosyalarının çoğu |

**Görünüm / ekran ayrımı:** Gülbahar ve Büşra Yaşar, veriye bağlı olmayan `*_view.dart` görünümlerini (veriyi ve geri çağrıları parametre olarak alan widget'lar) yazar. Büşra Tıraş bunları `*_screen.dart` dosyalarında controller'lara bağlar. Böylece aynı dosya üzerinde iki kişi çalışmaz ([`docs/kod-kaliplari.md`](../kod-kaliplari.md)).

**Migration ayrımı:** Büşra Tıraş tabloyu RLS açık ve **kilitli** hâlde oluşturur (politika yok, yetki yok). Meyrem ayrı bir migration ile yetkileri, politikaları ve testleri ekler. Buluta migration'ı yalnızca Büşra Tıraş uygular (yedek: Gamze), yalnızca `main` dalından.

## 3. Haftalık plan (özet)

Önerilen takvim: Hafta 1 = 19–25 Ekim 2026. Gamze ilk gün teyit eder.

| Hafta | Hedef | Hafta sonu demosu |
|---|---|---|
| **0** (ilk gün) | Herkes Flutter 3.47.7 kurar, repoyu klonlar, git kancasını açar ve ilk PR'ını açar. Gamze GitHub dal korumasını açar ve mevcut Supabase şemasını döker. | Herkesin birleşmiş bir PR'ı var |
| **1** | Çalışan temel uygulama: iskelet, giriş/kayıt/şifre sıfırlama (kodla), profil, açık rıza, profil RLS | Kayıt → giriş → rıza → profil; ikinci kullanıcı ilk kullanıcının profilini göremez (pgTAP kanıtı) |
| **2** | Gebelik takibi: hesaplama servisi, `pregnancies` tablosu ve RLS, başlangıç formu, gebelik kartı ve takvimi, haftalık içerik | Gebelik bilgisi girilir; hafta, trimester, kalan gün ve haftalık içerik görünür |
| **3** | Kişisel sağlık günlüğü: kilo, tansiyon, nabız, kan şekeri; liste, düzenleme, silme; kilo grafiği. Belirti günlüğü koşullu (paket S). | Ölçüm eklenir, düzenlenir, geçmiş ve grafik aynı veriyi gösterir |
| **4** | Randevular, sorular, yerel hatırlatma, hastane çantası listesi | Randevu ve soru eklenir, hatırlatma kurulur, liste işaretlenir; uygulama yeniden açılınca veriler yerinde |
| **5** | Kapı kontrolü, ardından doktora hazırlık ve **PDF rapor** (kapı geçilirse) | Kullanıcı rapor için kayıt seçer, PDF'i oluşturur ve paylaşımı kendisi başlatır |
| **6** | Entegrasyon, uçtan uca test, güvenlik matrisi, hata düzeltme | Kayıttan PDF'e kesintisiz senaryo |
| **7** | Final: belgeler, demo verisi, release APK, sunum | Kurulabilir APK, kaynak kod, kurulum rehberi, test kayıtları, sunum |

**Kapı kontrolü (hafta 5 başı, Gamze):** E1–E8 uçtan uca akışı `main` dalında çalışıyorsa, bütün pgTAP testleri yeşilse ve CI yeşilse PDF yapılır. Aksi hâlde hafta 5 çekirdek akışın düzeltilmesine ayrılır ve PDF sonraki sürüme kalır.

## 4. Teknik çalışma kuralları

### Mimari

- Flutter 3.47.7 (stable) + Dart. Mobil hedef: Android.
- Supabase Auth (e-posta + şifre), Supabase PostgreSQL, RLS. Ayrı Node.js/REST API **yok** ([ADR-001](../adr/ADR-001-architecture-and-backend.md)).
- Durum yönetimi: Riverpod 3 (kod üretimi yok). Navigasyon: `go_router` ([ADR-002](../adr/ADR-002-state-management-and-routing.md)).
- Modeller elle yazılır, repository deseni kullanılır ([ADR-003](../adr/ADR-003-data-access-and-data-models.md)).
- Her kullanıcı tablosunda RLS, açık GRANT ve bileşik yabancı anahtar bulunur ([ADR-004](../adr/ADR-004-security-and-rls.md)).
- Mobil uygulamada yalnızca publishable key bulunur; secret/service_role anahtarı asla bulunmaz.
- E-posta doğrulaması **kapalı** (okul projesi; Supabase varsayılan e-posta servisinin kısıtları). Şifre sıfırlama e-postayla gelen **kod** ile yapılır.

### Git ve geliştirme süreci

- `main` dalına doğrudan push yapılmaz. GitHub dal koruması ve repodaki `pre-push` kancası bunu engeller.
- Her görev kendi dalında yapılır: `feature/…`, `test/…`, `docs/…`, `chore/…`, `content/…`. Dal adı planda yazar.
- PR başlığı görev kimliğiyle başlar (`BT1.3: …`). En az bir onay ve yeşil CI olmadan birleştirilmez.
- Tablo veya alan adı değişirse ilgili kişilere haber verilir ve migration ile model aynı hafta güncellenir.
- Gerçek kişisel veya sağlık verisi, şifre, anahtar repoya girmez.

### Bir işin "bitti" sayılması

1. Kod PR ile `main` dalına birleşti.
2. Özellik gerçek veritabanıyla (yerel Supabase veya demo projesi) çalışıyor.
3. Başarılı ve başarısız senaryolar test edildi (birim/widget/pgTAP).
4. Veri erişim politikaları kontrol edildi.
5. Kısa bir demoyla gösterilebiliyor.
6. Plan maddesi işaretlendi, günlük yazıldı.

## 5. MVP kapsamı

**MVP:** Kayıt, giriş, şifre sıfırlama (kodla), profil, açık rıza ve demo uyarısı; gebelik haftası ve gelişim takibi; kaynaklı haftalık içerik; kilo/tansiyon/nabız/kan şekeri günlüğü ve kilo grafiği; randevu, sorular, notlar ve yerel hatırlatma; hastane çantası listesi; kullanıcı bazlı veri güvenliği.

**Kapı koşullu:** PDF rapor (hafta 5).

**Koşullu paket S:** Belirti/ağrı günlüğü (hafta 3, yalnızca çekirdek ölçümler erken biterse).

**Sonraki sürüm:** Rahatla/nefes egzersizleri, uygulama içinden hesap silme, acil kişi kaydetme, yakındaki hastaneler, su/uyku/adım takibi, bebek doğum sonrası modülü, karanlık mod, dil seçeneği.

**Kapsam dışı:** Canlı konum paylaşımı, tek tuşla acil yardım, partner hesabı, AI tabanlı sağlık önerileri, Firebase push bildirimi, fotoğraf albümü.

Ayrıntı: [`docs/mvp-scope.md`](../mvp-scope.md).

## 6. Son karar

Yanıbaşı'nın başarısı, en çok ekranı veya tabloyu geliştirmekle değil, ana kullanıcı senaryosunun kesintisiz çalışmasıyla ölçülecektir. Her hafta sonunda kısa bir demo yapılır, tamamlanan işler gösterilir ve sonraki haftanın öncelikleri belirlenir. Eksik işler açıkça kaydedilir; çalışmayan özellikler tamamlanmış gibi sunulmaz.
