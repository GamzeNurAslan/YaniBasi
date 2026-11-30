// Yanıbaşı final sunumunu düzenlenebilir PPTX olarak üretir (16:9, 13,33" x 7,5").
// Kullanım: node pptx-uret.js  → ../Yanibasi-Final-Sunumu.pptx
// Konuşmacı notları slides/*.html içindeki <aside> metinlerinden alınır (HTML ile aynı metin).
// Koordinatlar HTML sunumdaki 1920x1080 pikseldir; 1 px = 1/144 inç, 1 px yazı = 0,5 pt.
const fs = require("fs");
const path = require("path");
const pptxgen = require("pptxgenjs");

const ORDER = [
  "cover", "ekip-isler", "rakamlar", "randevu", "hatirlatma", "rapor-akis",
  "araclar-takip", "araclar-gunluk", "saglik-aktarma", "arayuz", "guvenlik",
  "uctan-uca", "yol-haritasi", "kapanis",
];
const OUT = path.join(__dirname, "..", "Yanibasi-Final-Sunumu.pptx");

// Sayılar (2026-11-30, main 1cbd177): gh pr list --state merged → 216; flutter test → 1024; supabase test db → 245 (supabase/ #211'den beri değişmedi)
const N = {
  pr: process.env.PR || "216",
  test: process.env.TESTS || "1024",
  guvenlik: "245",
};

const HEAD = "Cambria"; // Fraunces yerine her bilgisayarda bulunan serif
const BODY = "Calibri"; // DM Sans yerine her bilgisayarda bulunan sans
const K = {
  white: "FFFDF9", beige: "EDE5DA", soft: "F6F1EA", ink: "1F3A40", text: "4A5452",
  muted: "5E6864", petrol: "407C87", petrolD: "2F6670", peach: "FCD8CC", aqua: "D4EFF3",
  sea: "A5DBDD", butter: "FBEBC0", line: "E3DACD", screen: "FFFEFB", pale: "D3E6E9",
};
const THEME = {
  name: "Yanibasi",
  headFontFace: HEAD,
  bodyFontFace: BODY,
  colors: {
    dk1: K.ink, lt1: K.white, dk2: K.text, lt2: K.beige,
    accent1: K.petrol, accent2: K.peach, accent3: K.sea, accent4: K.butter,
    accent5: K.aqua, accent6: K.petrolD, hlink: K.petrolD, folHlink: K.muted,
  },
};

const P = (px) => px / 144;
const pt = (px) => px / 2;

function notesOf(id) {
  const html = fs.readFileSync(path.join(__dirname, "slides", id + ".html"), "utf8");
  const m = html.match(/<aside>([\s\S]*?)<\/aside>/);
  return m ? m[1].replace(/<[^>]+>/g, "").trim() : "";
}

const pres = new pptxgen();
pres.layout = "LAYOUT_WIDE";
pres.theme = { headFontFace: HEAD, bodyFontFace: BODY };
pres.title = "Yanıbaşı — Final Sunumu";
pres.author = "Yanıbaşı ekibi";
const C = pres.SchemeColor;

for (const [name, bg] of [["ACIK", K.white], ["BEJ", K.beige], ["KOYU", K.ink]]) {
  pres.defineSlideMaster({ title: name, background: { color: bg }, objects: [] });
}

// ---- yardımcılar ----
function T(s, text, x, y, w, h, o = {}) {
  s.addText(text, {
    x: P(x), y: P(y), w: P(w), h: P(h), margin: 0, isTextBox: true,
    fontFace: o.head ? HEAD : BODY, fontSize: o.size || 14, bold: !!o.bold,
    color: o.color || K.text, align: o.align || "left", valign: o.valign || "top",
    charSpacing: o.spacing, lineSpacingMultiple: o.line, fit: "none",
    objectName: o.name,
  });
}
function R(s, x, y, w, h, fill, r = 0, o = {}) {
  s.addShape(r ? pres.ShapeType.roundRect : pres.ShapeType.rect, {
    x: P(x), y: P(y), w: P(w), h: P(h), rectRadius: r ? Math.min(P(r), P(Math.min(w, h)) / 2) : undefined,
    fill: fill ? { color: fill } : { type: "none" },
    line: o.line ? { color: o.line, width: o.lw || 1.5 } : { type: "none" },
    objectName: o.name,
  });
}
function O(s, x, y, w, h, fill) {
  s.addShape(pres.ShapeType.ellipse, { x: P(x), y: P(y), w: P(w), h: P(h), fill: { color: fill }, line: { type: "none" } });
}
function frame(id, master, eyebrow, title, o = {}) {
  const s = pres.addSlide({ masterName: master });
  const dark = master === "KOYU";
  if (eyebrow) T(s, eyebrow, o.x || 128, 128, 1100, 40, { size: 12, bold: true, spacing: 2, color: dark ? K.sea : K.petrolD, name: "Üst başlık" });
  if (title) T(s, title, o.x || 128, 176, o.w || 1664, o.h || 200, { size: 36, bold: true, head: true, color: dark ? K.white : K.ink, name: "Başlık" });
  s.addNotes(notesOf(id));
  return s;
}
function foot(s, text, dark) {
  T(s, text, 128, 1010, 1664, 36, { size: 12, color: dark ? K.pale : K.muted, name: "Alt bilgi" });
}
const wrapLines = (str, per) => Math.max(1, Math.ceil(str.length / per));

