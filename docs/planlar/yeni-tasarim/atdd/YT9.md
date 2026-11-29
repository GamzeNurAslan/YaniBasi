# YT9 — Profil, gebelik bilgileri, rapor (PNG 20–25)

Kaynak: `docs/planlar/yeni-tasarim/plan.md` YT9. Veri katmanı değişmedi (yalnızca saf `maskEmail` domain fonksiyonu eklendi).

## Kabul ölçütleri
- **AC-1 Profil (20):** "Profil" başlığı; kimlik satırı (64'lük ten daire baş harf, ad, **maskeli e-posta**, "Adı düzenle" kalemi); gebelik özeti ten kart (hafta + gün, trimester, son adet tarihi, tahmini doğum; gebelik yoksa kart yok); gruplu listeler: Gebelik (Gebelik bilgileri, Doktor raporu), Gizlilik ve veri (Açık rıza "Verildi · tarih · sürüm"; "Rızamı geri al" hata renginde), Ayarlar (Acil durum kişisi → `/araclar/yakin`); "Çıkış yap" ikincil. Henüz olmayan satırlar (hatırlatıcılar, bağlı kaynaklar, kaynaklar, hakkında) eklenmedi.
- **AC-2 E-posta maskeleme:** ilk iki karakter + `•••••` + `@alan`; yerel kısım ≤ 2 ise tek karakter; `@` yoksa/başta ise yalnızca `•••••`. Tam adres profilde görünmez.
- **AC-3 Gebelik bilgileri (21):** canlı hesap kartı (mevcut "Bu tarihe göre"), tarih alanları, `DisclaimerText(Disclaimers.estimate)`; altta ayırıcı + açıklama + "Gebelik takibini sonlandır" (tehlike düğmesi) kaydırılan alanda; alt çubukta "Kaydet".
- **AC-4 Takibi sonlandır (22):** alt sayfa (ikon kutusu, başlık, açıklama, "Doğum gerçekleşti" ana, "Takibi sonlandır" ikincil, "Vazgeç" metin). Dönüş değerleri aynı: completed / ended / null.
- **AC-5 Rızayı geri al (23):** diyalog kalır; ikon kutusu; düğmeler alt alta: "Rızamı geri al" (tehlike) üstte, "Vazgeç" (ana) altta. Dönüş değeri aynı.
- **AC-6 Rapor seçenekleri (24):** "Doktoruna götür" + açıklama; dönem çipleri + tam tarih aralığı yardım metni ("18 Ekim – 17 Kasım 2026"); ölçüm türleri kartta onay kutulu; "Ek bölümler" anahtarlı; gizlilik notu çerçeveli `InfoBanner`; alt çubukta "Önizle".
- **AC-7 Önizleme (25):** kum zemin, beyaz kâğıt; ölçüm tablosu satırları; randevu satırları; alt çubukta "Paylaş". Önizleme mekanizması ve metinler aynı.

## Davranış sözleşmesi
| Durum | Sonuç |
|---|---|
| `ayse.demo@example.com` | `ay•••••@example.com` |
| `ab@test.com` / `a@test.com` | `a•••••@test.com` |
| `adres` / `@test.com` | `•••••` |
| Rıza yok | "Açık rıza henüz verilmedi.", geri alma satırı yok |
| Acil kişi yok | "Yakınını ekle" |
| Sonlandırma "Vazgeç" | `null`, hiçbir şey olmaz |

## Test eşlemesi
AC-1: `profile_view_test.dart`, `profile_screen_test.dart`, `profile_route_test.dart`, `pregnancy_flow_test.dart`; AC-2: `test/unit/profile/mask_email_test.dart`; AC-3, AC-4: `pregnancy_edit_screen_test.dart` ("YT9: sonlandırma alt sayfada"), `gorunum_galerisi_test.dart`; AC-5: `profile_screen_test.dart` (düğme sırası); AC-6: `report_options_view_test.dart` ("YT9: başlık ve dönem yardım metni"); AC-7: `report_preview_view_test.dart`, `report_preview_screen_test.dart`. Görsel: PNG 20, 24 ile 360 dp'de.

## Test güncellemeleri (tasarım gereği)
- E-posta maskeli: `find.text('ay•••••@example.com')` + tam adres `findsNothing`.
- Rıza: `find.text('Verildi · 20 Ekim 2026')`; profil satırı "Gebelik bilgileri".
- Sonlandırma düğmesi kaydırılan alanda: dokunmadan önce `ensureVisible`.
