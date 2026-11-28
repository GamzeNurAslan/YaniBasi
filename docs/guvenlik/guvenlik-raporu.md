# Yanıbaşı güvenlik raporu

- **Tarih:** 2026-11-28 · **Sürüm:** `main` (M7.3 sonrası) · **Hazırlayan:** Meyrem Şenge
- **Durum:** Son hâl. Bulut şema/RLS karşılaştırması (M7.1) ve demo verisi doğrulaması (M7.3) tamamlandı.
- **Kapsam:** Bu belge teknik bir değerlendirmedir, **hukuki görüş değildir**. Uygulama bir okul projesidir, gerçek kullanıcıya açılmaz ve yalnızca sentetik veri kullanır ([security-and-privacy.md §10, Q5](../security-and-privacy.md)).

Her iddianın yanında kanıtı (dosya, test veya CI) yazılıdır. Kanıtı olmayan bir şey iddia edilmez; olmayanlar "Sınırlamalar" ve "Bekleyenler" bölümündedir.

## 1. Tehdit modeli

Uygulama gebelik tarihleri, tansiyon/kilo/kan şekeri ölçümleri, belirtiler ve randevu notları gibi sağlık verisi işler (KVKK md. 6/1: özel nitelikli kişisel veri). Ana tehditler ve savunmalar ([security-and-privacy.md §1](../security-and-privacy.md#1-kapsam-ve-tehdit-modeli)):

| Tehdit | Savunma | Kanıt |
|---|---|---|
| Başka kullanıcının verisini okuma/değiştirme | RLS (satır düzeyi güvenlik) | pgTAP R1–R4 ([matris](test-matrisi.md)) |
| Sahipliği değiştirme (`user_id = B`) | `WITH CHECK` | pgTAP R5, R6 |
| Başkasının üst kaydına bağlanma | Bileşik FK | pgTAP R7, R8 |
| Oturumsuz erişim | `anon` için GRANT yok, politikalar `to authenticated` | pgTAP R9, R14 |
| Anahtar sızıntısı | İstemcide yalnızca publishable key | §3.4 |
| Çıkıştan sonra önceki kullanıcının verisinin ekranda kalması | Oturuma bağlı sağlayıcılar | Flutter testleri (R16) |
| Kilit ekranında hassas veri | Nötr bildirim metni | §3.6 |
| Log ve hata mesajı sızıntısı | Log kuralları ve denetim | §3.5 |

## 2. Test kanıtları

| Kanıt | Sonuç |
|---|---|
| `supabase db reset && supabase test db` (yerel, 2026-11-19) | 11 dosya, **224 test**, `Result: PASS` |
| `flutter analyze` / `flutter test` | sorun yok / **716/716** geçti |
| pgTAP dosyaları | `supabase/tests/database/010 … 090` (RLS açık, profiller, gebelikler, ölçümler, belirtiler, randevular, sorular, işaretler, hesap silme) |
| Matris | [test-matrisi.md](test-matrisi.md): R1–R16 × 7 tablo; uygulanabilir hücrelerde ✗ yok |
| CI | `.github/workflows/ci.yml`: `flutter` işi (format, analyze, tasarım yasakları, test) ve `database` işi (`supabase test db`); `main`'e birleşen her PR'da yeşil, ör. #157 |
| Elle deneme sonuçları | [test-sonuclari.md](test-sonuclari.md): `profiles` (M1.4) ve `health_measurements` (M3.1) iki hesapla gerçek isteklerle denendi |

## 3. Uygulanan önlemler

### 3.1 RLS ve açık GRANT
- Her kullanıcı tablosunda RLS açık; yeni tablolar önce kilitli oluşturulur (`*_create_*` migration'ları), yetki ayrı `*_rls_*` migration'ıyla verilir. Kanıt: `010-rls-enabled.test.sql` (R14).
- GRANT yalnızca işlem matrisindeki işlemler için verilir; `anon` rolüne hiçbir tabloda yetki yoktur. Politikalar `to authenticated`, `for all` kullanılmaz. Kanıt: ölçüm, belirti, randevu, soru ve işaret tablolarının testlerindeki `table_privs_are` ve `policies_are` satırları (040–080); `profiles` ve `pregnancies` için yetki sınırları R9–R13 testleriyle sınanır (020, 030).
- `checklist_progress` üzerinde UPDATE yoktur; `pregnancies` ve `profiles` için silme yetkisi yoktur (R11, R13). Kanıt: 080, 030, 020.

### 3.2 Bileşik yabancı anahtar
Alt kayıtlar `(üst_id, user_id)` çiftiyle üst kayda bağlanır; A, kendi kaydını B'nin gebeliğine veya randevusuna bağlayamaz. Kanıt: pgTAP R7 (040, 050, 060, 080) ve R8 (070).

### 3.3 Hesap silme
`auth.users` satırı silinince profil, gebelik, ölçüm, belirti, randevu, soru ve işaret satırları cascade ile silinir; başka kullanıcının satırları etkilenmez. Kanıt: `090-account-deletion.test.sql` (R15, 16 test).

### 3.4 Anahtar yönetimi
- Uygulamada yalnızca publishable key bulunur; `service_role` / secret key hiçbir kaynakta yoktur. Kanıt: `git grep -i "service_role\|sb_secret" -- lib android .github test` boş (2026-11-19).
- `.gitignore`, `.env`, `.env.*` ve `env.json` dosyalarını hariç tutar; yalnızca `.env.example.json` commit'lenir.
- `--dart-define` değerleri gizli sayılmaz; koruma RLS'tedir ([§2](../security-and-privacy.md#2-anahtarlar-ve-istemci-yapılandırması)).

### 3.5 Rıza ve log kuralları
- Rıza kutusu işaretsiz başlar, sürüm `2026-12-v2` (`lib/features/consent/domain/consent_texts.dart`; v2 Health Connect'ten okunan dört türü, okumanın yalnızca kullanıcı başlatınca yapıldığını ve iznin nasıl geri alınacağını ekledi, BT7.H2), geri alınabilir; kayıt ve rıza ekranlarında "öğrenci projesi" uyarısı vardır.
- `lib/` log denetimi yapıldı: [log-denetimi.md](log-denetimi.md). Bulunan 2 bulgudan B1 (`Supabase.initialize` varsayılan `debug`) `debug: false` ile kapatıldı, B2 (yalnızca debug'da hata türü ve SQLSTATE kodu) düşük riskli olduğu için kabul edildi; `test/unit/security/log_rules_test.dart` regresyon testidir. Sağlık verisi `print`/`debugPrint`/`log` ile yazılmaz; kullanıcıya `e.toString()` gösterilmez (`userMessageOf`).

### 3.6 Bildirim ve rapor gizliliği
- Bildirim metni nötrdür: başlık "Yanıbaşı", gövde "Yaklaşan randevun var: HH:mm". Doktor adı, yer, not ve randevu başlığı **parametre olarak bile yoktur**. Kanıt: `lib/features/appointments/domain/reminder_text.dart`, `test/unit/appointments/reminder_text_test.dart`.
- Çıkışta bildirimler iptal edilir (`cancelAll`). Kanıt: `test/unit/appointments/reminder_sync_test.dart`.
- Kesin alarm izni (`SCHEDULE_EXACT_ALARM`) istenmez; izin reddi randevu kaydını bozmaz.
- PDF raporu yalnızca cihazda üretilir; ağa veya Storage'a gönderilmez (`git grep -i "storage\|upload" -- lib/features/report` boş). Paylaşmadan önce bilgilendirme diyaloğu çıkar, dosya adı `yanibasi-rapor-YYYYMMDD.pdf`'dir (ad ve e-posta yok), geçici dosya paylaşım bitince, iptalde ve hatada silinir. Kanıt: `test/unit/report/report_share_test.dart`, `test/widget/report/report_preview_screen_test.dart`.
- Çıkış ve kullanıcı değişiminde önceki kullanıcının verisi ekranlarda kalmaz: ana sayfa, ölçüm, randevu ve rapor önizleme. Kanıt: `test/widget/security/` altındaki dört dosya.

## 4. Bilinen sınırlamalar

1. **Oturum cihazda şifresiz saklanır.** `supabase_flutter` varsayılan olarak oturumu `shared_preferences`'ta tutar; kilitli telefon ve cihaz şifrelemesine güvenilir. Güvenli depolamaya geçilmedi.
2. **Hesap silme manuel.** Uygulama içinde "hesabımı sil" akışı yoktur; silme Dashboard'dan yapılır (cascade `090` ile test edilir, arayüzü yok).
3. **Uzman incelemesi yok.** Politikalar ve testler ekip içinde yazıldı ve gözden geçirildi; bağımsız bir güvenlik uzmanı incelemedi.
4. **Mock'lu arayüz testleri RLS kanıtı değildir.** Çıkış/giriş testleri (R16) kullanıcıya göre sahte depolarla çalışır; gerçek RLS yalnızca pgTAP ile kanıtlanır.
5. **Gerçek cihaz denemeleri yapılmadı.** Bildirimin gelmesi, yeniden başlatma sonrası, izin reddi, kilit ekranı görünümü ve PDF'in paylaşım penceresi gerçek telefonda denenmedi (okul projesi, kapsam dışı kalındı). Debug APK derlemesi de doğrulanmadı.
6. **Kolon düzeyinde UPDATE kısıtı yok.** Sahiplik `WITH CHECK` ve bileşik FK ile korunur (M2.1, M3.1 kararı).
7. **Ağ yokken ekranlar uzun süre yükleniyor kalır** (issue #130; güvenlik değil, kullanılabilirlik).

## 5. Gerçek kullanıcıya açılırsa yapılacaklar

Aşağıdakiler yapılmadan uygulama gerçek gebelere dağıtılmamalıdır ([security-and-privacy.md §10](../security-and-privacy.md)). ⚖️ işaretliler hukuki değerlendirme gerektirir:

1. ⚖️ Veri sorumlusunun kim olduğu ve aydınlatma metni (KVKK md. 10).
2. ⚖️ Açık rıza metninin ve sağlık verisi için "yeterli önlemler"in (md. 6/4) hukuken incelenmesi.
3. ⚖️ Supabase sunucu bölgesi ve yurt dışına aktarım güvencesi (md. 9).
4. ⚖️ Saklama süresi ve ilgili kişi başvuru usulü (md. 11).
5. ⚖️ VERBİS kaydı.
6. Uygulama içinde hesap silme akışı.
7. Oturum bilgisinin güvenli depolamaya taşınması.
8. Bağımsız güvenlik incelemesi / sızma testi.
9. Gerçek cihazlarda bildirim, kilit ekranı ve paylaşım denemeleri.
10. Anahtar döndürme ve olay müdahale planı.

## 6. Bulut doğrulaması (M7.1 ve M7.3)

| Madde | Kanıt | Sonuç |
|---|---|---|
| Buluttaki politikaların yerel migration'larla aynı olduğu | M7.1 (2026-11-25): `supabase db diff --linked --schema public` farksız; 16/16 migration, 7/7 RLS ve `anon` için 49/49 tablo yetkisi kapalı | geçti |
| Demo veritabanında demo dışı hesap olmadığı | M7.3 (2026-11-28): SQL Editor'da `auth.users` için demo dışı kullanıcı sayısı 0; ölçüm notları, randevu notları ve sorular gerçek kişi bilgisi açısından elle gözden geçirildi | temiz |

Bu iki kontrol tamamlandığı için bulut şemasının yerelle uyumlu olduğu ve demo verisinin sentetik olduğu kanıtlanmıştır. Sorgu sonuçlarındaki kullanıcı veya sağlık verileri bu belgeye kopyalanmamıştır.