// Telefon çizimi. items: [{k:'h'|'s'|'label'|'btn'|'big'|'card'|'item', ...}]
function phone(s, x, y, items) {
  R(s, x, y, 420, 780, K.ink, 60, { name: "Telefon" });
  R(s, x + 14, y + 14, 392, 752, K.screen, 48);
  R(s, x + 150, y + 26, 120, 26, K.ink, 13);
  let cy = y + 70;
  const cx = x + 38, cw = 344;
  const line = (k, t, xx, ww) => {
    const f = { h: [36, K.ink, true, 0.12], s: [24, K.text, false, 0], label: [22, K.petrolD, true, 0], t: [26, K.ink, true, 0] }[k];
    return f;
  };
  for (const it of items) {
    if (it.k === "h") {
      const n = wrapLines(it.t, 18);
      T(s, it.t, cx, cy, cw, n * 46, { size: 18, bold: true, head: true, color: K.ink });
      cy += n * 46 + 14;
    } else if (it.k === "big") {
      T(s, it.t, cx, cy, cw, 90, { size: 36, bold: true, head: true, color: K.ink });
      cy += 96;
    } else if (it.k === "s") {
      const n = wrapLines(it.t, 26);
      T(s, it.t, cx, cy, cw, n * 32, { size: 12, color: K.text });
      cy += n * 32 + 12;
    } else if (it.k === "label") {
      T(s, it.t, cx, cy, cw, 30, { size: 11, bold: true, spacing: 1, color: K.petrolD });
      cy += 36;
    } else if (it.k === "btn") {
      R(s, cx, cy, cw, 58, K.petrol, 18);
      T(s, it.t, cx, cy, cw, 58, { size: 12, bold: true, color: K.white, align: "center", valign: "middle" });
      cy += 72;
    } else if (it.k === "card") {
      const rows = it.rows;
      let h = 36;
      for (const r of rows) h += (r.k === "label" ? 32 : r.k === "big" ? 92 : wrapLines(r.t, r.k === "t" ? 20 : 24) * 32) + 6;
      R(s, cx, cy, cw, h, it.fill || K.soft, 24);
      let yy = cy + 18;
      for (const r of rows) {
        if (r.k === "label") { T(s, r.t, cx + 20, yy, cw - 40, 30, { size: 11, bold: true, spacing: 1, color: K.petrolD }); yy += 32 + 6; }
        else if (r.k === "big") { T(s, r.t, cx + 20, yy, cw - 40, 90, { size: 36, bold: true, head: true, color: K.ink }); yy += 92 + 6; }
        else {
          const n = wrapLines(r.t, r.k === "t" ? 20 : 24);
          T(s, r.t, cx + 20, yy, cw - 40, n * 32, { size: 12, bold: r.k === "t", color: r.k === "t" ? K.ink : K.text });
          yy += n * 32 + 6;
        }
      }
      cy += h + 14;
    } else if (it.k === "item") {
      R(s, cx, cy, 32, 32, it.on ? K.petrol : null, 9, { line: it.on ? K.petrol : "A9A496", lw: 2 });
      if (it.on) T(s, "✓", cx, cy, 32, 32, { size: 11, bold: true, color: K.white, align: "center", valign: "middle" });
      const n = wrapLines(it.t, 22);
      T(s, it.t, cx + 46, cy, cw - 46, n * 32, { size: 12, color: K.text });
      cy += Math.max(n * 32, 32) + 14;
    }
  }
}
function pill(s, text, x, y, w, fill, color, size = 12) {
  R(s, x, y, w, 52, fill, 26);
  T(s, text, x, y, w, 52, { size, bold: true, color, align: "center", valign: "middle" });
}
function pointRow(s, x, y, w, icon, title, sub) {
  R(s, x, y, 64, 64, K.aqua, 20);
  T(s, icon, x, y, 64, 64, { size: 16, bold: true, color: K.petrolD, align: "center", valign: "middle" });
  T(s, title, x + 88, y - 2, w - 88, 44, { size: 16, bold: true, color: K.ink });
  T(s, sub, x + 88, y + 40, w - 88, 90, { size: 14, color: K.text });
}
function stepRow(s, x, y, w, n, title, sub) {
  O(s, x, y, 64, 64, K.petrol);
  T(s, String(n), x, y, 64, 64, { size: 16, bold: true, head: true, color: K.white, align: "center", valign: "middle" });
  T(s, title, x + 88, y - 2, w - 88, 44, { size: 16, bold: true, color: K.ink });
  T(s, sub, x + 88, y + 40, w - 88, 90, { size: 14, color: K.text });
}

