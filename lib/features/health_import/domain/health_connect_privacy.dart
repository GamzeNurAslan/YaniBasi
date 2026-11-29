/// Health Connect gizlilik ekranının metni (BT7.H3). Android, Health Connect
/// izin ekranındaki "gizlilik politikası" bağlantısında bu ekranı açar.
abstract final class HealthConnectPrivacy {
  /// Oturum gerekmeden açılabilen adres (`redirect.dart`, `MainActivity.kt`).
  static const route = '/gizlilik/health-connect';

  static const title = 'Health Connect ve gizlilik';

  /// Okunan türler; rıza metniyle (v2) aynı dört tür.
  static const readTypes = ['Kilo', 'Tansiyon', 'Kan şekeri', 'Nabız'];

  static const sections = <(String, String)>[
    (
      'Ne okunur?',
      'Yalnızca kilo, tansiyon, kan şekeri ve nabız kayıtları. Adım, uyku '
          've diğer veriler okunmaz. Nabızda tek ölçümler ve dinlenme nabzı '
          'okunur; saatin sürekli nabız takibi aktarılmaz.',
    ),
    (
      'Ne zaman okunur?',
      'Yalnızca sen Takip ekranında aktarmayı başlattığında. Arka planda '
          'okuma yapılmaz, Health Connect\'e hiçbir şey yazılmaz.',
    ),
    (
      'Nereye kaydedilir?',
      'Yalnızca listeden seçtiğin kayıtlar, elle girdiğin ölçümlerle aynı '
          'yere, senin hesabına kaydedilir. Kayıtları yalnızca sen görürsün.',
    ),
    (
      'İzni nasıl geri alırım?',
      'Telefonun Ayarlar → Health Connect → Uygulama izinleri → Yanıbaşı '
          'bölümünden izinleri istediğin zaman kapatabilirsin. Önceden '
          'aktardığın kayıtlar Takip ekranında kalır; istersen oradan '
          'silebilirsin.',
    ),
  ];

  static const studentNote =
      'Bu bir öğrenci projesidir; Health Connect\'e gerçek sağlık bilgilerini '
      'girme, yalnızca deneme değerleri kullan.';
}
