---
gorev: GC4.2
sahip: meyrem
dal: feature/gc4-bildirimler
oncelik: yuksek
threat_model: done
test_katmanlari: [U]
etkilenen_dosyalar:
  - lib/features/appointments/data/reminder_scheduler.dart
  - lib/features/appointments/presentation/reminder_sync.dart
  - lib/features/appointments/presentation/appointment_actions_controller.dart
  - lib/app/app.dart
  - test/unit/appointments/notification_id_test.dart
  - test/unit/appointments/reminder_sync_test.dart
  - test/fake/fake_reminder_scheduler.dart
  - test/helpers/pump_app.dart
---

# ATDD — GC4.2: Yerel randevu hatırlatmaları

## Persona ve hedef
Randevusuna hatırlatma seçen kullanıcı: randevudan önce cihazında nötr bir bildirim görmeli; çıkış yapınca bildirimler kalmamalı; izin vermezse uygulama normal çalışmalı.

## Kullanıcı hikâyesi
Kullanıcı olarak randevuma "1 saat önce" hatırlatma koyunca telefonumda bildirim almak istiyorum; bildirimi başkası kilit ekranında görse bile yalnızca saati görmeli.

## Kabul ölçütleri
1. [Yüksek] AC-1: Bildirim kimliği UUID'den türetilir: aynı UUID aynı kimliği verir; sonuç `0 … 0x7fffffff` aralığındadır (31 bit).
2. [Yüksek] AC-2: Oturum açıkken yaklaşan randevu listesi değişince `rescheduleAll` çağrılır (önce `init()`).
3. [Kritik] AC-3: Oturum kapanınca (`currentUserIdProvider == null`) `cancelAll` çağrılır; bu durumda `upcomingAppointmentsProvider` izlenmez (RLS `42501` almamak için).
4. [Yüksek] AC-4: Scheduler hata fırlatırsa (izin yok, eklenti hatası) uygulama çökmez; hata yutulur, loglanmaz.
5. [Yüksek] AC-5: Randevu kaydedilirken `reminderOffsetMinutes != null` ise izin istenir; izin reddedilse veya `requestPermission` hata fırlatsa bile randevu kaydı başarılıdır (kısmi başarı).
6. [Orta] AC-6: Yalnızca `planned` ve gelecekte kalan hatırlatmalar kurulur (`reminderTimeFor`).
7. [Orta] AC-7: Exact alarm izni istenmez (`inexactAllowWhileIdle`).
- AC-S1 (gizlilik): Bildirim başlığı "Yanıbaşı", gövdesi "Yaklaşan randevun var: HH:mm"; doktor adı, yer, not, randevu başlığı yok.
- AC-S2 (oturum değişimi): Çıkış yapan kullanıcının bildirimleri sonraki kullanıcıya sızmaz (`cancelAll`).

## Davranış sözleşmesi
| # | Durum | Dönen / hata | Yan etki | Kullanıcı ne görür | AC |
|---|---|---|---|---|---|
| 1 | Oturum açık, liste yüklendi / değişti | — | `init` sonra `rescheduleAll(liste, now)` | bildirim zamanında gelir | AC-2 |
| 2 | Oturum yok | — | `cancelAll`; liste sağlayıcısı izlenmez | bildirim gelmez | AC-3, AC-S2 |
| 3 | İzin reddedildi | `requestPermission` → `false` | randevu kaydedilir, bildirim kurulmaz | randevu listede; uygulama çalışır | AC-5 |
| 4 | `requestPermission` / `rescheduleAll` hata fırlatır | yakalanır | randevu yine kayıtlı | hata gösterilmez | AC-4, AC-5 |
| 5 | Randevu kaydedildi ama bildirim kurulamadı (kısmi başarı) | `save` → randevu id'si | randevu var, bildirim yok | başarı | AC-5 |
| 6 | Offset yok | — | izin istenmez | — | AC-5 |
| 7 | Geçmiş / iptal / tamamlanmış randevu | — | bildirim kurulmaz | — | AC-6 |

Ağ hatası: randevu kaydı başarısızsa izin istenmez, bildirim kurulmaz.
Boş sonuç ↔ yetkisizlik: liste boşsa `rescheduleAll([])` (hepsi iptal); oturum yoksa liste hiç okunmaz.

## Test eşlemesi
| AC | Dosya | Tür |
|---|---|---|
| AC-1 | test/unit/appointments/notification_id_test.dart | U |
| AC-2, AC-3, AC-4, AC-S2 | test/unit/appointments/reminder_sync_test.dart | U |
| AC-5 | test/unit/appointments/appointment_actions_controller_test.dart | U |
| AC-6, AC-S1, AC-7 | reminder_scheduler.dart içeriği (kod incelemesi) + elle cihaz denemesi | E |

## Kapsam dışı
- Metnin ayrı `reminder_text.dart` fonksiyonuna taşınması ve arayüzde "izin kapalı" bilgisi (M4.2).
- Randevu düzenleme/silmede tek tek iptal (liste değişince `rescheduleAll` hepsini yeniden kurar).

## Varsayımlar
- `reminderSyncProvider` plandaki gibi `AppShell`'e değil `YanibasiApp`'e bağlanır: `AppShell` çıkışta dispose olur, `cancelAll` çalışamaz. Karar notu günlükte.
- Gerçek bildirimin gelmesi, yeniden başlatma ve izin reddi yalnızca gerçek Android cihazda denenir (elle).

## Sorular ve cevaplar (kaynaklı)
1. Kesin alarm izni? → Hayır (ADR-007, plan adım 3).
2. Metin nelerden oluşur? → Nötr (security-and-privacy §6.5).
