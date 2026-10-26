# Eşik teyidi (Q15 · BY2.3)

Trimester sınırları ve ölçüm giriş aralıklarının kaynakla karşılaştırılması. Değerlerin tek kaynağı [data-model.md §4.2, §4.4, §5.3](../data-model.md); bu belge onları değiştirmez, gerekçesini ve kaynağını kaydeder.

- **Kontrol tarihi:** 2026-10-19 · **Yazan:** Büşra Yaşar
- **Ana kaynak:** T.C. Sağlık Bakanlığı, *Doğum Öncesi Bakım Yönetim Rehberi* (2018), WHO platformu kopyası ([bağlantı](https://platform.who.int/docs/default-source/mca-documents/policy-documents/guideline/TUR-MN-21-01-GUIDELINE-2018-tur-Antenatal-Care-Management-Guidelines.pdf)). Sayfa numaraları **PDF sayfa sırasıdır** (48 sayfa); rehberin kendi basılı numaralandırması farklıdır.
- **Yöntem:** PDF'in metni çıkarıldı ve "trimester", "hafta", "mmHg", "nabız", "kan şekeri", "kilo" aranarak ilgili cümleler okundu.

## 1. Trimester sınırları

| Eşik | Değer | Kaynak | Yorum |
|---|---|---|---|
| 1. trimester | 0+0 – 13+6 | Rehberde **hafta aralığıyla tanımlanmıyor** (bkz. aşağı) | Gösterim kabulü |
| 2. trimester | 14+0 – 27+6 | Rehberde tanımlanmıyor | Gösterim kabulü |
| 3. trimester | 28+0 ve sonrası | Rehberde tanımlanmıyor | Gösterim kabulü |

**Bulgu.** Rehber "1.", "2. ve 3." trimester ifadelerini yalnızca bağlam içinde kullanıyor (örn. düşük öyküsü PDF s. 13, aspirin/tromboprofilaksi PDF s. 39, aşı PDF s. 48) ve trimesterleri hafta numarasıyla tanımlamıyor. Bunun yerine izlem pencerelerini hafta aralığıyla veriyor:

| İzlem | Hafta | Rehberde yeri |
|---|---|---|
| 1. izlem | gebeliğin ilk 14 haftası içinde (14. haftadan sonra tespit edilen gebelik de "ilk izlem" sayılır) | PDF s. 10 |
| 2. izlem | 18–24. hafta | PDF s. 23 |
| 3. izlem | 24–28. hafta | PDF s. 27 |
| 4. izlem | 36–38. hafta | PDF s. 31 |

Rehberdeki "ilk 14 hafta" penceresi, 13+6'dan sonra 2. trimesterin başlamasıyla (14+0) **çelişmiyor**. 28. hafta sınırı da 3. izlem penceresinin (24–28) bitişiyle uyumlu.

**Rehber dışı doğrulama (sınırlı).** 13+6 / 14+0 / 27+6 / 28+0 sınırları ACOG tanımı olarak yaygın aktarılıyor, ancak bunu yalnızca ikincil siteler üzerinden görebildim; acog.org asıl sayfasına erişilemedi ([content-strategy §7](../content-strategy.md)). Bazı kaynaklar (NHS, Cleveland Clinic, Avustralya Better Health Channel) 2. trimesteri 13. haftada başlatıyor. Yani **tek bir evrensel tanım yok**.

**Sonuç.** Mevcut sınırlar korunur ve "gösterim kabulü" olarak etiketlenir. Rehberle çelişki bulunmadı, bu yüzden G2.1 testleri değişmez ve Gamze'ye issue açılmadı. Arayüzde trimester bilgisini tıbbi sınıflama gibi sunma; uygulamanın hesabı olduğunu belirten tahmin notu ([data-model §4.4](../data-model.md)) kalır.

> Açık nokta: ACOG birincil kaynağı doğrulanamadı. Erişilebilirse bu tabloya eklenmeli; yoksa sınırlama sunumda söylenebilir.

## 2. Ölçüm giriş aralıkları

Bu aralıklar **yazım hatası ve birim karışıklığını yakalamak** içindir; klinik eşik değildir ve kullanıcıya "yüksek/düşük" yorumu yapılmaz ([content-strategy §5](../content-strategy.md)).

| Ölçüm | Aralık (data-model §5.3) | Rehberde geçen klinik değerler | Aralık bunları kapsıyor mu? | Yorum |
|---|---|---|---|---|
| Kilo | 20–300 kg | Yalnızca VKİ'ye göre toplam kilo alımı tablosu (PDF s. 15); mutlak kilo aralığı yok | — | Giriş makullüğü, klinik eşik değil |
| Sistolik | 50–260 mmHg | 140 (yüksek kabul), 160 (tekrar ölç) (PDF s. 15, 35) | Evet | Giriş makullüğü |
| Diyastolik | 30–160 mmHg | 90, 110 (PDF s. 15, 35) | Evet | Giriş makullüğü |
| Nabız | 30–220 atım/dk | <60 ve >100 "değerlendiriniz" (PDF s. 15) | Evet | Giriş makullüğü |
| Kan şekeri | 20–600 mg/dl | AKŞ ≥126, rastgele ≥200 (PDF s. 18) | Evet | Giriş makullüğü |

**Bulgu.** Rehberin anılan klinik değerlerinin hepsi aralıkların içinde kalıyor; yani aralıklar gerçek ölçümleri reddetmez. Kaynak mutlak giriş sınırı vermediği için bu sınırlar "kabul"dür ve aşağıdaki makullük gerekçesiyle korunur:

- 20 kg / 300 kg: yetişkin gebe için fiziksel olarak imkânsız uçlar (yanlış birim, örn. libre, ya da eksik rakam).
- Sistolik 50–260, diyastolik 30–160: üst uçlar rehberin acil eşiğinin (160/110) belirgin üstünde; alt uçlar yazım hatasını yakalar. Sistolik > diyastolik kuralı ayrıca var.
- Nabız 30–220: rehberin 60/100 sınırlarını rahatça kapsar.
- Kan şekeri 20–600: mg/dl dışı birimden (mmol/L) girilen küçük değerleri (örn. 5,4) 20'nin altında yakalar.

**Sonuç.** Değişiklik önerisi yok; issue açılmadı, BT3.1 ve G3.1 için bildirim gerekmiyor.

## 3. Sınırlamalar

- Rehber 2018 tarihli; güncel revizyonu doğrulanamadı ([content-strategy §7](../content-strategy.md)).
- Aralık gerekçeleri uygulamanın giriş kontrolüne aittir; tıbbi bir görüş değildir ve Gülbahar'ın PR incelemesine açıktır.
