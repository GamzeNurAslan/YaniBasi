# Güvenlik test matrisi (R1–R16)

Senaryo tanımları: [security-and-privacy.md §13](../security-and-privacy.md#13-iki-kullanıcılı-rls-test-senaryoları). Hücreler: **✓ <dosya>** = `supabase/tests/database/<dosya>-*.test.sql` içinde o senaryo sınanıyor; **✗** = uygulanabilir ama test yok; **—** = o tabloda uygulanmaz (ör. `profiles` için `user_id` yok, `checklist_progress` için UPDATE yok).

Üretim: 2026-11-19, `main` + M6.1. `supabase db reset && supabase test db` → 11 dosya, 224 test, `Result: PASS`.

| ID | Senaryo | profiles | pregnancies | health_measurements | symptom_logs | appointments | appointment_questions | checklist_progress |
|---|---|---|---|---|---|---|---|---|
| R1 | A kendi kayıtlarını listeler | ✓ 020 | ✓ 030 | ✓ 040 | ✓ 050 | ✓ 060 | ✓ 070 | ✓ 080 |
| R2 | B, A'nın kaydını `id` ile okur | ✓ 020 | ✓ 030 | ✓ 040 | ✓ 050 | ✓ 060 | ✓ 070 | ✓ 080 |
| R3 | B, A'nın kaydını günceller | ✓ 020 | ✓ 030 | ✓ 040 | ✓ 050 | ✓ 060 | ✓ 070 | — |
| R4 | B, A'nın kaydını siler | — | — | ✓ 040 | ✓ 050 | ✓ 060 | ✓ 070 | ✓ 080 |
| R5 | A, `user_id = B` ile ekler | — | ✓ 030 | ✓ 040 | ✓ 050 | ✓ 060 | ✓ 070 | ✓ 080 |
| R6 | A, `user_id`'yi B yapar | — | ✓ 030 | ✓ 040 | ✓ 050 | ✓ 060 | ✓ 070 | ✓ 080 |
| R7 | A, kaydı B'nin `pregnancy_id`'sine bağlar | — | — | ✓ 040 | ✓ 050 | ✓ 060 | — | ✓ 080 |
| R8 | A, B'nin randevusuna soru ekler | — | — | — | — | — | ✓ 070 | — |
| R9 | anon okur/yazar | ✓ 020 | ✓ 030 | ✓ 040 | ✓ 050 | ✓ 060 | ✓ 070 | ✓ 080 |
| R10 | A, profil `id`'sini değiştirir | ✓ 020 | — | — | — | — | — | — |
| R11 | A, profil ekler/siler | ✓ 020 | — | — | — | — | — | — |
| R12 | A, ikinci aktif gebelik ekler | — | ✓ 030 | — | — | — | — | — |
| R13 | A, gebelik siler | — | ✓ 030 | — | — | — | — | — |
| R14 | Bütün public tablolarda RLS açık | ✓ 010 | ✓ 010 | ✓ 010 | ✓ 010 | ✓ 010 | ✓ 010 | ✓ 010 |
| R15 | Hesap silinince alt kayıtlar silinir | ✓ 090 | ✓ 090 | ✓ 090 | ✓ 090 | ✓ 090 | ✓ 090 | ✓ 090 |
| R16 | A çıkış, B giriş (uygulama) | — (aşağıda) | — (aşağıda) | — (aşağıda) | — (aşağıda) | — (aşağıda) | — (aşağıda) | — (aşağıda) |

## R16 — uygulama testleri (Flutter)

| Ekran | Dosya | Kapsam |
|---|---|---|
| Ana sayfa | `test/widget/security/session_switch_test.dart` | A → çıkış → B ve A → B: A'nın haftası ve adı kalmaz |
| Ölçüm listesi, randevu listesi | `test/widget/security/session_switch_screens_test.dart` | A → B ve A → çıkış → B: A'nın ölçümü ve randevusu kalmaz |
| Rapor önizleme | `test/widget/security/report_isolation_test.dart` | A → B ve A → çıkış → B: A'nın ölçümü, randevusu, sorusu, adı kalmaz |
| Bildirimler | `test/unit/appointments/reminder_sync_test.dart` | Oturum kapanınca `cancelAll`; oturumsuzken randevu listesi okunmaz |

Bu testler kullanıcıya göre sahte depolarla çalışır (RLS'in istemci tarafı taklidi); gerçek RLS yalnızca pgTAP satırlarıyla kanıtlanır.

## Sonuç

- Uygulanabilir hücrelerde ✗ sayısı: **0**. Eksik hücre yok.
- Kritik ✗ yok, bu yüzden GitHub Issue açılmadı.
- Yöntem sınırı: ✓ hücreleri, ilgili test dosyasında `R#` etiketli bir test bulunmasına dayanır (etiket taraması); her hücrenin içeriğini tek tek yeniden yazmaz. Ayrıntı için ilgili dosya.
- Sınırlar: gerçek cihazda bildirimin iptali ve kilit ekranı elle denenmedi (okul projesi); R3 için `symptom_logs` §13 tablosunda sayılmıyor, test yine de var.
