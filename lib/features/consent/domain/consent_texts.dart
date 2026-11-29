const currentConsentVersion = '2026-10-v1';

const consentTitle = 'Sağlık verilerinin işlenmesi';

const consentBody =
    'Yanıbaşı, gebelik takibin için şu verileri işler: gebelik tarihlerin, '
    'sağlık ölçümlerin ve randevu notların.\n\n'
    'Amaç: yalnızca senin takibin. Veriler Supabase üzerinde, Tokyo '
    'bölgesindeki (ap-northeast-1) sunucuda saklanır. Verilerini yalnızca '
    'sen görürsün; proje ekibi verilerine erişmez. Üçüncü taraflarla '
    'paylaşılmaz ve analitik aracı kullanılmaz.\n\n'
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
    answer: 'Gebelik tarihlerin, sağlık ölçümlerin ve randevu notların.',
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
