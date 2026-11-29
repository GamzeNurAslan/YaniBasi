# YT-S4 — Gerçek telefonda uyarı denemesi

**Durum:** Bekliyor (Büşra Tıraş). Cihaz: Samsung SM-A245F. Kural: mesaj **kendi telefon numarana** (acil durum kişisi olarak kendi numaranı kaydet); gerçek bir yakına değil. Nabız verisi **uydurma** (Health Connect Toolbox ya da Samsung Health elle giriş).

## Hazırlık
1. Uygulamayı yeni APK ile kur (`flutter build apk --release --dart-define-from-file=.env.local.json`).
2. Araçlar → Yakınımı ara: ad "Deneme", telefon **kendi numaran**.
3. Profil → Bağlı kaynaklar → İzinler: nabız iznini ver.
4. Profil → Bağlı kaynaklar → Yakınına haber ver: nabız **60**, süre **5** dakika, anahtar **Açık**.

## Adımlar ve sonuç
| # | Adım | Beklenen | Görülen | Tarih/saat |
|---|---|---|---|---|
| 1 | "Deneme uyarısı gönder" | Koyu ekran, 60 sn sayım; süre dolunca **SMS açılmaz**, "Deneme bitti" yazar | | |
| 2 | Health Connect'e son 5 dk içinde 3+ örnek, hepsi > 60 (ör. 80, 85, 90; ilk ve son arası ≥ 4 dk) gir | — | | |
| 3 | Uygulamayı ön plana getir (ya da Takip → Health Connect'ten aktar → Kayıtları oku) | Uyarı ekranı açılır | | |
| 4 | "İyiyim, iptal et" | Ekran kapanır, SMS açılmaz | | |
| 5 | 30 dk sonra (soğuma) adım 2–3'ü tekrarla, bu kez dokunma | 60 sn sonra SMS uygulaması kendi numaranla ve mesaj yazılı açılır; **gönderme düğmesine sen basarsın** | | |
| 6 | Mesaj içeriğini kontrol et | Nabız değeri ve konum yok | | |
| 7 | Uygulamayı arka plana al, 10 dk bekle | Uyarı gelmez (seçenek A) | | |

## Kabul
- [ ] Tetikleme, iptal ve SMS uygulamasının açılması cihazda görüldü
- [ ] Gerçek bir kişiye mesaj gitmedi