// ============ 1 KAPAK ============
{
  const s = pres.addSlide({ masterName: "BEJ" });
  O(s, 1032, 150, 760, 760, K.peach);
  O(s, 980, 720, 200, 200, K.sea);
  T(s, "FİNAL SUNUMU · 7 HAFTA · 4 KİŞİ", 128, 214, 860, 40, { size: 12, bold: true, spacing: 2, color: K.petrolD });
  T(s, "Yanıbaşı", 128, 270, 860, 220, { size: 90, bold: true, head: true, color: K.ink, name: "Başlık" });
  T(s, "Gebelik yolculuğunda,\nher hafta yanı başında.", 128, 500, 860, 130, { size: 24, head: true, color: K.ink });
  pill(s, "Flutter", 128, 670, 190, K.white, K.ink);
  pill(s, "Supabase", 334, 670, 210, K.white, K.ink);
  pill(s, "Android", 560, 670, 190, K.white, K.ink);
  T(s, "Gamze Nur Aslan · Büşra Tıraş · Büşra Yaşar · Meyrem Şenge", 128, 770, 880, 80, { size: 14, color: K.muted });
  phone(s, 1202, 150, [
    { k: "s", t: "Merhaba, Ayşe" },
    { k: "h", t: "Bugün 24. haftandasın" },
    { k: "card", fill: K.peach, rows: [{ k: "t", t: "24. hafta · 2. trimester" }, { k: "s", t: "Doğuma 112 gün" }] },
    { k: "card", rows: [{ k: "label", t: "YAKLAŞAN RANDEVUN" }, { k: "t", t: "24. hafta kontrolü" }, { k: "s", t: "7 gün sonra · 14:00" }] },
    { k: "card", rows: [{ k: "label", t: "HASTANE ÇANTASI" }, { k: "s", t: "5 öğe hazır" }] },
  ]);
  s.addNotes(notesOf("cover"));
}

// ============ 2 EKİP ============
{
  const s = frame("ekip-isler", "BEJ", "4. – 7. HAFTA · SON SUNUMDAN BU YANA", "Dört haftada kim ne yaptı?");
  const team = [
    ["GA", "Gamze Nur Aslan", "Teknik koordinasyon", "11", K.peach, ["Doktor raporunun içeriği", "Uygulamanın baştan sona denenmesi", "Telefonda deneme ve APK", "Demo senaryosu, v1.0.0 kaydı"]],
    ["BT", "Büşra Tıraş", "Veri ve kayıt işlemleri", "34", K.sea, ["Randevu ve hastane çantası kayıtları", "Kurulum rehberi, son kontroller", "Bağlantı yokken ekranların düzgün açılması", "Health Connect: dört ölçüm türü, rıza ve gizlilik", "Yeni tasarıma geçiş, Yakınına haber ver"]],
    ["BY", "Büşra Yaşar", "Gebelik, sağlık, içerik", "18", K.beige, ["Randevu ekranları, hastane çantası", "Tehlike işaretleri, rapor metinleri", "Kullanıcı rehberi, kaynaklar belgesi", "Uygulama ikonu, sunum görselleri"]],
    ["MŞ", "Meyrem Şenge", "Güvenlik, proje yönetimi", "25", K.aqua, ["Verilerin yalnızca sahibine açık olması", "Hatırlatmalar ve PDF rapor", "Renkli arayüz ve yeni tasarımın temeli, 112 butonu", "Araçlar: kasılma, tekme, nefes ve diğerleri"]],
  ];
  team.forEach((t, i) => {
    const x = 128 + i * 422, y = 330, w = 398, h = 640, me = i === 1; // sunan ve son hafta ekip yönetimi: Büşra Tıraş
    R(s, x, y, w, h, me ? K.petrol : K.soft, 32);
    O(s, x + 30, y + 30, 72, 72, t[4]);
    T(s, t[0], x + 30, y + 30, 72, 72, { size: 14, bold: true, head: true, color: K.ink, align: "center", valign: "middle" });
    T(s, t[1], x + 118, y + 30, w - 140, 40, { size: 16, bold: true, head: true, color: me ? K.white : K.ink });
    T(s, t[2], x + 118, y + 72, w - 140, 40, { size: 12, bold: true, color: me ? K.aqua : K.petrolD });
    T(s, t[3], x + 30, y + 130, 150, 100, { size: 48, bold: true, head: true, color: me ? K.white : K.petrol });
    T(s, "tamamlanan iş", x + 170, y + 168, 200, 40, { size: 12, color: me ? K.white : K.text });
    s.addText(t[5].map((b, j) => ({ text: b, options: { bullet: true, breakLine: j < t[5].length - 1, paraSpaceAfter: 6 } })), {
      x: P(x + 30), y: P(y + 250), w: P(w - 60), h: P(360), margin: 0, isTextBox: true,
      fontFace: BODY, fontSize: 12, color: me ? K.white : K.text, valign: "top", objectName: "Maddeler",
    });
  });
  foot(s, "Toplam 88 iş. Haftalık kontrol işleri sayılmadı.");
}

