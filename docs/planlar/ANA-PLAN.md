# Yanıbaşı — Ana Plan

- **Son güncelleme:** 2026-10-18
- **Koordinatör:** Gamze Nur Aslan. Hafta kilometre taşlarını o işaretler.
- **Kişisel planlar:** [Gamze](gamze/plan.md) · [Büşra Tıraş](busra-tiras/plan.md) · [Büşra Yaşar](busra-yasar/plan.md) · [Meyrem](meyrem/plan.md) · [Gülbahar](gulbahar/plan.md)
- **Günlükler:** her kişinin klasöründeki `gunluk.md`
- **Kararlar:** [docs/adr/](../adr/) · **Kod kalıpları:** [docs/kod-kaliplari.md](../kod-kaliplari.md) · **Kapsam:** [docs/mvp-scope.md](../mvp-scope.md)

---

## 1. Bu planlar nasıl kullanılır?

1. Her kişi yalnızca **kendi** `plan.md` ve `gunluk.md` dosyasını düzenler. Böylece birleştirme çakışması olmaz.
2. Claude Code'da **`/durum <isim>`** yazın (örn. `/durum meyrem`, `/durum büşra t`). Komut şunları yapar:
   - O kişinin planında birleşmiş işleri `[x]` yapar.
   - Bağımlılıkları tamamlanmış ilk işi seçer, doğru dalı açar ve işi plandaki adımlara göre yapar.
   - Testleri çalıştırır, planı ve günlüğü günceller, commit'ler ve dalı push eder.
   - PR bağlantısını verir.
   - Ek açıklama gerekmez. Komut tanımı: [.claude/skills/durum/SKILL.md](../../.claude/skills/durum/SKILL.md).
3. **`/durum`** (isimsiz) yazılırsa herkesin ilerleme özeti gösterilir.
4. İş işaretleri:
   - `[ ]` yapılacak
   - `[~]` dalda yapıldı, PR açık veya incelemede
   - `[x]` `main` dalına birleşti
   - `[-]` iptal edildi (nedeni günlükte yazar)
5. Her **"K"** maddesi bir kontrol maddesidir. Birkaç iş bittikten sonra, yapılanların gerçekten çalıştığı `main` üzerinde doğrulanır.

## 2. Herkes için zorunlu kurallar

- **`main` dalına doğrudan push YOK.** Her görev planda yazan dalda yapılır ve PR ile birleştirilir.
- PR birleşmesi için **en az 1 onay + yeşil CI** gerekir. Kendi PR'ını onaylamak yok. Birleştirme yöntemi: **Squash and merge**.
- PR başlığı görev kimliğiyle başlar: `BT1.3: Giriş ve kayıt controller'ları`.
- Push'tan önce: `dart format lib test`, `flutter analyze`, `flutter test`. Migration değiştiyse `supabase db reset && supabase test db`.
- Repoya **gerçek kişisel veya sağlık verisi, şifre, secret/service_role anahtarı girmez.** `.env.*.json` dosyaları commit'lenmez.
- Uygulanmış migration dosyası değiştirilmez; düzeltme yeni migration ile yapılır.
- Takıldığında günlüğüne yaz ve ekip kanalına sor. Kararı sessizce değiştirme; değişiklik gerekiyorsa ilgili ADR'yi güncelleyen bir PR aç.

## 3. Takvim (öneri — Gamze ilk gün teyit eder)

| Hafta | Tarih | Hedef |
|---|---|---|
| 0 | 19 Ekim (ilk gün) | Kurulum, ilk PR, GitHub ve Supabase ayarları |
| 1 | 19–25 Ekim | Çalışan temel uygulama: auth, profil, rıza, profil RLS |
| 2 | 26 Ekim – 1 Kasım | Gebelik takibi ve haftalık içerik |
| 3 | 2–8 Kasım | Sağlık günlüğü ve kilo grafiği |
| 4 | 9–15 Kasım | Randevular, hatırlatma, hazırlık listesi |
| 5 | 16–22 Kasım | Kapı kontrolü, randevuya hazırlık ve PDF rapor |
| 6 | 23–29 Kasım | Entegrasyon, test, hata düzeltme |
| 7 | 30 Kasım – 6 Aralık | Final, APK, sunum |

Flutter 3.50 Kasım 2026'da çıkacak. Proje boyunca **Flutter 3.47.7**'de kalınır ve sürüm yükseltilmez.

## 4. Hafta kilometre taşları (Gamze, haftalık demo sonunda işaretler)

### Hafta 0
- [ ] Herkes Flutter 3.47.7 kurdu, `flutter test` yerelde geçiyor
- [ ] Herkesin ilk PR'ı (günlük başlangıcı) birleşti
- [ ] GitHub: `main` dal koruması açık (PR zorunlu, 1 onay, CI `flutter` işi zorunlu)
- [ ] Mevcut Supabase şeması dökümlendi, temizlik kararı verildi (G0.4)

