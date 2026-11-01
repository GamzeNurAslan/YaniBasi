---
gorev: BY4.1
sahip: busra-yasar
dal: feature/by4-soru-gorunumu
oncelik: yuksek
threat_model: not-applicable
test_katmanlari: [W]
etkilenen_dosyalar:
  - lib/features/appointments/presentation/appointment_questions_view.dart
  - test/widget/appointments/appointment_questions_view_test.dart
---

# ATDD — BY4.1: Randevu soruları görünümü

threat_model: not-applicable — veri erişimi, log ve ağ yok; view yalnızca parametre ve callback alır. Soru metni loglanmaz (view `print` etmez).

## Persona ve hedef
Randevuya hazırlanan kullanıcı, doktoruna soracaklarını not eder, sıralar, sorulduğunu işaretler (plan.md BY4.1). İptal edilmiş randevuda liste yalnızca okunur.

## Kullanıcı hikâyesi
Kullanıcı olarak randevu sorularımı ekleyip sıralamak istiyorum; böylece muayenede hiçbirini unutmayayım.

## Kabul ölçütleri
1. [Kritik] AC-1: Given soru alanına "Vitamin almalı mıyım?", When "Ekle", Then `onAdd("Vitamin almalı mıyım?")` bir kez çağrılır ve alan temizlenir.
2. [Kritik] AC-2: Given boş veya yalnızca boşluk, When "Ekle", Then `onAdd` çağrılmaz, "Soru boş olamaz." görünür.
3. [Yüksek] AC-3: Given 501 karakter, When "Ekle", Then `onAdd` çağrılmaz, "Soru en fazla 500 karakter olabilir." görünür; 500 karakter kabul.
4. [Yüksek] AC-4: Given iki soru, When ilki sürüklenip ikincinin altına bırakılır, Then `onReorder(['q2','q1'])` yeni sırayla çağrılır.
5. [Yüksek] AC-5: "Soruldu" onay kutusu `onToggleAsked(id, yeniDeğer)` çağırır.
6. [Yüksek] AC-6: Sil → onay diyaloğu; "Vazgeç" `onDelete` çağırmaz, "Sil" `onDelete(id)` çağırır.
7. [Yüksek] AC-7: Düzenle → diyalog; geçerli metin `onEditText(id, metin)`; boş/501 karakter kaydedilmez.
8. [Yüksek] AC-8: `readOnly` → ekleme alanı, sürükleme, düzenle ve sil yok; onay kutusu pasif.
9. [Orta] AC-9: Boş liste → "Doktoruna sormak istediklerini buraya not al."
10. [Orta] AC-10: Riverpod/Supabase importu yok; 360 dp ve yazı ölçeği 1.3'te taşma yok.

## Davranış sözleşmesi
| # | Durum | Dönen / etki | Kullanıcı ne görür | AC |
|---|---|---|---|---|
| 1 | Geçerli soru | `onAdd(trim)`; alan temizlenir | Soru listeye girer (üst katman yeniler) | AC-1 |
| 2 | Boş / >500 | callback yok | Alan hata metni | AC-2,3 |
| 3 | Liste boş | — | Boş durum metni | AC-9 |
| 4 | readOnly | callback yok | Yalnız liste | AC-8 |
| 5 | Callback'in hata fırlatması | view yakalamaz; üst katman (screen) işler | — | — |
Ağ/yetki/çakışma/kısmi başarı satırları uygulanmaz: view veri erişimi yapmaz (BT4.2 repository, screen hata gösterir). View yerel olarak optimistik güncelleme yapmaz: görünen liste `questions` parametresidir; "başarı" üst katmanın yeniden okuduğu veriyle görünür.

## Test eşlemesi
| AC | Kimlik | Dosya | Tür |
|---|---|---|---|
| AC-1..10 | W6 | test/widget/appointments/appointment_questions_view_test.dart | widget |

## Kapsam dışı
Screen/controller, repository, `answerNote` gösterimi/düzenlemesi, rota.

## Varsayımlar
- Liste, `questions` parametresinin verildiği sırayla çizilir; `position`'a göre sıralamayı üst katman yapar.
- Düzenleme küçük bir diyalogda yapılır; satır içi düzenleme yok.
- Metin `trim` edilerek callback'e gider; sınır `trim` sonrası 1–500 (DB `btrim` ile aynı).