// ============ 3 RAKAMLAR ============
{
  const s = frame("rakamlar", "KOYU", "7 HAFTANIN SONUNDA", "Rakamlarla Yanıbaşı");
  const st = [[N.pr, "birleştirilen geliştirme adımı"], [N.test, "otomatik test, hepsi geçiyor"], [N.guvenlik, "güvenlik testi, hepsi geçiyor"], ["7", "veri türü, her biri yalnızca sahibine açık"]];
  st.forEach((a, i) => {
    const x = 128 + i * 424;
    R(s, x, 470, 384, 4, K.sea);
    T(s, a[0], x, 510, 384, 170, { size: 72, bold: true, head: true, color: K.white });
    T(s, a[1], x, 700, 360, 120, { size: 14, color: K.pale });
  });
  foot(s, "30 Kasım 2026 itibarıyla", true);
}

// ============ 4 RANDEVU ============
{
  const s = frame("randevu", "ACIK", "HAFTA 4 · RANDEVULAR", "Randevuya\nhazırlıklı git.", { w: 900 });
  pointRow(s, 128, 470, 900, "◷", "Randevu kaydı", "Tarih, saat, doktor, yer ve not. Planlı ve tamamlanan randevular ayrı izlenir.");
  pointRow(s, 128, 650, 900, "?", "Sorulacaklar listesi", "Aklına geleni önceden yaz, muayenede sorduklarını işaretle.");
  pointRow(s, 128, 830, 900, "✎", "Randevu sonrası not", "Doktorun cevabını sorunun altına kaydet; bir sonraki randevuda hazır.");
  phone(s, 1202, 150, [
    { k: "h", t: "24. hafta kontrolü" },
    { k: "card", rows: [{ k: "s", t: "Dr. Deniz Örnek" }, { k: "s", t: "Örnek Hastanesi, 2. kat" }, { k: "s", t: "Planlı · 1 gün önce hatırlat" }] },
    { k: "label", t: "SORULARIM" },
    { k: "item", t: "Şeker yükleme testine aç mı gitmeliyim?" },
    { k: "item", t: "Demir takviyesine devam etmeli miyim?" },
    { k: "item", on: true, t: "Bebeğin gelişimi haftasına uygun mu?" },
    { k: "btn", t: "Soru ekle" },
  ]);
  foot(s, "Hafta 4 · Randevular");
}