### Hafta 1: Çalışan temel uygulama
- [ ] Demo: kayıt → giriş → açık rıza → profil → ana sayfa
- [ ] Demo: şifre sıfırlama kodla çalışıyor (yerelde)
- [ ] Kanıt: `profiles` pgTAP testleri yeşil; B, A'nın profilini okuyamıyor ve değiştiremiyor
- [ ] Release APK, Supabase'e bağlanabiliyor

### Hafta 2: Gebelik takibi
- [ ] Demo: gebelik bilgisi girilir; hafta+gün, trimester, kalan gün, TDT görünür
- [ ] Demo: haftalık içerik ve takvim, aynı hesaplamayla tutarlı
- [ ] Kanıt: `gestational_age` birim testleri ve `pregnancies` pgTAP testleri yeşil; CI veritabanı işi çalışıyor

### Hafta 3: Sağlık günlüğü
- [ ] Demo: dört ölçüm türü eklenir, düzenlenir, silinir
- [ ] Demo: geçmiş listesi ile kilo grafiği aynı veriyi gösteriyor
- [ ] Kanıt: `health_measurements` pgTAP (bileşik FK dahil) yeşil
- [ ] Paket S (belirti günlüğü): yapıldı / yapılmadı (karar günlükte)

### Hafta 4: Randevular
- [ ] Demo: randevu + sorular + not; hatırlatma gerçek Android cihazda geliyor; izin reddinde uygulama çalışıyor
- [ ] Demo: hastane çantası listesi işaretleniyor; uygulama yeniden açılınca veriler yerinde
- [ ] Kanıt: `appointments`, `appointment_questions`, `checklist_progress` pgTAP yeşil

### Hafta 5: Hazırlık ve rapor
- [ ] **Kapı kontrolü yapıldı (G5.0):** PDF ☐ yapılacak ☐ ertelendi
- [ ] Demo: soru ve not hazırlanır; (kapı geçildiyse) kayıt seçilir, PDF oluşturulur, paylaşımı kullanıcı başlatır
- [ ] Kanıt: rapor yalnızca oturumdaki kullanıcının verisini içeriyor (M5.2)

### Hafta 6: Entegrasyon
- [ ] Uçtan uca test E1–E8 geçiyor
- [ ] Güvenlik matrisi R1–R16 çalıştırıldı, kritik bulgu yok
- [ ] Bilinen kritik/yüksek hata yok (GitHub Issues)

### Hafta 7: Final
- [ ] Kurulum rehberi, kullanıcı rehberi, güvenlik raporu, mimari belgesi güncel
- [ ] Demo veritabanında yalnızca sentetik veri var
- [ ] Release APK gerçek cihazda kuruldu ve E1–E8 elle denendi
- [ ] `v1.0.0` etiketi ve GitHub Release

## 5. Haftalık iş sırası ve bağımlılıklar

Oklar "önce bu birleşmeli" anlamına gelir. `/durum` komutu bağımlılığı birleşmemiş işi atlar ve bir sonrakini seçer.

**Hafta 0–1**

```text
X0.1 (herkes: kurulum + ilk PR)
G0.2 GitHub ayarları   G0.3 Supabase erişimi → G0.4 şema dökümü
G1.1 iskelet ──┬→ G1.2 uygulama kimliği
               ├→ G1.3 test yardımcıları
               ├→ GC1.1 bileşenler → GC1.2 görünümler ─┐
               ├→ BT1.3 auth repository ──────────────┼→ BT1.4 auth ekranları → G1.4 yönlendirme
               └→ BY1.1 başlangıç formu (görünüm)      │
BT1.1 yerel Supabase → M1.1 pgTAP altyapısı            │
G0.4 → BT1.2 profiles tablosu → M1.2 profiles RLS → BT1.5 profil verisi → M1.3 rıza ekranı
BY1.2 içerik şeması      GC1.0 ekran akışları (bağımsız, ilk gün)
```

**Hafta 2:** `G2.1 hesap` ‖ `BT2.1 tablo → M2.1 RLS → BT2.2 veri → G2.2 özet + yönlendirme → GC2.1 kart` · `BY1.1 + BT2.2 → BT2.3 form bağlama` · `BY1.2 → BY2.2 hafta detay → GC2.3 ana sayfa kartı` · `M2.2 CI veritabanı işi` · `M2.3 oturum değişimi testi` (G2.2 sonrası)

**Hafta 3:** `G3.1 sınırlar → BY3.1 formlar` ‖ `BT3.1 tablo → M3.1 RLS → BT3.2 veri → G3.2 seriler → GC3.2 grafik` · `GC3.1 liste` · `BY3.1 + GC3.1 + BT3.2 → BT3.3 bağlama`

