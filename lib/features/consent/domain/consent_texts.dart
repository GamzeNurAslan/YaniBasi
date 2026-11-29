/// Metin değişince sürüm de değişir; her hesap yeni metni bir kez onaylar.
/// v2 (2026-11-28, BT7.H2): Health Connect paragrafı eklendi.
const currentConsentVersion = '2026-12-v2';

const consentTitle = 'Sağlık verilerinin işlenmesi';

const consentBody =
    'Yanıbaşı, gebelik takibin için şu verileri işler: gebelik tarihlerin, '
    'sağlık ölçümlerin ve randevu notların.\n\n'
    'Amaç: yalnızca senin takibin. Veriler Supabase üzerinde, Tokyo '
    'bölgesindeki (ap-northeast-1) sunucuda saklanır. Verilerini yalnızca '
    'sen görürsün; proje ekibi verilerine erişmez. Üçüncü taraflarla '
    'paylaşılmaz ve analitik aracı kullanılmaz.\n\n'
    'İstersen Takip ekranından Health Connect\'teki kilo, tansiyon, kan şekeri '
    've nabız kayıtlarını aktarabilirsin. Bu kayıtlar yalnızca sen '
    'başlattığında okunur ve yalnızca seçtiklerin kaydedilir; adım, uyku gibi '
    'başka veriler okunmaz. Health Connect iznini istediğin zaman telefonun '
    'Ayarlar → Health Connect bölümünden geri alabilirsin.\n\n'
    'Rızanı istediğin zaman Profil ekranından geri alabilirsin.\n\n'
    'Bu bir öğrenci projesidir; gerçek sağlık bilgilerini girme. Bu ekran, '
    'gerçek bir uygulamada açık rızanın nasıl alınacağını göstermek içindir.';

const consentCheckboxLabel =
    'Okudum; sağlık verilerimin bu uygulamada işlenmesine açık rıza veriyorum.';

/// Rıza ekranındaki dört kısa soru-cevap. Cevaplar `consentBody` metninden
/// alınmıştır; tam ve bağlayıcı metin `consentBody`dir (sürüm
/// `currentConsentVersion`).
const consentSummary = [
  (
    question: 'Ne işlenir?',
    answer:
        'Gebelik tarihlerin, sağlık ölçümlerin ve randevu notların. İstersen '
        'Health Connect\'teki kilo, tansiyon, kan şekeri ve nabız kayıtların; '
        'yalnızca sen başlatınca ve seçtiklerin.',
  ),
  (
    question: 'Nerede saklanır?',
    answer: 'Supabase üzerinde, Tokyo bölgesindeki (ap-northeast-1) sunucuda.',
  ),
  (
    question: 'Kim görür?',
    answer:
        'Yalnızca sen. Proje ekibi verilerine erişmez; üçüncü taraflarla '
        'paylaşılmaz ve analitik aracı kullanılmaz.',
  ),
  (
    question: 'Geri alabilir miyim?',
    answer: 'Evet. İstediğin zaman Profil ekranından geri alabilirsin.',
  ),
];