// ============ 5 HATIRLATMA ============
{
  const s = frame("hatirlatma", "BEJ", "HAFTA 4 · HATIRLATMALAR", "Hatırlatır,\nama sırrını vermez.", { w: 900 });
  T(s, "Randevudan önce yerel bildirim gelir. Kilit ekranında yalnızca saat görünür.", 128, 410, 900, 100, { size: 16, color: K.text });
  T(s, "NE ZAMAN HATIRLATSIN?", 128, 540, 800, 30, { size: 12, bold: true, spacing: 2, color: K.petrolD });
  [["Yok", 128, 100, 0], ["1 saat önce", 244, 190, 0], ["1 gün önce", 450, 180, 1], ["2 gün önce", 646, 190, 0]].forEach(([t, x, w, on]) =>
    pill(s, t, x, 590, w, on ? K.petrol : K.white, on ? K.white : K.ink));
  ["Çıkış yapınca bütün bildirimler iptal edilir", "İzin verilmezse uygulama çalışmaya devam eder", "Kesin alarm izni istenmez"].forEach((t, i) => {
    const y = 700 + i * 80;
    O(s, 128, y, 40, 40, K.petrol);
    T(s, "✓", 128, y, 40, 40, { size: 12, bold: true, color: K.white, align: "center", valign: "middle" });
    T(s, t, 188, y, 800, 44, { size: 14, color: K.ink, valign: "middle" });
  });
  R(s, 1152, 150, 640, 780, K.ink, 56, { name: "Kilit ekranı" });
  T(s, "KİLİT EKRANI", 1152, 200, 640, 30, { size: 12, color: K.pale, align: "center", spacing: 2 });
  T(s, "13:58", 1152, 240, 640, 130, { size: 64, bold: true, head: true, color: K.white, align: "center" });
  R(s, 1196, 410, 552, 170, K.white, 28);
  R(s, 1224, 436, 44, 44, K.petrol, 12);
  T(s, "YANIBAŞI · ŞİMDİ", 1284, 436, 440, 44, { size: 12, bold: true, color: K.petrolD, valign: "middle" });
  T(s, "Yaklaşan randevun var: 14:00", 1224, 496, 500, 70, { size: 16, bold: true, color: K.ink });
  T(s, "🔒", 1196, 640, 50, 50, { size: 16, color: K.sea });
  T(s, "Doktor adı, hastane, not ve randevu başlığı bildirimde hiçbir zaman görünmez.", 1260, 640, 490, 200, { size: 14, color: K.pale });
  foot(s, "Hafta 4 · Bildirim gizliliği");
}

// ============ 6 RAPOR ============
{
  const s = frame("rapor-akis", "BEJ", "HAFTA 5 · DOKTOR RAPORU", "Doktora,\nkendi verinle git.", { w: 900 });
  stepRow(s, 128, 470, 960, 1, "Aralığı seç", "Son 30 gün, gebelik başından beri ya da istediğin tarihler.");
  stepRow(s, 128, 620, 960, 2, "İçeriği seç", "Kilo, tansiyon, nabız, kan şekeri; randevular, sorular ve notlar.");
  stepRow(s, 128, 770, 960, 3, "Önizle", "Göndermeden önce neyi paylaşacağını ekranda görürsün.");
  stepRow(s, 128, 890, 960, 4, "Paylaşımı sen başlat", "Kısa bir bilgilendirmeden sonra Android paylaşım penceresi açılır.");
  R(s, 1192, 130, 600, 820, K.screen, 20, { name: "Rapor sayfası" });
  const px = 1232;
  T(s, "Yanıbaşı kişisel kayıt özeti", px, 170, 520, 90, { size: 17, bold: true, head: true, color: K.ink });
  T(s, "Gebelik: 24 hafta 0 gün\nAralık: son 30 gün", px, 270, 520, 80, { size: 12, color: K.text });
  T(s, "Ölçümler", px, 370, 520, 36, { size: 13, bold: true, color: K.petrolD });
  [["Kilo", "66,5 kg"], ["Tansiyon", "110/70 mmHg"], ["Nabız", "80 atım/dk"]].forEach(([a, b], i) => {
    T(s, a, px, 420 + i * 50, 250, 40, { size: 12, color: K.text });
    T(s, b, px + 250, 420 + i * 50, 270, 40, { size: 12, color: K.text, align: "right" });
  });
  T(s, "Randevular", px, 590, 520, 36, { size: 13, bold: true, color: K.petrolD });
  T(s, "24. hafta kontrolü · Dr. Deniz Örnek\nSoru: Şeker yükleme testine aç mı gitmeliyim?", px, 636, 520, 130, { size: 12, color: K.text });
  T(s, "Bu rapor kişisel kayıtlardan oluşturulmuştur, tıbbi değerlendirme içermez.", px, 810, 520, 100, { size: 11, color: K.muted });
  foot(s, "Hafta 5 · Doktor raporu");
}