**Hafta 4:** `BT4.1 tablolar → M4.1 RLS → BT4.2/BT4.3 veri` · `G4.1 hatırlatma zamanı → GC4.2 bildirimler → M4.2 gizlilik` · `BY4.1 + GC4.1 + GC4.3 → BT4.4 bağlama` · `BT4.2 → G4.2 ana sayfa özeti`

**Hafta 5:** `G5.0 kapı` → (geçerse) `G5.1 rapor verisi → BT5.1 → GC5.2 PDF → M5.1 güvenlik → M5.2 test` · `BY5.1 seçim görünümü → GC5.1 önizleme → BT5.2 bağlama`

**Hafta 6–7:** Plan dosyalarındaki sıra.

## 6. Koşullu paketler

| Paket | İçerik | Koşul | Kararı veren |
|---|---|---|---|
| **P: PDF rapor** | G5.1, BT5.1, BT5.2, BY5.1 (seçim kısmı), BY5.2, GC5.1, GC5.2, M5.1, M5.2 | G5.0: E1–E8 `main` dalında çalışıyor, bütün pgTAP testleri yeşil, CI yeşil | Gamze, hafta 5 ilk gün |
| **S: Belirti günlüğü** | BY3.2, BT3.4, M3.3 | Hafta 3'ün çekirdek işleri (BY3.1, BT3.2, M3.1) çarşamba sonuna kadar birleşti | Gamze, hafta 3 çarşamba |

Paket iptal edilirse ilgili maddeler `[-]` yapılır ve nedeni günlüğe yazılır.

## 7. Ortak dosya sahipleri

| Dosya / klasör | Sahip | Kural |
|---|---|---|
| `lib/main.dart`, `lib/app/bootstrap.dart`, `lib/app/router.dart` | Gamze | Başkaları rota ekleyebilir; Gamze gözden geçirir. Küçük PR, birleştirmeden önce rebase. |
| `lib/app/theme.dart`, `lib/core/widgets/` | Gülbahar | |
| `lib/core/errors`, `lib/core/dates`, `lib/core/time`, `lib/core/config` | Gamze | |
| `lib/core/supabase/` | Büşra Tıraş (iskeleti Gamze kurar) | |
| `supabase/config.toml`, `supabase/migrations/*_create_*` | Büşra Tıraş | |
| `supabase/migrations/*_rls_*`, `supabase/tests/` | Meyrem | |
| `assets/content/`, `assets/checklists/` | Büşra Yaşar | İçerik gözden geçirici: Gülbahar |
| `pubspec.yaml` | Paketi ekleyen görev | Paket eklemek yalnızca planda yazan görevde yapılır |
| `.github/` | Gamze (CI veritabanı işi: Meyrem) | |

## 8. Gözden geçirme eşleşmeleri

| PR sahibi | Birincil gözden geçirici | Ek kural |
|---|---|---|
| Gamze | Büşra Tıraş | |
| Büşra Tıraş | Gamze | Migration varsa Meyrem de onaylar |
| Büşra Yaşar | Gülbahar | İçerik PR'ında Gülbahar kaynakla karşılaştırır |
| Meyrem | Büşra Tıraş | |
| Gülbahar | Büşra Yaşar | |

Birincil gözden geçirici 24 saat içinde dönmezse herhangi bir ekip üyesi onaylayabilir.

## 9. Hocaya demo nasıl yapılır? (Expo hakkında)

**Expo / Expo Go bu proje için kullanılamaz.** Expo, React Native (JavaScript) uygulamaları için bir araçtır; Flutter uygulamasını çalıştıramaz. Expo'ya geçmek, uygulamanın React Native ile baştan yazılması demektir ve bu, 7 haftalık bir projede mantıklı değildir.

Flutter'da her seferinde APK üretmek gerekmez:

| Yöntem | Ne zaman | Nasıl |
|---|---|---|
| **Telefonu bilgisayara bağlayıp çalıştırmak** (önerilen) | Haftalık demolar, hocaya gösterim | Telefonda Geliştirici seçenekleri → USB hata ayıklama (veya Android 11+ kablosuz hata ayıklama, `adb pair`). Ardından `flutter run --release --dart-define-from-file=.env.demo.json`. Uygulama telefonda açık kalır, kablo çıkarılabilir. |
| **Emülatörü ekrana yansıtmak** | Sınıfta projeksiyonla gösterim | Android Studio emülatörü + `flutter run` |
| **Release APK** | Final teslimi (hafta 7), hocanın kendi telefonuna kurması | `flutter build apk --release --dart-define-from-file=.env.demo.json` → `build/app/outputs/flutter-apk/app-release.apk`. Tek komut; GitHub Release'e eklenir. |

Demolar **bulut demo projesine** (sentetik hesaplar) bağlanır; yerel Supabase kullanılmaz.
