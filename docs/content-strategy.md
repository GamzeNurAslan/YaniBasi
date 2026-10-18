# İçerik Stratejisi

- **Durum:** Accepted (2026-10-18; ekip ilk toplantıda itiraz ederse güncellenir)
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
  "content_version": "2026-11-01",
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

**Kapsam önerisi (MVP):** Önce 4–40. haftalar için kısa ve kaynaklı metinler. Her haftada en fazla 3–4 paragraf. Bütün haftalar hazır değilse önce sunumda kullanılacak haftalar `published` yapılır.

`assets/checklists/hospital_bag_tr.json`: `{ "list_key": "hospital_bag", "items": [{ "key": "kimlik_karti", "title": "…", "group": "anne" }] }`. `key` değerleri asla yeniden kullanılmaz ([data-model.md §5.6](data-model.md#56-checklist_progress)).

## 4. Gözden geçirme süreci

1. İçerik sorumlusu metni yazar ve `status: "draft"` ile PR açar.
2. **İkinci bir ekip üyesi**, kaynak bağlantısını açarak metnin kaynakla çeliştiği bir nokta olup olmadığını kontrol eder ve `reviewed_by`/`reviewed_on` alanlarını doldurur.
3. **Karar (Q14):** Ekipte sağlık uzmanı yok; gözden geçirici **Gülbahar**dır ve her metni kaynağıyla cümle cümle karşılaştırır. AI taslak yazabilir, ama bu karşılaştırma yapılmadan `published` yapılmaz. Uzman incelemesi olmadığı için uygulamadaki not bunu dürüstçe belirtir: "Metinler kaynaklardan özetlenmiştir; bir sağlık profesyoneli tarafından incelenmemiştir."
4. `status: "published"` olarak birleştirilir.

## 5. Tıbbi sınırlar

| Özellik | Kapsamda mı | Kural |
|---|---|---|
| Genel bilgilendirme (haftalık gelişim) | Evet | Kaynaklı, kişiye özel yorum yok |
| Kullanıcının kendi kayıtları (ölçüm, randevu) | Evet | Değerler **yorumlanmaz**: "yüksek", "normal", "riskli" etiketi yok, renkli uyarı yok |
| Hatırlatmalar | Evet (sınırlı) | Yalnızca kullanıcının kendi kurduğu randevu hatırlatması |
| Doktora soru hazırlama | Evet | Uygulama soru önermez veya önerirse genel ve kaynaklı olur |
| Tanı, risk hesabı, tedavi veya ilaç önerisi | **Hayır** | — |
| AI tabanlı sağlık danışmanlığı / soru-cevap | **Hayır** (MVP dışı) | Yanlış bilgi riski, denetim ve sorumluluk belirsiz |

**Doğrulama ile yorum ayrımı:** Ölçüm formundaki aralık kontrolleri (ör. sistolik 50–260) yalnızca yazım hatasını yakalar. Hata mesajı tıbbi değil teknik dildedir: "Bu değer geçerli bir ölçüm aralığında değil, kontrol edin."

**Standart uyarı metinleri** (taslak, içerik sorumlusunca son hâli verilecek):

- Ana sayfa hafta kartı: "Tahmini hesaplamadır, doktorunuzun değerlendirmesinin yerine geçmez."
- Ölçüm ekranı: "Bu kayıtlar kişisel takip içindir. Değerleriniz hakkında doktorunuza danışın."
- README'deki mevcut not korunur: *"…doktor muayenesinin veya tıbbi önerinin yerine geçmez."*

## 6. Acil durum metinleri

- MVP'de acil durum özelliği (tek tuşla yardım, konum paylaşımı) **yok** ([mvp-scope.md](mvp-scope.md)). Mevcut ana sayfadaki *"Acil bir durumda güvendiğin kişilere kolayca ulaşabilirsin."* kartı, bu özellik olmadığı için kaldırılmalı ya da değiştirilmelidir. Aksi hâlde var olmayan bir güvenlik özelliği vaat edilmiş olur.
- Eklenecek tek metin şudur: tehlike belirtileri listesi **kaynaklı** olarak verilir ve kullanıcı **112**'ye ya da sağlık kuruluşuna yönlendirilir. Sağlık Bakanlığı rehberi tehlike işaretlerini (vajinal kanama, yüksek ateş, karın ağrısı, baş ağrısı, solunum güçlüğü vb.) listeliyor; metin bu kaynağa dayandırılmalıdır.
- Uygulama kendini acil sağlık hizmeti gibi sunmaz ve yardımın ulaşacağını ima etmez.

## 7. Kaynaklar

| Başlık | URL | Kontrol | Desteklediği karar | Sınırlama |
|---|---|---|---|---|
| T.C. Sağlık Bakanlığı, Doğum Öncesi Bakım Yönetim Rehberi (2018), WHO platformu kopyası | https://platform.who.int/docs/default-source/mca-documents/policy-documents/guideline/TUR-MN-21-01-GUIDELINE-2018-tur-Antenatal-Care-Management-Guidelines.pdf | 2026-10-17 | §1, §2 (telif ifadesi), §6 (tehlike işaretleri), izlem haftaları (ilk 14 hafta, 18–24, 24–28, 36–38) | 2018; güncel revizyon doğrulanamadı; Bakanlık sitesinde bulunamadı, WHO kopyası okundu |
| WHO: New guidelines on antenatal care for a positive pregnancy experience (2016) | https://www.who.int/news/item/07-11-2016-new-guidelines-on-antenatal-care-for-a-positive-pregnancy-experience | 2026-10-17 | §1: 8 temas önerisi | Sayfa doğrudan açılmadı, arama özetiyle doğrulandı |
| NHS: Pregnancy week by week | https://www.nhs.uk/pregnancy/week-by-week/ | 2026-10-17 | §1: haftalık konu yapısı | Yeniden kullanım koşulları okunmadı; sayfada gözden geçirme tarihi görünmüyor |
| ACOG CO 700 (Iowa kopyası) | https://www.healthcare.uiowa.edu/familymedicine/fpinfo/OB/OB2017/ACOG%20redating%20gestational%20age.pdf | 2026-10-17 | TDT yöntemi | acog.org HTTP 402; arama özeti |

**Erişilemeyen kaynaklar:** hsgm.saglik.gov.tr içerik sayfaları arama sonuçlarında bulunamadı. acog.org asıl sayfası ödeme duvarı döndürdü (HTTP 402).