// ============ 7 ARAÇLAR 1 ============
{
  const s = frame("araclar-takip", "ACIK", "HAFTA 7 · ARAÇLAR", "Günlük hayatta\nyanında olan araçlar.", { w: 900 });
  pointRow(s, 128, 470, 900, "◷", "Kasılma zamanlayıcı", "Başlat, durdur. Süre, aralık ve ortalama görünür; geçmiş telefonda kalır.");
  pointRow(s, 128, 650, 900, "◉", "Bebek tekme sayacı", "Her tekmede dokun. Yanlış dokunuşu geri al; bugünkü sayı ertesi gün sıfırlanır.");
  pointRow(s, 128, 830, 900, "○", "Nefes egzersizi", "Büyüyüp küçülen daireyle 4-4-6 ritmi.");
  phone(s, 1202, 150, [
    { k: "h", t: "Kasılma zamanlayıcı" },
    { k: "card", fill: K.peach, rows: [{ k: "label", t: "SÜRÜYOR" }, { k: "big", t: "00:42" }, { k: "s", t: "Önceki kasılmadan bu yana 6 dk" }] },
    { k: "btn", t: "Bitir" },
    { k: "label", t: "GEÇMİŞ" },
    { k: "card", rows: [{ k: "s", t: "Kasılma 3 · 00:51" }] },
    { k: "card", rows: [{ k: "s", t: "Kasılma 2 · 00:46" }] },
  ]);
  foot(s, "Hiçbir değer yorumlanmaz; her araçta “doktoruna danış, acil durumda 112” notu vardır.");
}

// ============ 8 ARAÇLAR 2 ============
{
  const s = frame("araclar-gunluk", "BEJ", "HAFTA 7 · ARAÇLAR", "Beş araç daha, hepsi telefonda.");
  const cards = [
    ["Yakınımı ara", "Yakın kişini bir kez kaydet. Ana sayfadan tek dokunuşla arama ekranı açılır; aramayı sen başlatırsın."],
    ["Doğum planım", "Beş kısa soru ve serbest not. Tercihlerini önceden yaz, doğuma hazır git."],
    ["Su takibi", "Günlük sayaç ve kendi koyduğun hedef."],
    ["Günlük rutin", "Vitamin, yürüyüş gibi kendi maddelerini yaz, her gün işaretle."],
    ["Bebek isimleri", "Beğendiklerini favorilere ekle, listeni sakla."],
    ["Cihazda kalır", "Bu araçların verisi sunucuya gönderilmez, yalnızca kendi telefonunda durur."],
  ];
  cards.forEach((c, i) => {
    const x = 128 + (i % 3) * 560, y = 360 + Math.floor(i / 3) * 320, hi = i === 5;
    R(s, x, y, 544, 296, hi ? K.petrol : K.white, 32);
    T(s, c[0], x + 36, y + 34, 472, 60, { size: 20, bold: true, head: true, color: hi ? K.white : K.ink });
    T(s, c[1], x + 36, y + 110, 472, 170, { size: 14, color: hi ? K.white : K.text });
  });
}

// ============ 9 HEALTH CONNECT ============
{
  const s = frame("saglik-aktarma", "ACIK", "HAFTA 7 · HEALTH CONNECT", "Ölçümlerini telefondan\nkendin aktar.", { w: 900 });
  stepRow(s, 128, 470, 960, 1, "Takip’te “Health Connect’ten aktar”a dokun", "Android’in ortak sağlık verisi katmanı Health Connect kullanılır; uygulama yalnızca okur.");
  stepRow(s, 128, 650, 960, 2, "İzin ver, kayıtları oku", "Son 30 gündeki kilo, tansiyon, kan şekeri ve nabız kayıtların listelenir.");
  stepRow(s, 128, 800, 960, 3, "Eklemek istediklerini seç", "Sen onaylamadan hiçbir kayıt eklenmez; aynı kayıt ikinci kez eklenmez.");
  phone(s, 1202, 150, [
    { k: "h", t: "Health Connect’ten aktar" },
    { k: "s", t: "Kilo · Tansiyon · Kan şekeri · Nabız" },
    { k: "card", fill: K.aqua, rows: [{ k: "s", t: "✓  Kilo · 66,5 kg" }] },
    { k: "card", fill: K.aqua, rows: [{ k: "s", t: "✓  Tansiyon · 112/72 mmHg" }] },
    { k: "card", rows: [{ k: "s", t: "○  Kan şekeri · 88 mg/dl" }] },
    { k: "btn", t: "Seçilenleri ekle (2)" },
    { k: "s", t: "Saatin sürekli nabız takibi aktarılmaz." },
  ]);
  foot(s, "Telefonda kilo baştan sona denendi; ekrandaki değerler sahte örnektir.");
}

