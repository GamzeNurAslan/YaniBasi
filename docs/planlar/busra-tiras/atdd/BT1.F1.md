---
gorev: BT1.F1
sahip: busra-tiras
dal: feature/bt1-f1-router-ekranlari
oncelik: yuksek
threat_model: gerekmedi
test_katmanlari: [W]
etkilenen_dosyalar:
  - lib/app/router.dart
  - lib/features/profile/presentation/profile_screen.dart
  - test/widget/app/profile_route_test.dart
---

# ATDD — BT1.F1: Router'ı ekran dosyalarına bağlama

## Persona ve hedef
Oturumu açık kullanıcı; Profil sekmesinde adını kaydedebilir, rızasını geri alabilir ve gebelik bilgilerini düzenlemeye geçebilir. Giriş, kayıt ve şifre sıfırlama rotaları BT1.4 ekranlarını kullanır.

## Kullanıcı hikâyesi
Kullanıcı olarak Profil sekmesinde adımı değiştirdiğimde bunun kaydedilmesini istiyorum; böylece uygulama bana doğru adla hitap eder.

## Kabul ölçütleri
1. [Kritik] AC-1: Given oturum açık, When `/profil` açılır ve ad düzenlenip "Kaydet"e basılır, Then `ProfileRepository.updateDisplayName` bir kez çağrılır ve yeni ad görünür.
2. [Yüksek] AC-2: Given `/profil`, When "Gebelik bilgilerini düzenle"ye basılır, Then `/profil/gebelik` (gebelik düzenleme ekranı) açılır.
3. [Yüksek] AC-3: `/giris`, `/kayit`, `/sifre-sifirla`, `/profil` rotaları sırasıyla `SignInScreen`, `SignUpScreen`, `ResetPasswordScreen`, `ProfileScreen` kullanır; `router.dart` içinde bu rotaların özel kopyaları yoktur.
4. [Orta] AC-4: Mevcut yönlendirme davranışı değişmez (`router_redirect_test`, `pregnancy_flow_test`, `app_smoke_test` geçer).
- AC-S1: Yeni log yok; hatalar `userMessageOf` ile gösterilir (ekranlarda zaten böyle).

## Davranış sözleşmesi
| # | Durum | Dönen / hata | Yan etki | Kullanıcı ne görür | AC |
|---|---|---|---|---|---|
| 1 | Happy path: ad kaydı | — | `updateDisplayName` 1 kez, profil yeniden okunur | yeni ad | AC-1 |
| 2 | Ad geçersiz | View engeller | repository çağrılmaz | alan mesajı | BT1.5 AC-3 |
| 5 | Ağ hatası | `NetworkFailure` | yok | SnackBar mesajı | BT1.5 |
| 9 | Gebelik düzenleme bağlantısı | — | `/profil/gebelik` | düzenleme ekranı | AC-2 |

Satır 3, 4, 6, 7, 8 bu görevde yeni davranış getirmez; BT1.5 sözleşmesi geçerlidir.

## Test eşlemesi
| AC | Test kimliği | Dosya | Tür |
|---|---|---|---|
| AC-1, AC-2 | W | test/widget/app/profile_route_test.dart | widget (router) |
| AC-3 | — | `grep -n "_SignInRoute\|_SignUpRoute\|_ResetPasswordRoute\|_ProfileRoute" lib/app/router.dart` → boş | kod denetimi |
| AC-4 | W | test/widget/app/*.dart | widget |

## Kapsam dışı
- Ekranların görünümü ve yönlendirme kuralları (`redirect.dart`) değişmez.
- Gerçek Supabase'e karşı elle deneme BT2.K'de.
