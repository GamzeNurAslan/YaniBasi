# Yanıbaşı final demo senaryosu

## Amaç ve sınırlar

Bu akış, Yanıbaşı'nın yalnızca sentetik verilerle çalışan bulut demo
projesinde yaklaşık 10-12 dakikada gösterilmesi içindir. Gerçek kişi bilgisi,
sağlık verisi, parola veya erişim anahtarı ekrana yansıtılmaz.

Ana persona **Ayşe**'dir: 24. haftasında olan, gebelik sürecini tek bir
yerden takip etmek isteyen sentetik bir kullanıcı. Persona metninin asıl
kaynağı [Ayşe persona belgesi](icerik/persona-ayse.md)'dir (BY7.3). Bu senaryo
onun Ayşe/24. hafta tanımı ve BT7.2 seed verisiyle uyumludur.

## Roller ve demo hesapları

| Rol | Kişi | Demo hesabı | Görevi |
|---|---|---|---|
| Sunucu | Gamze | `ayse.demo@example.com` | Akışı, ekranlar arası bağı ve kapanışı anlatır. |
| Kullanıcı sesi | Büşra Yaşar | Ayşe personası | Ayşe'nin ihtiyacını kısa, gündelik cümlelerle aktarır. |
| Veri/güvenlik doğrulaması | Büşra Tıraş veya Meyrem | `elif.demo@example.com` | Son adımda ikinci kullanıcının Ayşe verilerini göremediğini gösterir. |
| Görsel akış desteği | Gülbahar | — | Gerekirse kartların ve ekranların kullanıcıya ne anlattığını açıklar. |

Parolalar ve bulut projesi erişim bilgileri yalnızca ekibin özel kanalında
tutulur. Sunum sırasında parola yazılırken ekran projeksiyondan kısa süreliğine
alınır ya da giriş önceden tamamlanır.

## Sunum akışı

| Süre | Konuşan | Ekran | Yapılacak işlem ve söylenecek mesaj | Başarı sinyali |
|---|---|---|---|---|
| 0:00-0:45 | Gamze | Açılış / giriş | “Yanıbaşı, gebelik sürecindeki bilgileri takip etmeyi kolaylaştıran öğrenci projemizdir. Gösterimde yalnızca sentetik Ayşe hesabını kullanıyoruz.” | Uygulama bulut demo projesine bağlı ve giriş ekranı hazırdır. |
| 0:45-1:15 | Büşra Yaşar, ardından Gamze | Giriş | “Ayşe 24. haftasında; gebelik bilgisini, ölçümlerini ve randevularını tek yerde görmek istiyor.” Gamze Ayşe demo hesabıyla giriş yapar. | Ana sayfa açılır; kişisel veri yerine yalnızca sentetik hesap görünür. |
| 1:15-2:30 | Gamze | Ana sayfa / gebelik ilerleme kartı | Gebelik haftası, trimester, tahmini doğum tarihi ve kalan günler gösterilir. “Bu değerler takvim tarihinden değil, kayıtlı gebelik tarihinden hesaplanıyor.” | Ayşe için 24. hafta civarı ilerleme bilgisi ve TDT görünür. |
| 2:30-3:20 | Gülbahar veya Gamze | Haftalık içerik ve takvim | Bu haftanın içeriğine girilir, sonra takvimden aynı hafta vurgulanır. “Ana sayfa, içerik ve takvim aynı gebelik hesabını kullanıyor.” | Üç ekrandaki hafta bilgisi tutarlıdır. |
| 3:20-4:40 | Gamze | Takip / ölçüm ekleme | Ayşe için hazır kilo ve tansiyon kayıtları gösterilir; kısa bir yeni ölçüm eklenir veya mevcut örnek düzenlenir. “Geçmiş listesi ile kilo grafiği aynı kayıtları gösteriyor.” | Yeni/değişen kayıt listede görünür; grafik tutarlı güncellenir. |
| 4:40-6:00 | Gamze | Randevular / randevu detayı | Yaklaşan randevu açılır, iki soru ve not gösterilir. “Ayşe bu ekranı doktor görüşmesinden önce sorularını unutmamak için kullanıyor.” | Randevu ayrıntısında not ve iki soru görünür; hatırlatma durumu uygun biçimde görünür. |
| 6:00-6:45 | Gülbahar veya Gamze | Hazırlık listesi | Hastane çantası gibi bir listedeki madde işaretlenir. Uygulama yeniden açıldığında işaretin korunduğu belirtilir. | İşaretlenen madde tamamlanmış görünür. |
| 6:45-8:15 | Gamze | Rapor seçimi / önizleme | Bir randevu ve ilgili kayıtlar seçilerek rapor önizlemesi açılır. “Rapor yalnızca Ayşe'nin kendi seçtiği verileri içerir; paylaşım ancak kullanıcının başlatmasıyla olur.” | Önizlemede Ayşe'nin seçtiği veriler görünür; paylaşım işlemi başlatılmadan önce onay gerekir. |
| 8:15-9:30 | Gamze, Büşra Tıraş veya Meyrem | Çıkış, giriş ve boş başlangıç formu | Ayşe çıkış yapar. Ardından Elif demo hesabıyla giriş yapılır. “İki kullanıcının verisi birbirinden ayrıdır; Elif Ayşe'nin gebelik, ölçüm ve randevu kayıtlarını göremez.” | Elif'te boş başlangıç formu açılır; Ayşe verileri hiçbir ekranda görünmez. |
| 9:30-10:00 | Gamze | Ana ekran veya kapanış slaytı | “Yanıbaşı; gebelik özetini, takip kayıtlarını, randevuları, hazırlığı ve kullanıcı denetimindeki raporu tek akışta birleştiriyor.” | Demo hesabı açık bırakılmadan veya tekrar Ayşe hesabına dönülmeden gösterim kapatılır. |