// ============ 10 ARAYÜZ ============
{
  // Yeni tasarım v1.3 (Meyrem başlattı, YT ile tamamlandı): çam, ten, gök, kil.
  const Y = { cam: "2F5D50", ten: "F5E4DA", gok: "E0EBEF", kil: "A85C24" };
  const s = frame("arayuz", "BEJ", "HAFTA 7 · YENİ TASARIM", "Sakin, sıcak,\nyumuşak.", { w: 900 });
  T(s, "Meyrem'in başlattığı yeni tasarım: çam yeşili ana renk, Fraunces başlıklar, yumuşak kartlar. Gebelik kartı ten, randevu gök rengi; kil yalnızca \"bugün\"ü gösterir.", 128, 440, 940, 140, { size: 16, color: K.text });
  [["Çam yeşili", Y.cam, 128, 210, K.white], ["Ten", Y.ten, 354, 110, K.ink], ["Gök", Y.gok, 480, 110, K.ink], ["Kil · bugün", Y.kil, 606, 210, K.white]].forEach(([t, f, x, w, c]) => pill(s, t, x, 610, w, f, c));
  ["Giriş, ana sayfa, takip, randevular, araçlar, profil: hepsi yenilendi", "Sağlık değerleri renklendirilmez, yorumlanmaz"].forEach((t, i) => {
    const y = 730 + i * 100;
    O(s, 128, y, 40, 40, K.petrol);
    T(s, "✓", 128, y, 40, 40, { size: 12, bold: true, color: K.white, align: "center", valign: "middle" });
    T(s, t, 188, y - 4, 880, 90, { size: 14, color: K.ink });
  });
  // Telefon çerçevesi + uygulamanın gerçek ana sayfası (412×790 dp, test ortamında çizildi).
  R(s, 1202, 150, 420, 780, K.ink, 60, { name: "Telefon" });
  s.addImage({ path: path.join(__dirname, "gorsel", "ana-sayfa.png"), x: P(1216), y: P(164), w: P(392), h: P(752), rounding: false, altText: "Yanıbaşı ana sayfası, yeni tasarım" });
  foot(s, "Hafta 7 · Uygulamanın gerçek ana sayfası");
}

// ============ 11 GÜVENLİK ============
{
  const s = frame("guvenlik", "KOYU", "HAFTA 6 · GÜVENLİK MATRİSİ", "Başkasının verisine giden yol kapalı.");
  const svg = fs.readFileSync(path.join(__dirname, "slides", "guvenlik.html"), "utf8");
  const rows = [...svg.matchAll(/<g transform="translate\(0,(\d+)\)">([\s\S]*?)<\/g>/g)];
  const mx = 128 + 254, my = 480;
  for (let c = 0; c < 15; c++) T(s, "R" + (c + 1), mx + c * 68, my - 40, 60, 30, { size: 11, bold: true, color: K.sea, align: "center" });
  ["Profil", "Gebelik", "Ölçüm", "Belirti", "Randevu", "Randevu sorusu", "Hazırlık listesi"].forEach((n, r) =>
    T(s, n, 128, my + r * 68, 238, 60, { size: 12, color: K.pale, align: "right", valign: "middle" }));
  rows.forEach((row, r) => {
    for (const u of row[2].matchAll(/<use href="#(o|n)" x="(\d+)"\/>/g)) {
      const x = mx + +u[2], y = my + r * 68;
      if (u[1] === "o") {
        R(s, x, y, 60, 60, K.sea, 14);
        T(s, "✓", x, y, 60, 60, { size: 14, bold: true, color: K.ink, align: "center", valign: "middle" });
      } else R(s, x + 1, y + 1, 58, 58, null, 13, { line: "3F5E64", lw: 1.5 });
    }
  });
  T(s, "Her sütun bir deneme: başkasının kaydını okumak, değiştirmek, silmek… Dolu kare: deneme engelleniyor, testi var. Boş kare: o veri türünde geçerli değil.", 128, 988, 1300, 60, { size: 12, color: K.pale });
  [[N.guvenlik, "güvenlik testi, hepsi geçti"], ["67/67", "denemenin hepsi engelleniyor"], ["0", "açık kritik bulgu"]].forEach((a, i) => {
    const y = 360 + i * 200;
    R(s, 1500, y, 292, 4, K.sea);
    T(s, a[0], 1500, y + 20, 292, 90, { size: 40, bold: true, head: true, color: K.white });
    T(s, a[1], 1500, y + 116, 292, 60, { size: 12, color: K.pale });
  });
}

