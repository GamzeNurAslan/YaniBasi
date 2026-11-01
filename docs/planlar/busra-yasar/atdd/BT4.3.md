---
gorev: BT4.3
sahip: busra-yasar   # devralan: busra-tiras (ANA-PLAN §2.1)
dal: feature/bt4-hazirlik-verisi
oncelik: yuksek
threat_model: done
test_katmanlari: [U, R]
etkilenen_dosyalar:
  - lib/features/checklist/domain/checklist.dart
  - lib/features/checklist/data/checklist_repository.dart
  - lib/features/checklist/presentation/checklist_providers.dart
  - test/fake/fake_checklist_repository.dart
  - test/unit/checklist/merge_checklist_test.dart
  - test/unit/checklist/checklist_template_test.dart
  - test/unit/checklist/checklist_providers_test.dart
---

# ATDD — BT4.3: Hazırlık listesi verisi

> M4.1 (GRANT ve politikalar) birleşmeden yazıldı. Domain, sağlayıcılar ve birim testleri şimdi; R satırları (gerçek istek) M4.1 birleşince denenir, PR ondan sonra birleşir.

## Persona ve hedef
Ayşe doğuma hazırlanırken hastane çantası listesindeki maddeleri işaretler; uygulamayı kapatıp açınca işaretler yerinde kalır, ana sayfada "12/30 hazır" görür. Şablon uygulamayla gelir (BY4.2); veritabanında yalnızca işaretlenen maddeler durur (data-model §5.6).

## Kullanıcı hikâyesi
Gebe kullanıcı olarak çantaya koyduklarımı işaretlemek istiyorum; böylece eksik kalanı görebileyim.

## Kabul ölçütleri (öncelikli, Given/When/Then)
1. [Kritik] AC-1: Given şablon ve tamamlanmış anahtar kümesi, When `mergeChecklist`, Then her şablon maddesi bir kez ve **şablondaki sırayla** gelir; kümedeki anahtar `isDone = true`, olmayan `false`; şablonda olmayan anahtar yok sayılır. (plan BT4.3.1)
2. [Kritik] AC-2: Given birleşik liste, When `progressOf`, Then `(done, total)` doğru; boş liste `(0, 0)`. (plan BT4.3.1, U7)
3. [Yüksek] AC-3: Given `assets/checklists/hospital_bag_tr.json` (BY4.2 biçimi), When `ChecklistTemplate.fromJson`, Then `listKey = 'hospital_bag'`, grup başlıkları `groups` sırasıyla (`groupTitles`), maddeler `items` sırasıyla okunur. Şablon kullanıcıya kopyalanmaz: veritabanına yalnızca işaretli `item_key` yazılır. (plan kabul ölçütü 1)
4. [Yüksek] AC-4: Given aktif gebelik, When `checklistProvider` okunur, Then `fetchCompletedKeys(gebelik id)` ile şablon birleştirilir; aktif gebelik yoksa veritabanına gidilmez, bütün maddeler işaretsiz gelir. Sağlayıcı `currentUserIdProvider`'ı izler.
5. [Yüksek] AC-5: Given `checklistProvider`, When `checklistProgressProvider` okunur, Then `progressOf` sonucu döner (G4.2 ana sayfa kartı).
6. [Yüksek] AC-6: Given madde zaten işaretli (`23505`), When `mark`, Then hata fırlamaz (zaten işaretli sayılır); diğer hatalar `AppFailure` olarak geçer. (plan kabul ölçütü 2)
7. [Orta] AC-7: `fetchCompletedKeys` yalnızca `item_key` kolonunu, `pregnancy_id` ve `list_key = 'hospital_bag'` filtresiyle okur; `select('*')` yok; şablon 25–35 madde olduğu için `limit(200)` güvenlik sınırı.
- AC-S1 [Kritik]: İstemci `user_id` göndermez; başka kullanıcının gebeliğine işaret eklemek bileşik FK ile `23503` → `ValidationFailure` (BT4.1). Yetki matrisi M4.1'de.
- AC-S2: Madde anahtarı veya başlığı loglanmaz; hata kullanıcıya `userMessageOf` ile gider.

