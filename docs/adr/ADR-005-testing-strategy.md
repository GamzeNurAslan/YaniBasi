# ADR-005: Test stratejisi

- **Durum:** Accepted (2026-10-18; ekip ilk toplantıda itiraz ederse güncellenir)
- **Tarih:** 2026-10-17
- **Brif karşılaştırması:** **Agree**. Brif §7 ve §21'deki katmanlar doğrulandı. Araçlar somutlaştırıldı: pgTAP + yerel Supabase, Riverpod override'ları, `integration_test`.
- **Ayrıntı:** [testing-strategy.md](../testing-strategy.md)

## Bağlam

- Mevcut tek test (`test/widget_test.dart`) var olmayan `MyApp` sınıfını kullandığı için derlenmiyor. CI, entegrasyon testi ve DB testi yok.
- En yüksek riskler şunlar: yanlış gebelik haftası, kullanıcılar arası veri sızıntısı, hatalı ölçüm verisi.
- Ekip 5 kişi ve görev dağılımı her modülün kendi testlerini öngörüyor. Meyrem ayrıca bütün modüllerin erişim testlerinden sorumlu.

## Karar

| Katman | Araç | Kapsam | Ne zaman |
|---|---|---|---|
| Birim | `flutter_test` | Gebelik hesabı, tarih dönüşümü, doğrulama, model eşleme, hata eşleme (U1–U7) | Her PR, CI |
| Widget | `flutter_test` + `ProviderScope(overrides:)` ile fake repository | Yükleniyor/boş/hata/veri, formlar, redirect, kullanıcı değişimi (W1–W9) | Her PR, CI |
| DB/RLS | Supabase CLI + Docker + pgTAP + basejump test yardımcıları | R1–R15 ve kısıt testleri | `supabase/**` değiştiğinde, CI |
| Uçtan uca | `integration_test`, yerel Supabase + Android emülatörü | E1–E8 | Haftalık demodan önce, yerelde |
| Manuel | Gerçek Android cihaz, **release APK** | [testing-strategy.md §6.1](../testing-strategy.md#61-manuel-cihaz-kontrolleri-gerçek-android-cihaz) | Haftalık demodan önce |
| Statik | `dart format`, `flutter analyze` (`flutter_lints`) | Bütün kod | Her PR, CI |

- Mock kütüphanesi (`mocktail`, `mockito`) **eklenmez**. Flutter rehberi fake kullanımını öneriyor ve Dart sınıfları `implements` ile taklit edilebiliyor.
- Testler bulut projesine bağlanmayı reddeder (URL kontrolü).
- CI: GitHub Actions'da iki iş: `flutter` ve `database`. `main` dalı koruması ve en az bir onay.

## Alternatifler

| Seçenek | Değerlendirme |
|---|---|
| RLS'yi yalnızca uygulama arayüzünden test etmek | Brif ve bu çalışma reddediyor: arayüz hatası, DB'nin erişimi engellediğini kanıtlamaz |
| RLS'yi Dart testinden bulut projesine karşı test etmek | Gerçek veri ve kota riski; tekrarlanabilirlik düşük. Yerel yığın tercih edildi. |
| Emülatörlü entegrasyon testini CI'da çalıştırmak | Değerli ama kurulum maliyeti yüksek; çekirdek akış tamamlandıktan sonra, zaman kalırsa |
| `mocktail` | Ek paket; fake'ler yeterli |
| Kapsam yüzdesi hedefi | Riskli noktalara odaklanmayı bozar; hedef konmadı |

## Gerekçe

- Supabase, `supabase test db` + pgTAP aracını ve iki kullanıcılı izolasyon testini resmî belgelerinde örnekliyor. Her test `begin … rollback` içinde çalıştığı için veri bırakmıyor.
- Saf tarih fonksiyonlarında birim testi en ucuz ve en etkili kontroldür. Brif ve görev dağılımı (Gamze, hafta 2) bunu istiyor.
- Docker Desktop bu makinede kurulu, dolayısıyla yerel yığın hemen kurulabilir.

## Sonuçlar ve ödünleşimler

- (+) Güvenlik iddiaları tekrar çalıştırılabilir kanıta dönüşür (görev dağılımı hafta 1, Meyrem: *"kanıtlamak"*).
- (−) Docker ve Supabase CLI kurulumu her geliştiricide gerekmez, ama RLS testi yazan ve migration yazan kişilerde gerekir.
- (−) Uçtan uca test yerelde kalırsa unutulma riski var. Haftalık demo kontrol listesine eklenir.

## Güvenlik ve test etkileri

Bu ADR'nin kendisi bir test kararıdır. Ek olarak test verisi yalnızca sentetiktir ve secret key hiçbir test yapılandırmasında bulunmaz.

## Sonuç (2026-11-19)

Karar uygulandı. Birim ve widget testleri fake repository/ProviderScope
override'ları kullanır; pgTAP testleri yerel Supabase'de çalışır. E1–E8 akışı
Android emülatörü ve yerel Supabase ile doğrulandı. GitHub Actions'ta `flutter`
ve `database` işleri çalışır; entegrasyon testi bulut URL'sine bağlanmayı reddeder.

## Kaynaklar

| Başlık | URL | Kontrol | Desteklediği karar | Sınırlama |
|---|---|---|---|---|
| Supabase: Testing your database | https://supabase.com/docs/guides/database/testing | 2026-10-17 | pgTAP, `supabase test db` | — |
| Supabase: Advanced pgTAP testing | https://supabase.com/docs/guides/local-development/testing/pgtap-extended | 2026-10-17 | İki kullanıcılı test, yardımcılar | Yardımcı fonksiyon imzaları sürüme göre doğrulanmalı |
| Supabase: Local development | https://supabase.com/docs/guides/local-development | 2026-10-17 | Docker gereksinimi | — |
| Flutter: Architecture recommendations | https://docs.flutter.dev/app-architecture/recommendations | 2026-10-17 | Fake'ler, bileşenleri ayrı test etme | — |

## Yeniden değerlendirme koşulları

- 4. hafta sonunda E1–E8 kararlı hâle geldiyse → emülatörlü CI işi eklenir.
- CI süresi PR'ları yavaşlatırsa → `database` işi yalnızca `supabase/**` değişikliklerinde çalıştırılır (zaten öneri bu).