// ============ 12 UÇTAN UCA ============
{
  const s = frame("uctan-uca", "BEJ", "HAFTA 6 · ENTEGRASYON", "Baştan sona tek akış.\nSekiz adım, sekizi de geçti.");
  const e = ["Kayıt olur ve giriş yapar", "Gebelik bilgisini kaydeder", "Ana sayfada hafta ve tahmini doğum tarihi", "Kilo ve tansiyon ölçümü ekler", "Randevu ve iki soru ekler", "Uygulama yeniden açılır, veriler yerinde", "Çıkış yapar, bildirimler iptal edilir", "İkinci kullanıcı ilkinin hiçbir verisini göremez"];
  e.forEach((t, i) => {
    const x = 128 + (i % 4) * 422, y = 480 + Math.floor(i / 4) * 250, hi = i === 7;
    R(s, x, y, 398, 226, hi ? K.petrol : K.soft, 28);
    pill(s, `${i + 1}. adım`, x + 28, y + 26, 150, hi ? K.white : K.sea, K.ink);
    T(s, t, x + 28, y + 100, 342, 110, { size: 14, bold: true, color: hi ? K.white : K.ink });
  });
  foot(s, "Hafta 6 · Baştan sona deneme");
}

// ============ 13 SIRADA NE VAR ============
{
  const s = frame("yol-haritasi", "BEJ", "SIRADA NE VAR?", "Yanıbaşı büyümeye hazır.");
  const r = [
    ["YENİ EKLENDİ", "112 ve yakınını ara", "Tek dokunuşla telefonun arama ekranı 112 ya da kayıtlı yakının numarasıyla açılır. Aramayı kullanıcı başlatır.", 1],
    ["YENİ EKLENDİ", "Yakınına haber ver", "Nabzın, seçtiğin süre boyunca senin belirlediğin sınırın üstünde kalırsa 60 saniyelik bir uyarı çıkıyor. İptal etmezsen SMS uygulaması yakınına hazır bir mesajla açılıyor; mesajı sen gönderiyorsun. Uygulama yalnızca açıkken kontrol ediyor; mesajda nabız değeri ve konum yok. Telefonda sahte nabız verisiyle denendi.", 1],
    ["GELECEK", "Gebeler topluluğu", "Diğer gebelerle tartışma alanı. Önce takma ad, moderasyon ve kullanıcılar arası yeni güvenlik kuralları gerekir.", 0],
  ];
  r.forEach((c, i) => {
    const x = 128 + i * 560, y = 380;
    R(s, x, y, 544, 520, c[3] ? K.petrol : K.white, 32);
    pill(s, c[0], x + 36, y + 36, c[0].length * 17 + 50, c[3] ? K.white : K.peach, K.ink);
    T(s, c[1], x + 36, y + 130, 472, 120, { size: 22, bold: true, head: true, color: c[3] ? K.white : K.ink });
    // Uzun metin (Yakınına haber ver) kartın içinde kalsın: 12 pt, kutu yukarıda.
    const long = c[2].length > 200;
    T(s, c[2], x + 36, y + (long ? 230 : 270), 472, long ? 270 : 220, { size: long ? 12 : 14, color: c[3] ? K.white : K.text });
  });
}

// ============ 14 KAPANIŞ ============
{
  const s = pres.addSlide({ masterName: "BEJ" });
  O(s, 1140, 200, 640, 640, K.peach);
  O(s, 1060, 690, 220, 220, K.sea);
  T(s, "YANIBAŞI · FİNAL", 128, 300, 860, 40, { size: 12, bold: true, spacing: 2, color: K.petrolD });
  T(s, "Teşekkürler.", 128, 360, 960, 200, { size: 80, bold: true, head: true, color: K.ink, name: "Başlık" });
  T(s, "Sorularınızı bekliyoruz.", 128, 580, 860, 80, { size: 24, head: true, color: K.ink });
  T(s, "Gamze Nur Aslan · Büşra Tıraş · Büşra Yaşar · Meyrem Şenge\nOkul projesi · Flutter + Supabase · Yalnızca sentetik veri", 128, 720, 940, 100, { size: 14, color: K.muted });
  s.addNotes(notesOf("kapanis"));
}

(async () => {
  await pres.writeFile({ fileName: OUT });
  const { applyTheme } = require(process.env.APPLY_THEME);
  await applyTheme(OUT, THEME);
  console.log("Yazıldı:", OUT);
})();
