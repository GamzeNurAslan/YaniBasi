# ADR-002: Durum yönetimi ve navigasyon

- **Durum:** Accepted (2026-10-18; ekip ilk toplantıda itiraz ederse güncellenir)
- **Tarih:** 2026-10-17
- **Brif karşılaştırması:** Durum yönetimi **Agree** (Riverpod, kod üretimi olmadan). Navigasyon **Agree** (`go_router`).

## Bağlam

- Mevcut kodda durum yalnızca `setState(selectedIndex)` ile yönetiliyor. Auth akışı, veri yükleme ve paylaşılan durum yok.
- Ekranların neredeyse tamamı Supabase'den **asenkron** veri yükleyecek. Bu, yükleniyor/boş/hata/veri durumlarının her ekranda tutarlı ele alınmasını gerektiriyor (görev dağılımı: Gülbahar, hata/boş durum ekranları).
- Oturum değiştiğinde önceki kullanıcının verisi temizlenmeli ([security-and-privacy.md §6.4](../security-and-privacy.md#64-çıkış-ve-kullanıcı-değişimi)).
- Ekipte hangi kütüphanenin bilindiği bilinmiyor (Q13).

## Karar

### Durum yönetimi

1. **`flutter_riverpod` 3.x, kod üretimi olmadan** (`riverpod_generator`/`build_runner` yok).
2. Kullanılan sağlayıcı seti sınırlı tutulur:
   - `Provider`: `SupabaseClient`, repository'ler, `clockProvider`
   - `StreamProvider`: `authStateProvider` (`onAuthStateChange`) ve bundan türeyen `currentUserIdProvider`
   - `FutureProvider` / `AsyncNotifierProvider`: ekran verisi ve kaydetme işlemleri
   - `NotifierProvider`: yalnızca senkron, paylaşılan UI durumu gerekiyorsa
3. Tek bir widget'a ait geçici durum için `setState` kullanılmaya devam edilir.
4. Kullanıcıya özel her sağlayıcı `currentUserIdProvider` değerini izler. Kullanıcı değişince otomatik olarak yeniden oluşturulur.
5. Sağlayıcılar özellik klasöründe tanımlanır: repository sağlayıcısı `data/` altında, controller `presentation/` altında. Global bir `providers.dart` dosyası olmaz.
6. Ekranlar `AsyncValue` sonucunu ortak `AsyncValueView` widget'ıyla gösterir.

### Navigasyon

1. **`go_router`** ile `MaterialApp.router`.
2. Oturum, rıza ve başlangıç kontrolü `redirect` içinde yapılır: oturum yoksa `/giris`, geçerli rıza yoksa `/riza`, aktif gebelik yoksa `/baslangic`. Kurallar `lib/app/redirect.dart` içinde saf bir fonksiyondur ([architecture.md §3](../architecture.md#3-navigasyon-akışı)). Auth akışı `refreshListenable` (auth stream'ine bağlı bir `Listenable`) ile tetiklenir.
3. Alt sekmeler **`StatefulShellRoute.indexedStack`** ile kurulur. Her sekme kendi gezinme yığınını korur. Mevcut `NavigationBar` görünümü korunur.
4. Derin bağlantı MVP'de **yok**. Şifre sıfırlama için OTP kodu tercih edilirse gerekmez ([security-and-privacy.md §6.2](../security-and-privacy.md#62-e-posta-doğrulama-ve-şifre-sıfırlama-önemli-kısıt)).
5. Navigasyon kontrolü yetkilendirmenin yerini almaz; asıl kontrol RLS'dir.

## Alternatifler

### Durum yönetimi

| Ölçüt | Yerleşik (`setState` + `ChangeNotifier`/`ValueNotifier`, DI için `provider`) | **Riverpod 3 (codegen yok)** | BLoC (`flutter_bloc` 9.x) |
|---|---|---|---|
| Öğrenme maliyeti | Düşük. Flutter'ın kendi API'leri; Flutter mimari rehberinin örnekleri bu yaklaşımla yazılmış | Orta. `ref.watch`/`read`, sağlayıcı türleri, `AsyncValue` | Yüksek. Event, state ve bloc sınıfları |
| Asenkron veri | Elle: her view model'de `isLoading`/`error` alanları yazılır; 5 kişide tutarsızlaşma riski | Yerleşik `AsyncValue` (loading/error/data) | `Cubit` + durum sınıfları; tutarlı ama ayrıntılı |
| Test edilebilirlik | İyi (view model ayrı test edilir); DI için ayrıca `provider` gerekir | Çok iyi: `ProviderContainer(overrides: [...])` / `ProviderScope(overrides:)` ile fake repository | Çok iyi (`bloc_test`) |
| Oturum değişiminde temizlik | Elle | Bağımlılık grafiğiyle otomatik | Elle veya yeniden oluşturma |
| Proje büyüklüğüne uygunluk | Küçük–orta | Küçük–orta | Orta–büyük |
| 7 haftaya etkisi | Hızlı başlangıç, sonra tekrarlayan kod | İlk hafta öğrenme, sonra tutarlı ve hızlı | En çok tekrarlayan kod |
| Ek paket | `provider` (DI için) | `flutter_riverpod` | `flutter_bloc` (+ `bloc_test`) |
| Bakım (pub.dev, 2026-10-17) | — | 3.4.3, 43 gün önce, doğrulanmış yayıncı, Dart ≥3.12 | 9.1.1, 17 ay önce, doğrulanmış yayıncı |

**Neden Riverpod:** Projenin baskın deseni "Supabase'den asenkron yükle, dört durumu göster, kullanıcı değişince temizle". Riverpod bu üç işi tek bir mekanizmayla, ek tekrarlayan kod yazmadan çözüyor. Test override'ları, Flutter rehberinin önerdiği fake tabanlı testleri doğrudan destekliyor. **Kod üretimi kullanılmaması**, `build_runner` adımını, üretilen dosyaların çakışmasını ve ek öğrenme yükünü ortadan kaldırır.

**Yerleşik yaklaşım neden ikinci sırada:** Flutter rehberi `ChangeNotifier` kullanımını "Conditional", DI için `provider` paketini "Strongly recommend" olarak sınıflandırıyor. Ekipte Riverpod deneyimi yoksa ve ilk hafta örnek kalıp oturmazsa (Q13) bu yaklaşım makul bir geri dönüş yoludur. Bu durumda karar 1. hafta sonunda yeniden değerlendirilir.

**BLoC neden değil:** Bu ölçekte en fazla tekrarlayan kodu üretiyor ve paket 17 aydır güncellenmemiş. Bu son nokta tek başına bir sorun değil, ama ek bir avantaj da sağlamıyor.

### Navigasyon

| Ölçüt | Yerleşik `Navigator` (mevcut) | **`go_router` 18.x** |
|---|---|---|
| Auth/onboarding yönlendirmesi | Elle; her ekranda kontrol veya kök widget'ta koşullu ağaç | Merkezi `redirect` |
| Alt sekmelerde yığın koruma | Elle (`IndexedStack` + ayrı `Navigator`'lar) | `StatefulShellRoute.indexedStack` |
| Android geri tuşu | Elle | Yönlendirici yönetir |
| Test | Widget testinde ekran açılabilir | Başlangıç konumu verilerek belirli rotadan test |
| Bakım | SDK | flutter.dev yayıncısı, 18.1.0 (3 gün önce), "feature-complete": yalnızca hata düzeltmeleri yapılıyor |
| Maliyet | Paket yok | Bir paket, rota tablosu öğrenimi |

Flutter rehberi `go_router` kullanımını "Recommend" olarak sınıflandırıyor ("90% of Flutter applications"). Auth yönlendirmesi ve sekme yığınları elle yazılsaydı go_router'ın sağladığı yapının çoğu yeniden yazılmış olurdu.

## Sonuçlar ve ödünleşimler

- (+) Tutarlı asenkron durum, kolay test, oturum değişiminde güvenli temizlik.
- (−) İlk haftada öğrenme maliyeti. Azaltmak için tek bir özellikte (ör. `pregnancy`) örnek kalıp yazılır ve diğer özellikler bu kalıbı kopyalar.
- (−) `go_router` "feature-complete" durumda; yeni özellik beklenmemeli. MVP ihtiyaçları mevcut API ile karşılanıyor.
- (−) `app/router.dart` ortak bir dosyadır ve çakışma riski taşır; tek bir sorumlusu olmalıdır (Q12).

## Güvenlik ve test etkileri

- W8 testi: kullanıcı değişiminde önceki verinin görünmediği doğrulanır.
- W1 testi: redirect kuralları (oturum yok, gebelik yok, ikisi de var).
- `redirect` yalnızca kullanıcı deneyimi içindir; RLS testleri ayrıca yapılır.

## Sonuç (2026-11-19)

Karar uygulandı. Riverpod 3 kod üretimi olmadan kullanılıyor; asenkron
controller'lar ve test override'ları yerleşik. `go_router`, saf `redirectFor`
fonksiyonu ile oturum/rıza/gebelik kapılarını ve `StatefulShellRoute.indexedStack`
ile dört sekmeli kabuğu yönetiyor.

## Kaynaklar

| Başlık | URL | Kontrol | Desteklediği karar | Sınırlama |
|---|---|---|---|---|
| Flutter: State management options | https://docs.flutter.dev/data-and-backend/state-mgmt/options | 2026-10-17 | Yerleşik seçenekler, paket seçiminin bağlama bağlı olması | Belirli paket önermiyor |
| Flutter: Architecture recommendations | https://docs.flutter.dev/app-architecture/recommendations | 2026-10-17 | `ChangeNotifier` (Conditional), DI + `provider` (Strongly recommend), `go_router` (Recommend), fake'ler | — |
| `flutter_riverpod` sürümleri | https://pub.dev/packages/flutter_riverpod/versions | 2026-10-17 | 3.4.3, Dart ≥3.12 | Sayfa codegen'in isteğe bağlı olduğunu açıkça söylemiyor; manuel sağlayıcıların 3.x API'sinde bulunduğu ilk kalıp yazılırken doğrulanmalı |
| `go_router` | https://pub.dev/packages/go_router | 2026-10-17 | 18.1.0, feature-complete, `redirect` | — |
| `go_router` sürümleri | https://pub.dev/packages/go_router/versions | 2026-10-17 | Dart ≥3.12 | — |
| `StatefulShellRoute` API | https://pub.dev/documentation/go_router/latest/go_router/StatefulShellRoute-class.html | 2026-10-17 | Sekme başına ayrı Navigator, `indexedStack` | — |
| `flutter_bloc` | https://pub.dev/packages/flutter_bloc | 2026-10-17 | 9.1.1, 17 ay önce | — |

## Yeniden değerlendirme koşulları

- 1. hafta sonunda örnek kalıp ekip tarafından benimsenmediyse → `ChangeNotifier` + `provider`.
- Derin bağlantı veya web desteği gerçek gereksinim olursa → rota yapısı gözden geçirilir.
- Riverpod 4 veya `go_router` için kırıcı bir sürüm çıkarsa → proje süresince yükseltme yapılmaz.