## Davranış sözleşmesi
| # | Durum | Dönen değer / hata türü | Yan etki | Kullanıcı ne görür (GC4.3) | AC |
|---|---|---|---|---|---|
| 1 | Happy path: liste okunur | `List<ChecklistEntry>` şablon sırasıyla | — | gruplu liste, ilerleme | AC-1, AC-4 |
| 2 | Hiç işaret yok / aktif gebelik yok | bütün maddeler `isDone = false`; gebelik yoksa sorgu yok | — | "0/30 hazır" | AC-4 |
| 3 | DB'de şablonda olmayan anahtar (madde şablondan kaldırılmış) | yok sayılır, ilerlemeye girmez | — | — | AC-1 |
| 4 | `mark` happy path | `void` | satır eklenir | işaret kalır | AC-6 |
| 5 | `mark` aynı madde ikinci kez (`23505`) | `void` (hata yutulur) | — | işaret kalır, hata mesajı yok | AC-6 |
| 6 | `mark` başkasının / olmayan gebeliği (`23503`), geçersiz anahtar (`23514`) | `ValidationFailure` | yazılmaz | işaret geri alınır, "Kaydedilemedi" | AC-S1 |
| 7 | `unmark` 0 satır (zaten işaretsiz) | `void` | — | işaretsiz kalır | Karar |
| 8 | Oturum yok / GRANT yok | `42501` → `UnauthorizedFailure` | — | oturum mesajı | AC-S1 |
| 9 | Ağ | `NetworkFailure` | — | işaret geri alınır, "Kaydedilemedi" | — |
| 10 | Şablon dosyası bozuk | `TypeError`/`FormatException` (geliştirme hatası; `hospital_bag_template_test` yakalar) | — | — | AC-3 |

Kısmi başarı: yok; her işlem tek istek.
Hiçbir şey olmadı ama hata yok: `unmark` 0 satır (satır 7). Karar: işaret kaldırma **tekrarlanabilir** kabul edilir; istenen son durum ("bu gebelikte işaretli değil") zaten sağlanmıştır. Başkasının satırı RLS'de görünmediği için silinemez; bu durum da kullanıcının kendi listesinde işaretsiz demektir. GC4.3 her işlemden sonra listeyi yeniden okur, gösterilen durum veritabanından gelir.
Boş sonuç ↔ yetkisizlik: başkasının gebeliği için `fetchCompletedKeys` boş küme döner (RLS); `anon` için `42501`. Gerçek istek denemesinde sahibinin işaretlerinin var olduğu ayrıca doğrulanır.

## Test eşlemesi
| AC | Test kimliği | Dosya | Tür |
|---|---|---|---|
| AC-1, AC-2 | U7 | test/unit/checklist/merge_checklist_test.dart | birim |
| AC-3 | U7 | test/unit/checklist/checklist_template_test.dart (gerçek dosya) | birim |
| AC-4, AC-5 | U7 | test/unit/checklist/checklist_providers_test.dart (fake repository + fake gebelik) | birim |
| AC-6, AC-7, AC-S1, satır 5–8 | R | gerçek istek: yerel Supabase'de M4.1 politikalarıyla mark ×2, unmark ×2, fetch, B'nin gebeliği → `23503` | veritabanı |
| AC-S2 | — | `/verify` kapı 9 | statik |

## Kapsam dışı
- `ChecklistView` ve `checklist_screen.dart` (GC4.3, Meyrem); iyimser işaretleme ve geri alma görünümde.
- Ana sayfa kartı (G4.2); politikalar ve pgTAP (M4.1).

## Varsayımlar
- Şablonu ve işaretleri aynı sınıf okur (plan: `loadTemplate` repository'de); `AssetBundle` kurucudan verilir (`WeeklyContentSource` kalıbı).
- `ChecklistTemplate` sınıfı plana eklendi: GC4.3'ün `groupTitles` parametresi şablondaki grup başlıklarını istiyor.
- Aktif gebelik yoksa liste işaretsiz döner (G2.2 yönlendirmesi bu durumda zaten başlangıç formuna götürür).
- Plan `test/fakes/` diyor; projedeki klasör `test/fake/`.

## Sorular ve cevaplar (kaynaklı)
1. Şablon nereden? → `assets/checklists/hospital_bag_tr.json`, `list_key`, `groups`, `items` (BY4.2, data-model §5.6).
2. İşaretlemek ne demek? → insert; kaldırmak delete; satır varsa madde tamam (data-model §5.6).
3. Şablondan kaldırılan madde? → DB'deki satırı yok sayılır; anahtarlar yeniden kullanılmaz (data-model §5.6, BY4.2).
4. Çift işaretleme? → `unique (pregnancy_id, list_key, item_key)` → `23505`; kullanıcıya hata gösterilmez (plan BT4.3 kabul ölçütü).
