# İçerik Stratejisi

- **Durum:** Accepted (2026-10-18); uygulandığı hâliyle güncellendi (2026-11-24, BY7.2)
- **Tarih:** 2026-10-17
- **İlgili:** [ADR-006](adr/ADR-006-content-strategy.md)
- **İçerik sorumlusu (görev dağılımına göre):** Büşra Yaşar: haftalık gelişim içerikleri, kaynaklar, bilgilendirme metinleri

## 1. Kaynak önceliği

| Sıra | Kaynak türü | Örnekler | Not |
|---|---|---|---|
| 1 | Türkiye resmî sağlık kurumları | T.C. Sağlık Bakanlığı, Halk Sağlığı Genel Müdürlüğü: *Doğum Öncesi Bakım Yönetim Rehberi* (2018, Yayın No 925) | Türkiye'deki izlem uygulamasıyla uyumlu. Güncel bir revizyon olup olmadığı **doğrulanamadı**; hsgm.saglik.gov.tr kontrol edilmeli. |
| 2 | Uluslararası sağlık kuruluşları | WHO, *Recommendations on antenatal care for a positive pregnancy experience* (2016) | Genel çerçeve. WHO en az 8 temas öneriyor; Türkiye rehberi risksiz gebelikte en az 4 izlem öngörüyor. İkisi aynı ekranda karıştırılmamalı. |
| 3 | Klinik dernek rehberleri | ACOG Committee Opinion 700 (TDT tahmini) | Hesaplama yöntemi için ([data-model.md §4](data-model.md#4-gebelik-tarihi-hesaplama-kuralları)) |
| 4 | Kamu sağlık hizmeti hasta bilgilendirme sayfaları | NHS *Pregnancy week by week* (4–41. haftalar) | Haftalık konu başlıkları için yararlı. Sayfa "© Crown copyright"; yeniden kullanım koşulları bu çalışmada **okunmadı**. Metin kopyalanmaz, yalnızca kaynak olarak gösterilir. |

**Uygulamada fiilen kullanılanlar:** Haftalık içerik yalnızca 1. ve 4. sıradaki kaynaklara (Sağlık Bakanlığı rehberi, NHS) dayanır. WHO 2016 kaynağı `weekly_tr.json` içinde kayıtlıdır ama hiçbir haftaya bağlanmamıştır (genel çerçeve olarak tutuldu). ACOG, yalnızca TDT hesabı için kullanıldı ([data-model.md §4](data-model.md#4-gebelik-tarihi-hesaplama-kuralları)); haftalık içerikte kaynak olarak yer almaz.

**Kullanılmayacaklar:** forumlar, kaynak göstermeyen bloglar, ürün satan siteler, AI tarafından üretilip doğrulanmamış metin.

## 2. Telif ve alıntı

- Sağlık Bakanlığı rehberinin künye sayfasında şu ifade yer alıyor: *"Kaynak gösterilmeksizin alıntı yapılamaz. Kısmen dahi olsa alınamaz, çoğaltılamaz, yayımlanamaz."* Bu nedenle kaynak metinler **kopyalanmaz**. Ekip kendi özgün özetlerini yazar ve kaynağı belirtir.
- Her içerik maddesi en az bir kaynağa bağlanır. Kaynağı olmayan sağlık iddiası yayımlanmaz.
- Uygulamanın kendi açıklamaları (ör. "Bu hafta sorularını not alabilirsin") ile kaynağa dayanan bilgiler ayrılır: kaynaklı içerikte kaynak bağlantısı görünür.

## 3. Saklama biçimi

**Karar:** Haftalık içerik ve hazırlık listesi şablonu, uygulamayla birlikte gelen yerel JSON dosyalarında tutulur. Gerekçe [ADR-006](adr/ADR-006-content-strategy.md) içindedir.

`assets/content/weekly_tr.json` (önerilen şema):

```json
{
  "schema_version": 1,
  "content_version": "2026-11-24",
  "sources": [
    {
      "id": "saglik-bakanligi-dobr-2018",
      "title": "Doğum Öncesi Bakım Yönetim Rehberi",
      "publisher": "T.C. Sağlık Bakanlığı Halk Sağlığı Genel Müdürlüğü",
      "url": "https://…",
      "accessed_on": "2026-10-17"
    }
  ],
  "weeks": [
    {
      "week": 12,
      "status": "published",
      "title": "…",
      "baby": "…",
      "mother": "…",
      "tips": ["…"],
      "source_ids": ["saglik-bakanligi-dobr-2018"],
      "written_by": "Büşra Yaşar",
      "reviewed_by": "…",
      "reviewed_on": "2026-11-05"
    }
  ]
}
```

| Alan | Gerekli mi | Neden |
|---|---|---|
| `source_ids` + `sources[].url` | **Evet** | İzlenebilirlik; kullanıcı kaynağı görebilir |
| `accessed_on` / `reviewed_on` | **Evet** | Sağlık bilgisi eskir. Hangi tarihte kontrol edildiği bilinmeli ve uygulamada "Son gözden geçirme" olarak gösterilebilmeli. |
| `reviewed_by` | **Evet** | İkinci kişi kontrolü yapıldığının kanıtı |
| `status` (`draft`/`published`) | **Evet** | Uygulama yalnızca `published` içeriği gösterir. Eksik haftalar "Bu hafta için içerik hazırlanıyor" olarak görünür. |
| `content_version` | Evet | Hangi APK'da hangi içerik sürümü olduğunun takibi |
| Dil alanı | Hayır | Dosya adı (`_tr`) yeterli; çoklu dil MVP dışı |

**Kapsam (uygulandığı hâliyle, `content_version` 2026-11-24):** `weekly_tr.json` 4–40. haftalar için 37 kayıt içerir. **9 hafta `published`** (8, 12, 16, 20, 24, 28, 32, 36, 40); bunların hepsi Büşra Yaşar tarafından yazıldı, Gamze Nur Aslan tarafından 2026-11-01'de incelendi. **28 hafta `draft`** (4–7, 9–11, 13–15, 17–19, 21–23, 25–27, 29–31, 33–35, 37–39); yazıldı ama incelenmediği için uygulamada gösterilmez. Her haftada kısa bir bebek ve anne metni ile birkaç öneri bulunur; kaynak sayıları: NHS 37 hafta, Sağlık Bakanlığı rehberi 25 hafta.

`assets/checklists/hospital_bag_tr.json`: `{ "list_key": "hospital_bag", "items": [{ "key": "kimlik_karti", "title": "…", "group": "anne" }] }`. `key` değerleri asla yeniden kullanılmaz ([data-model.md §5.6](data-model.md#56-checklist_progress)).

## 4. Gözden geçirme süreci

1. İçerik sorumlusu metni yazar ve `status: "draft"` ile PR açar.
2. **İkinci bir ekip üyesi**, kaynak bağlantısını açarak metnin kaynakla çeliştiği bir nokta olup olmadığını kontrol eder ve `reviewed_by`/`reviewed_on` alanlarını doldurur.
3. **Karar (Q14):** Ekipte sağlık uzmanı yok; gözden geçirici **Gamze**'dir ve her metni kaynağıyla cümle cümle karşılaştırır. AI taslak yazabilir, ama bu karşılaştırma yapılmadan `published` yapılmaz. Uzman incelemesi olmadığı için uygulamadaki not bunu dürüstçe belirtir: "Metinler kaynaklardan özetlenmiştir; bir sağlık profesyoneli tarafından incelenmemiştir."
4. `status: "published"` olarak birleştirilir.

**Süreç pratikte nasıl işledi:** Önce demo haftaları (24 ve çevresi) ile tehlike işaretleri listesi Gamze'nin incelemesinden geçti (görev G3.R, 2026-11-01); inceleme yalnızca 9 haftayı kapsadı. Kalan 28 hafta için ikinci kişi incelemesi yapılmadığından bu haftalar yayımlanmadı; bu, sürecin bilinçli bir sonucudur (inceleme yoksa `published` yok). Hafta 6'da bütün kaynak bağlantıları yeniden açıldı (üçü de HTTP 200), `accessed_on` ve `content_version` 2026-11-24 yapıldı (BY6.2). Rapor PDF metni de ayrıca incelendi: [icerik/rapor-incelemesi.md](icerik/rapor-incelemesi.md). Eşik değerlerin kaynakla teyidi: [icerik/esik-teyidi.md](icerik/esik-teyidi.md).

## 5. Tıbbi sınırlar

| Özellik | Kapsamda mı | Kural |
|---|---|---|
| Genel bilgilendirme (haftalık gelişim) | Evet | Kaynaklı, kişiye özel yorum yok |
| Kullanıcının kendi kayıtları (ölçüm, randevu) | Evet | Değerler **yorumlanmaz**: "yüksek", "normal", "riskli" etiketi yok, renkli uyarı yok |
| Hatırlatmalar | Evet (sınırlı) | Yalnızca kullanıcının kendi kurduğu randevu, su ve vitamin hatırlatması; metin nötr |
| Nabız uyarısı ("yakınına haber ver", YT-S) | Evet (sınırlı, seçenek A) | Sınırı ve süreyi kullanıcı yazar; uygulama varsayılan sınır önermez; ekranda "tıbbi uyarı sistemi değildir" notu |
| Doktora soru hazırlama | Evet | Uygulama soru önermez veya önerirse genel ve kaynaklı olur |
| Tanı, risk hesabı, tedavi veya ilaç önerisi | **Hayır** | — |
| AI tabanlı sağlık danışmanlığı / soru-cevap | **Hayır** (MVP dışı) | Yanlış bilgi riski, denetim ve sorumluluk belirsiz |

**İstisna (YT-S0, 2026-11-30):** Kullanıcının kendi yazdığı sınır uygulamanın yorumu değildir; uygulama varsayılan sınır önermez. Uyarı ekranı değeri "yüksek" ya da "riskli" diye etiketlemez; yalnızca "belirlediğin sınırın üzerinde" der.

**Doğrulama ile yorum ayrımı:** Ölçüm formundaki aralık kontrolleri (ör. sistolik 50–260) yalnızca yazım hatasını yakalar. Hata mesajı tıbbi değil teknik dildedir: "Bu değer geçerli bir ölçüm aralığında değil, kontrol edin."

**Standart uyarı metinleri (son hâli).** Metinler [disclaimers.dart](../lib/features/content/domain/disclaimers.dart) içinde tek yerde tutulur ve kullanıcıya "sen" diliyle gösterilir:

| Nerede | Metin |
|---|---|
| Gebelik ilerleme kartı, başlangıç formu | "Tahmini hesaplamadır, doktorunun değerlendirmesinin yerine geçmez." |
| Ölçüm listesi ve formu | "Bu kayıtlar kişisel takip içindir. Değerlerin hakkında doktoruna danış." |
| Belirti listesi ve formu | "Belirti kaydı tanı amaçlı değildir. Şiddetli ya da endişe verici bir belirtin varsa 112'yi ara veya bir sağlık kuruluşuna başvur." |
| Hafta detay ekranı | "Metinler kaynaklardan özetlenmiştir, bir sağlık profesyoneli tarafından incelenmemiştir." ve "Son gözden geçirme: <tarih>" |
| Hafta detayı, tehlike işaretleri, profil | "Uygulamadaki bilgiler takip ve bilgilendirme amaçlıdır; doktor muayenesinin veya tıbbi önerinin yerine geçmez." |
| Kayıt ve rıza ekranları | "Bu bir öğrenci projesidir. Gerçek sağlık bilgilerini girme." |

Taslakta "doktorunuz/değerleriniz" yazılan metinler uygulamada tutarlı biçimde "sen" diline çevrildi.

## 6. Acil durum metinleri

- MVP'de acil durum özelliği (tek tuşla yardım, konum paylaşımı) **yok** ([mvp-scope.md](mvp-scope.md)). Ana sayfadaki "güvendiğin kişilere ulaşabilirsin" kartı kaldırıldı; kodda bu ifade artık yoktur.
- Uygulanan: "Ne zaman hemen yardım almalısın?" ekranı, Sağlık Bakanlığı rehberi madde 6.2'deki 13 tehlike işaretini sırasıyla listeler (rehber metni 2026-10-31'de okundu, G3.R'de incelendi) ve ana sayfadan açılır. Ekranda ve ana sayfada **112'yi arama** butonu vardır (M7.5); bu buton telefon uygulamasını açar, uygulama kendisi yardım iletmez.
- Orijinal ilke: tehlike belirtileri listesi **kaynaklı** olarak verilir ve kullanıcı **112**'ye ya da sağlık kuruluşuna yönlendirilir. Sağlık Bakanlığı rehberi tehlike işaretlerini (vajinal kanama, yüksek ateş, karın ağrısı, baş ağrısı, solunum güçlüğü vb.) listeliyor; metin bu kaynağa dayandırılmalıdır.
- Uygulama kendini acil sağlık hizmeti gibi sunmaz ve yardımın ulaşacağını ima etmez.

## 7. Kaynaklar

| Başlık | URL | Kontrol | Desteklediği karar | Sınırlama |
|---|---|---|---|---|
| T.C. Sağlık Bakanlığı, Doğum Öncesi Bakım Yönetim Rehberi (2018), WHO platformu kopyası | https://platform.who.int/docs/default-source/mca-documents/policy-documents/guideline/TUR-MN-21-01-GUIDELINE-2018-tur-Antenatal-Care-Management-Guidelines.pdf | 2026-11-24 | §1, §2 (telif ifadesi), §6 (tehlike işaretleri), izlem haftaları (ilk 14 hafta, 18–24, 24–28, 36–38) | 2018; güncel revizyon doğrulanamadı; Bakanlık sitesinde bulunamadı, WHO kopyası okundu |
| WHO: New guidelines on antenatal care for a positive pregnancy experience (2016) | https://www.who.int/news/item/07-11-2016-new-guidelines-on-antenatal-care-for-a-positive-pregnancy-experience | 2026-11-24 | §1: 8 temas önerisi | Sayfa doğrudan açılmadı, arama özetiyle doğrulandı |
| NHS: Pregnancy week by week | https://www.nhs.uk/best-start-in-life/pregnancy/week-by-week-guide-to-pregnancy/ | 2026-11-24 | §1: haftalık konu yapısı | Yeniden kullanım koşulları okunmadı; sayfada gözden geçirme tarihi görünmüyor |
| ACOG CO 700 (Iowa kopyası) | https://www.healthcare.uiowa.edu/familymedicine/fpinfo/OB/OB2017/ACOG%20redating%20gestational%20age.pdf | 2026-10-17 | TDT yöntemi | acog.org HTTP 402; arama özeti |

**Erişilemeyen kaynaklar:** hsgm.saglik.gov.tr içerik sayfaları arama sonuçlarında bulunamadı. acog.org asıl sayfası ödeme duvarı döndürdü (HTTP 402).

*Kontrol sütunu: bağlantının son açıldığı tarih (HTTP 200); ACOG satırı değişmedi (2026-10-17). Bağlantı açılması içeriğin değişmediğini kanıtlamaz; Hafta 6'da yalnızca erişilebilirlik denendi.*
