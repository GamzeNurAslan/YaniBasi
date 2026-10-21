## 2026-10-19 · G0.1 · chore/gamze-baslangic

- **Yapılan:** Repo güncellendi. Flutter bağımlılıkları yüklendi. Pre-push kancası kontrol edildi.
- **Testler:** `flutter test` → 1/1 geçti; `flutter analyze` → No issues found.
- **Sorun / karar:** 8 paketin daha yeni sürümü olduğu görüldü ancak mevcut sürüm kısıtları korunacak. PowerShell’e günlük metni komut gibi yazıldığı için hata oluştu; proje hatası değil.
- **Sıradaki:** G0.2

---

---

## 2026-10-21 · G0.2 · GitHub ayarları

- **Yapılan:** Ekip üyeleri GitHub reposuna eklendi. `main-koruma` ruleset’i oluşturuldu. Yalnızca squash merge, PR, 1 onay ve `CI / flutter (pull_request)` zorunlu yapıldı.
- **Testler:** `main` dalına doğrudan push denendi ve reddedildi.
- **Sorun / karar:** Bypass listesi boş bırakıldı; force push ve dal silme engellendi.
- **Sıradaki:** G0.3

---

## 2026-10-21 · G0.3 · docs/g0-ortam

- **Yapılan:** Supabase ekip davetleri ve ortam bilgileri doğrulandı. Region `ap-northeast-1`, PostgreSQL `17.11.0.003`. Auth ayarları yapılandırıldı ve `docs/ortam.md` oluşturuldu.
- **Testler:** Dashboard ayarları kontrol edildi; Flutter ve veritabanı testi gerekmedi.
- **Sorun / karar:** URL, API key, şifre ve token repoya eklenmedi.
- **Sıradaki:** G0.4