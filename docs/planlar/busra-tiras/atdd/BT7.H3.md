---
gorev: BT7.H3
sahip: busra-tiras
dal: feature/bt7-hc-gizlilik
oncelik: yüksek
threat_model: done
test_katmanlari: [U, W]
---

# ATDD — BT7.H3: Health Connect gizlilik ekranı

## Kabul ölçütleri
1. [Kritik] AC-1: Ekran okunan dört türü (kilo, tansiyon, kan şekeri, nabız), adım/uyku okunmadığını, nabızda sürekli takibin aktarılmadığını, okumanın yalnızca kullanıcı başlatınca yapıldığını, kayıtların nereye yazıldığını ve iznin Ayarlar → Health Connect'ten nasıl geri alınacağını söyler.
2. [Kritik] AC-2: `/gizlilik/health-connect` her oturum, rıza ve gebelik durumunda yönlendirilmeden açılır.
3. [Yüksek] AC-3: Health Connect doğrudan açtığında (geri gidilecek sayfa yok) "Kapat" ana sayfaya gider; oturum yoksa yönlendirme girişe götürür.
4. [Yüksek] AC-4: Android izin gerekçesi eylemleri (`ACTION_SHOW_PERMISSIONS_RATIONALE`, `VIEW_PERMISSION_USAGE`) uygulamayı bu ekranda açar; uygulama açıksa ekran öne gelir.
5. [Orta] AC-5: 360×640 ve 1.3 yazı ölçeğinde taşma yok.
- AC-S1: Ekran kişisel veri göstermez ve veri çekmez; bu yüzden oturumsuz açılması güvenli.
- AC-S2: Android 14+ takma adı yalnızca sistem tarafından açılabilir (`android:permission="android.permission.START_VIEW_PERMISSION_USAGE"`).
- AC-S3: Metinde tıbbi yorum ve yasaklı ifade yok.

## Davranış sözleşmesi
| Durum | Sonuç | AC |
|---|---|---|
| Oturum yok / yükleniyor / rıza yok / gebelik yok | ekran açılır | AC-2 |
| Health Connect bağlantısı, uygulama kapalı | `getInitialRoute` → ekran | AC-4 |
| Health Connect bağlantısı, uygulama açık | `onNewIntent` → `pushRouteInformation` | AC-4 |
| "Kapat" (geri yok) | `/ana-sayfa` → yönlendirme | AC-3 |

## Test eşlemesi
AC-1, AC-2, AC-3, AC-5, AC-S3: `test/widget/health_import/health_connect_privacy_test.dart`. AC-4, AC-S2: manifest ve `MainActivity.kt` (debug APK derlemesi); telefonda BT7.H5. AC-S1: ekran yalnızca sabit metin (`HealthConnectPrivacyView`).
