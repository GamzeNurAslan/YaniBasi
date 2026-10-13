# YanıBaşı

YanıBaşı, hamilelik sürecinde anne adaylarına bilgi, takip ve güvenlik desteği sunmayı amaçlayan Flutter tabanlı bir mobil uygulamadır.

## Projenin Amacı

Anne adaylarının gebelik sürecini daha bilinçli, düzenli ve güvenli şekilde takip edebilmesini sağlamak.

## Özellikler

### Gebelik ve bebek takibi

- Hamilelik takvimi ve doğuma kalan gün sayacı
- Bebeğin haftalık gelişimi
- Bebek boy ve kilo gelişim grafiği
- Anne adayının kilo, tansiyon, nabız ve kan şekeri kayıtları
- Ağrı, belirti ve kasılma günlüğü
- Uyku, adım ve yürüyüş takibi

### Günlük yaşam ve hazırlık

- Sağlıklı tarifler ve dikkat edilmesi gereken yiyecekler
- Doktor randevusu ekleme
- İlaç ve vitamin hatırlatıcıları
- Hastane çantası listesi
- Doğum planı oluşturma
- Bebek isimleri fikir alanı

### Aile ve güvenlik

- Anne, baba ve eş/partner için bilgilendirme alanı
- Yakınlarla görev paylaşımı
- Acil durum kişileri ekleme
- Konum paylaşımını açıp kapatma
- Yakındaki hastaneleri görüntüleme
- Acil durumda tek tuşla yardım

### Bilgi, rahatlama ve kişiselleştirme

- Soru-cevap ve uzman önerileri bölümü
- Motivasyon sözleri
- Sesli nefes egzersizleri
- Bebek için anı fotoğraf albümü
- Karanlık mod ve dil seçeneği
- Kişiselleştirilebilir profil

## Kullanılan Teknolojiler

- Flutter ve Dart
- Supabase Authentication
- Supabase Database ve PostgreSQL
- Firebase Cloud Messaging
- Google Maps SDK

Firebase Cloud Messaging ve Google Maps özellikleri geliştirme sürecinde aşamalı olarak uygulamaya eklenecektir.

## Kurulum

Bağımlılıkları yükleyin:

```bash
flutter pub get
```

Supabase bilgilerini kaynak koda yazmadan uygulamayı çalıştırın:

```bash
flutter run -d chrome --dart-define=SUPABASE_URL=YOUR_SUPABASE_URL --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_SUPABASE_PUBLISHABLE_KEY
```

Gerçek Supabase URL ve publishable key değerleri README’ye veya GitHub’a eklenmemelidir. Secret/service role anahtarı hiçbir şekilde istemci uygulamasına konulmamalıdır.

## Proje Durumu

Proje geliştirme aşamasındadır. Kullanıcı arayüzü, Supabase bağlantısı ve temel profil altyapısı hazırlanmıştır. Bildirim, harita ve diğer takip özellikleri aşamalı olarak geliştirilmektedir.

## Ekip

- Gamze Nur Aslan
- Büşra Tıraş
- Büşra Yaşar
- Meyrem Şenge
- Gülbahar Çavlı

> Uygulamadaki sağlık verileri takip ve bilgilendirme amacı taşır; doktor muayenesinin veya tıbbi önerinin yerine geçmez.