## Prova kaydı

Prova, gerçek final cihazı ve bulut demo projesiyle yapılır.

| Tarih | Cihaz / Android sürümü | Yürüten | Sonuç | Not |
|---|---|---|---|---|
| 2026-11-28 | Redmi Note 13 Pro 5G / Android 14 | Gamze | [x] Başarılı | Ayşe'nin 24+0 akışı; ölçüm, randevu, hazırlık, rapor önizleme, tehlike işaretleri ve kalıcılık doğrulandı. Elif hesabında Ayşe verileri görünmedi. |

## Demo öncesi kontrol listesi

- [x] Bulut demo projesinin aktif olduğu kontrol edildi; gerekliyse Supabase Dashboard'dan geri yüklendi.
- [x] O haftanın migration'ları bulutta doğrulandı.
- [x] Ayşe ve Elif demo hesapları, yalnızca sentetik verilerle hazır.
- [ ] Rıza metni v2'ye geçti (BT7.H2, 2026-11-28; Health Connect paragrafı): Ayşe ve Elif bulut hesaplarıyla sunumdan önce bir kez giriş yapılıp yeni metin onaylandı. Yapılmazsa girişten sonra ana sayfa yerine rıza ekranı açılır.
- [x] `main` dalındaki güncel uygulama kodunun release APK'sı gerçek cihazda bulut demo yapılandırmasıyla çalıştı.
- [x] Yukarıdaki akış baştan sona, Ayşe ve Elif hesaplarıyla prova edildi.
- [ ] Telefon şarjlı; ekran kilidi/uyku süresi gösterimi kesmeyecek; bildirim izni randevu senaryosuna uygun.
- [ ] İnternet bağlantısı test edildi; Wi-Fi sorunu için mobil veri hazır.

## Yedek plan

| Sorun | Yedek hareket | Korunan mesaj |
|---|---|---|
| Bulut projesi veya internet erişilemiyor | Aynı release APK'nın kurulu ve Ayşe hesabıyla önceden giriş yapılmış olduğu yedek telefona geçilir. | Akışın ekranları ve sentetik veriyle çalışma deneyimi gösterilir. |
| Giriş veya parola ekranı sorun çıkarıyor | Parola ekrana yansıtılmadan, önceden oturum açılmış cihazla ana sayfadan devam edilir. | Gerçek parola veya anahtar paylaşılmaz. |
| Bir kayıt beklenen yerde görünmüyor | Hazır örnek kayda dönülür; yeni kayıt ekleme adımı atlanır ve mevcut liste/grafik/randevu ilişkisi gösterilir. | Tutarlı, mevcut sentetik veri üzerinden özellik anlatılır. |
| Bildirim zamanında görünmüyor | Randevu ayrıntısı ve izin durumunu göster; gerçek cihazda yapılan kontrol kaydına atıf yap. | Bildirim izni reddedilse de randevu akışının çalıştığı vurgulanır. |
| Projeksiyon veya ana telefon kullanılamıyor | Yedek telefon kullanılır; gerekirse ekrana yansıtma yerine doğrudan cihaz üzerinden küçük grupla devam edilir. | Aynı release sürümü ve aynı sentetik hesap kullanılır. |

## Sunumdan sonra

- Prova satırını tarih, cihaz ve sonuçla güncelle.
- Yaşanan aksaklığı ve alınan önlemi günlük kaydına yaz.
- G7.2 plan maddesini ancak prova başarılı olduktan sonra `[x]` olarak işaretle.
