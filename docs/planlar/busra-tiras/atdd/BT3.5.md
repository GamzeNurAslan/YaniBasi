---
gorev: BT3.5
sahip: busra-tiras
dal: feature/bt3-belirti-verisi
oncelik: orta
threat_model: done
test_katmanlari: [U, W, R]
etkilenen_dosyalar:
  - lib/features/symptoms/domain/symptom_log.dart
  - lib/features/symptoms/data/symptom_repository.dart
  - lib/features/symptoms/presentation/symptoms_controller.dart
  - lib/features/symptoms/presentation/symptoms_screen.dart
  - lib/features/symptoms/presentation/symptom_form_screen.dart
  - lib/features/measurements/presentation/measurement_list_screen.dart
  - lib/app/router.dart
  - test/fake/fake_symptom_repository.dart
  - test/unit/symptoms/symptom_log_test.dart
  - test/widget/symptoms/symptoms_screen_test.dart
  - test/widget/symptoms/symptom_form_screen_test.dart
  - test/widget/measurements/measurement_list_screen_test.dart
  - test/widget/app/symptom_route_test.dart
---

# ATDD — BT3.5 (S): Belirti verisi ve ekranı

## Persona ve hedef
Gebe kullanıcı yaşadığı belirtiyi (bulantı, baş ağrısı…) şiddetiyle kaydeder, listeler ve siler. Tablo BT3.4'ten, yetkiler M3.3'ten, görünümler BY3.2'den (hepsi `main`'de) gelir. Bu görev modeli JSON'a bağlar, repository'yi yazar, ekranları ve rotaları kurar. Tanı yorumu yoktur; uyarı metni her zaman görünür ([karar kaydı Q8](../../../open-questions.md#q8-belirti-günlüğü)).

## Kabul ölçütleri (Given/When/Then)
1. [Kritik] AC-1: `SymptomLog.fromJson` `symptom` anahtarını `SymptomType.fromDb` ile çevirir; bilinmeyen anahtar `ArgumentError` fırlatır. `logged_at` yerel okunur. `toWriteJson` `logged_at`'i UTC yazar; `id`, `user_id`, `pregnancy_id` göndermez. Boş not `null` gider.
2. [Kritik] AC-2: `list({limit = 100})` en yeni önce (`logged_at desc`) döner; kolonlar açık yazılır.
3. [Kritik] AC-3: `create({pregnancyId, input})` aktif gebeliğe ekler; `user_id` gönderilmez.
4. [Kritik] AC-4: Başkasının kaydını `delete` → `UnauthorizedFailure` (RLS satırı gizler, sessiz başarı yok).
5. [Yüksek] AC-5: DB kısıtı (şiddet aralık dışı, 501 karakter not) → `ValidationFailure`; kullanıcıya `userMessage`.
6. [Kritik] AC-6: `/takip/belirti`: yükleniyor, hata (tekrar dene), boş ("Henüz belirti eklemedin.") ve veri durumları. Uyarı metni (`Disclaimers.symptoms`) boşta da veride de görünür.
7. [Kritik] AC-7: Silme onaylanınca `delete` çağrılır ve liste yenilenir; hata olursa `SnackBar(userMessage)` gösterilir, kayıt listede kalır.
8. [Kritik] AC-8: `/takip/belirti/yeni`: belirti + şiddet seçilip kaydedilince aktif gebeliğe `create` çağrılır ve `onSaved` gelir (router listeye döner). Hata olursa form kalır ve `userMessage` görünür. Uyarı formda da görünür.
9. [Yüksek] AC-9: Ölçüm listesi ekranında (`/takip`) "Belirti günlüğü" girişi `/takip/belirti`'yi açar. Rota `:id`'den önce eşleşir.
10. [Kritik] AC-10: Sağlayıcı `currentUserIdProvider`'ı izler; kullanıcı değişince yeniden okunur.
- AC-S1: Belirti, not ve tarih loglanmaz; hata yalnızca `userMessageOf` ile gösterilir.
- AC-S2: `select('*')` yok; `user_id` istemciden gelmez. Şiddet renkle yorumlanmaz (BY3.2 görünümü değişmez).

## Davranış sözleşmesi
| # | Durum | Dönen / görünen | Yan etki | AC |
|---|---|---|---|---|
| 1 | Bilinen satır | `SymptomLog` (yerel saat) | — | AC-1 |
| 2 | Bilinmeyen `symptom` | `ArgumentError` | — | AC-1 |
| 3 | Liste | en yeni önce, ≤ 100 | — | AC-2 |
| 4 | Ekleme | — | satır eklenir, liste yenilenir | AC-3, AC-8 |
| 5 | Başkasının kaydı silinmek istenir | `UnauthorizedFailure` | yok | AC-4 |
| 6 | Şiddet 6 / not 501 | `ValidationFailure` | yok | AC-5 |
| 7 | Liste yükleniyor / hata / boş / veri | gösterge / ErrorState / boş + uyarı / kartlar + uyarı | — | AC-6 |
| 8 | Silme hatası | `SnackBar` | kayıt kalır | AC-7 |
| 9 | Kaydetme hatası | form + mesaj | `onSaved` yok | AC-8 |
| 10 | "Belirti günlüğü" | `/takip/belirti` | — | AC-9 |
| 11 | Kullanıcı A → B | yeniden okur | A verisi atılır | AC-10 |

## Test eşlemesi
| AC | Test | Tür |
|---|---|---|
| AC-1 | `test/unit/symptoms/symptom_log_test.dart` | U |
| AC-2…AC-5 | geçici gerçek istek denemesi (yerel Supabase, iki kullanıcı; günlükte sonuç, dosya silinir) | R |
| AC-6, AC-7, AC-10 | `test/widget/symptoms/symptoms_screen_test.dart` | W |
| AC-8 | `test/widget/symptoms/symptom_form_screen_test.dart` | W |
| AC-9 | `test/widget/measurements/measurement_list_screen_test.dart`, `test/widget/app/symptom_route_test.dart` | W |
| RLS matrisi | M3.3 pgTAP (`supabase test db`) | pgTAP |

## Kararlar
- Liste tüm gebelikleri kapsar (RLS kullanıcıya sınırlar), ekleme aktif gebeliğe yapılır. Plan `list(limit 100)` diyor; randevularla (BT4.2) aynı yaklaşım.
- Düzenleme yok (plan: liste + sil). `update` yazılmadı.
- `SymptomLog`'a `fromJson`, `SymptomInput`'a yazma gövdesi repository'de (`toWriteJson`, ölçümlerle aynı kalıp) eklendi; BY3.2 görünümleri değişmedi.
- "Belirti günlüğü" girişi ölçüm ekranının üst çubuğunda (`MeasurementListScreen`, BT3.3'te benim); GC'nin `MeasurementListView`'una dokunulmaz.
