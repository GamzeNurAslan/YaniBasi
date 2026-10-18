## Görev

- **Kimlik:** <!-- örn. BT1.3 (PR başlığı da "BT1.3: …" ile başlamalı) -->
- **Plan:** <!-- örn. docs/planlar/busra-tiras/plan.md → BT1.3 -->

## Ne değişti?

<!-- Kısa madde listesi. Yeni dosyalar, değişen davranış, eklenen paketler. -->

-

## Nasıl test edildi?

- [ ] `dart format lib test` (değişiklik bırakmadı)
- [ ] `flutter analyze` (sorun yok)
- [ ] `flutter test` → <!-- örn. 42/42 geçti -->
- [ ] `supabase db reset && supabase test db` → <!-- supabase/ değiştiyse; değişmediyse "gerekmedi" yaz -->
- [ ] Emülatörde / cihazda elle denendi → <!-- ne denendi, sonuç -->

## Kontrol listesi

- [ ] `main` dalına doğrudan push yapmadım; bu PR kendi dalımdan.
- [ ] Repoda secret, şifre, `.env.*.json` veya gerçek kişisel/sağlık verisi yok.
- [ ] Log ve hata mesajlarında sağlık verisi, not, e-posta, token yok.
- [ ] Yeni tablo varsa: RLS açık, GRANT açıkça yazılı, `anon` için yetki yok, pgTAP testi var (veya Meyrem'in `rls_` görevi planda).
- [ ] Uygulanmış (main'deki) bir migration dosyasını değiştirmedim.
- [ ] Ekran değiştiyse: renkler yalnızca `AppColors`/`colorScheme`'den; mor ton, degrade, yapay zekâ çağrıştıran ikon yok ([tasarım kuralları](https://github.com/GamzeNurAslan/YaniBasi/blob/main/docs/ui/tasarim-kurallari.md)); ekran görüntüsü eklendi.
- [ ] Planımda madde `[~]` ve kabul ölçütleri işaretli; `gunluk.md` güncel.
- [ ] Gözden geçirici [ANA-PLAN §8](https://github.com/GamzeNurAslan/YaniBasi/blob/main/docs/planlar/ANA-PLAN.md#8-gözden-geçirme-eşleşmeleri)'e göre atandı.

## Bilinen eksikler / notlar

<!-- Yoksa "Yok" yaz. Sonraya kalan iş varsa hangi görevde yapılacağını belirt. -->
