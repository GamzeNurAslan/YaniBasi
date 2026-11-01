---
gorev: BY3.2
sahip: busra-yasar
dal: feature/by3-belirti-gorunumu
oncelik: yuksek
threat_model: not-applicable
test_katmanlari: [U, W]
etkilenen_dosyalar:
  - lib/features/symptoms/domain/symptom_type.dart
  - lib/features/symptoms/domain/symptom_input.dart
  - lib/features/symptoms/domain/symptom_log.dart
  - lib/features/symptoms/domain/symptom_validators.dart
  - lib/features/symptoms/presentation/symptom_form_view.dart
  - lib/features/symptoms/presentation/symptom_list_view.dart
  - lib/features/content/domain/disclaimers.dart
  - test/unit/symptoms/symptom_type_test.dart
  - test/widget/symptoms/symptom_form_view_test.dart
  - test/widget/symptoms/symptom_list_view_test.dart
---

# ATDD — BY3.2: Belirti günlüğü görünümü (paket S)

threat_model: not-applicable — view'lar veri erişimi, log ve ağ yapmaz; yalnızca parametre ve callback alır. Not metni loglanmaz. Uyarı metni (tanı değildir, 112) tıbbi sınır gereğidir (content-strategy §5).

## Persona ve hedef
Gebe kullanıcı, yaşadığı belirtiyi şiddetiyle ve zamanıyla kendi takibi için kaydeder (plan.md BY3.2, data-model §5.8, karar Q8).

## Kullanıcı hikâyesi
Kullanıcı olarak belirtilerimi kaydetmek ve listelemek istiyorum; böylece doktoruma anlatırken hatırlayayım.

## Kabul ölçütleri
1. [Kritik] AC-1: Given belirti "Bulantı", şiddet 3, Then "Kaydet" `onSubmit(SymptomInput)` bir kez çağrılır (symptom, severity, loggedAt, note).
2. [Kritik] AC-2: Form her durumda (boş, hatalı, gönderiliyor) "Belirti kaydı tanı amaçlı değildir. Şiddetli ya da endişe verici bir belirtin varsa 112'yi ara veya bir sağlık kuruluşuna başvur." metnini gösterir.
3. [Yüksek] AC-3: Belirti veya şiddet seçilmeden "Kaydet" → `onSubmit` çağrılmaz; "Bir belirti seç." / "Şiddet seç." görünür.
4. [Yüksek] AC-4: Not alanı 500 karakterde keser (501 girilemez); doğrulayıcı 501'i reddeder (birim test); 500 kabul. Boş not `null` gider.
5. [Yüksek] AC-5: Gelecekteki zaman → çağrılmaz, "Gelecekteki bir zaman seçilemez."
6. [Yüksek] AC-6: `SymptomType` 10 değer, `dbValue` data-model §5.8 CHECK listesiyle aynı; `fromDb` bilinmeyen değerde hata verir.
7. [Yüksek] AC-7: Liste: belirti adı, şiddet etiketi ("3/5 · Orta") ve tarih; boş durum + uyarı; silme onay diyaloğu ("Vazgeç" `onDelete` çağırmaz, "Sil" çağırır).
8. [Orta] AC-8: Renkli risk göstergesi yok (şiddet metin/rakam); 360 dp ve 1,3 yazı ölçeğinde taşma yok; Riverpod/Supabase importu yok.
9. [Orta] AC-9: `isSubmitting` iken Kaydet devre dışı/yükleniyor; `errorMessage` gösterilir.

## Davranış sözleşmesi
| # | Durum | Dönen / etki | Kullanıcı ne görür | AC |
|---|---|---|---|---|
| 1 | Geçerli form | `onSubmit(SymptomInput)` | — (screen BT3.5) | AC-1 |
| 2 | Eksik seçim / uzun not / gelecek zaman | callback yok | alan hata metni | AC-3,4,5 |
| 3 | Liste boş | — | boş durum + uyarı | AC-7 |
| 4 | Silme onaylanmadı | `onDelete` yok | — | AC-7 |
| 5 | Callback hata fırlatır | view yakalamaz; screen (BT3.5) işler | — | — |
Ağ/yetki/çakışma/kısmi başarı/0 satır satırları uygulanmaz: view veri erişimi yapmaz; "kaydedildi" iddiası view'da yoktur, görünen liste `items` parametresidir (BT3.5 yeniden okur).

## Test eşlemesi
| AC | Kimlik | Dosya | Tür |
|---|---|---|---|
| AC-6 | U | test/unit/symptoms/symptom_type_test.dart | birim |
| AC-1..5,8,9 | W | test/widget/symptoms/symptom_form_view_test.dart | widget |
| AC-7,8 | W | test/widget/symptoms/symptom_list_view_test.dart | widget |

## Kapsam dışı
Repository, `fromJson`, screen, rota, "Belirti günlüğü" girişi (BT3.5); düzenleme (plan'da yok).

## Varsayımlar
- Liste öğesi için `SymptomLog` (id, symptom, severity, loggedAt, note) domain'e eklenir; BT3.5 `fromJson`'u ekler. Planda model BT3.5'te anılır ama BY3.2 listesi bir tür gerektirir.
- Şiddet etiketleri: 1 Çok hafif, 2 Hafif, 3 Orta, 4 Şiddetli, 5 Çok şiddetli.
- Şiddet 5 düğme (ChoiceChip) ile seçilir; varsayılan seçim yok.
- Form `now` parametresi alır (clockProvider screen'de).
