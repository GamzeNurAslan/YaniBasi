---
gorev: BT7.H2
sahip: busra-tiras
dal: feature/bt7-riza-v2
oncelik: yüksek
threat_model: done
test_katmanlari: [U]
---

# ATDD — BT7.H2: Rıza metni v2

## Kabul ölçütleri
1. [Kritik] AC-1: `currentConsentVersion = '2026-12-v2'`; `2026-10-v1` ile onay vermiş hesap rıza ekranına yönlenir (`ConsentGate.missing`), v2 ile onay vermiş hesap uygulamaya girer.
2. [Kritik] AC-2: Metin Health Connect'ten okunan dört türü (kilo, tansiyon, kan şekeri, nabız), okumanın yalnızca kullanıcı başlatınca yapıldığını, yalnızca seçilenlerin kaydedildiğini, adım/uyku okunmadığını ve iznin Ayarlar → Health Connect'ten geri alınacağını söyler.
3. [Yüksek] AC-3: Metinde tıbbi yorum ("normal", "yüksek", "riskli", "tehlikeli") ve yasaklı ifade ("AI", "yapay zekâ", "akıllı öneri") yok.
4. [Orta] AC-4: Yerel seed demo hesapları v2 ile gelir (rıza ekranına düşmez).
- AC-S1: Onay kutusu işaretsiz başlar, rıza geri alınabilir (davranış değişmedi; mevcut testler).
- AC-S2: Bulut demo hesapları yeni metni kendisi onaylar; sunucuda toplu güncelleme yapılmaz (rıza kullanıcıdan alınır).

## Davranış sözleşmesi
| Profil | `consentGateProvider` | Ekran | AC |
|---|---|---|---|
| Rıza v1 | `missing` | `/riza` | AC-1 |
| Rıza v2 | `given` | uygulama | AC-1 |
| Rıza yok | `missing` | `/riza` | (değişmedi) |

## Test eşlemesi
AC-1, AC-2, AC-3: `test/unit/consent/consent_v2_test.dart`. AC-4: `test/unit/seed/demo_seed_sync_test.dart`. AC-S1: `test/widget/consent/consent_view_test.dart`, `test/widget/profile/profile_screen_test.dart`. AC-S2: `docs/demo-senaryosu.md` kontrol listesi.
