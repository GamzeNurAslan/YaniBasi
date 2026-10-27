import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../app/theme.dart';
import '../core/time/clock.dart';
import '../core/widgets/app_button.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/info_banner.dart';
import '../features/auth/presentation/reset_password_view.dart';
import '../features/auth/presentation/sign_in_view.dart';
import '../features/auth/presentation/sign_up_view.dart';
import '../features/consent/presentation/consent_view.dart';
import '../features/content/domain/weekly_content.dart';
import '../features/content/presentation/week_detail_view.dart';
import '../features/content/presentation/weekly_content_card.dart';
import '../features/home/presentation/home_view.dart';
import '../features/pregnancy/domain/gestational_age.dart';
import '../features/pregnancy/presentation/end_pregnancy_dialog.dart';
import '../features/pregnancy/presentation/onboarding_view.dart';
import '../features/pregnancy/presentation/pregnancy_calendar_view.dart';
import '../features/pregnancy/presentation/pregnancy_progress_card.dart';
import '../features/profile/presentation/profile_view.dart';
import '../features/profile/presentation/withdraw_consent_dialog.dart';

/// Sunum için: görünümleri veri/Supabase olmadan gezilebilir gösterir.
/// Gerçek bağlama BT1.4'te yapılır; bu dosya o zaman silinebilir.
/// Rıza akışını sunum için gösterir; gerçek yönlendirme `redirect.dart` ile
/// çalışır. Rıza ve gebelik durumu yalnızca bellekte tutulur (sentetik, kalıcı
/// değil).
class GorunumGalerisi extends StatelessWidget {
  const GorunumGalerisi({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Yanıbaşı',
      theme: buildAppTheme(),
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const _Akis(),
    );
  }
}

/// Sentetik demo hesabı (gerçek hesap değil).
const demoEposta = 'ayse.demo@example.com';
const demoSifre = 'demo12345';

enum _Sayfa { girisYap, kayit, sifre, riza, baslangic, ana, profil }

class _Akis extends StatefulWidget {
  const _Akis();

  @override
  State<_Akis> createState() => _AkisState();
}

class _AkisState extends State<_Akis> {
  _Sayfa _sayfa = _Sayfa.girisYap;
  bool _kodGitti = false;
  String _ad = 'Ayşe';
  String? _girisHatasi;
  DateTime? _rizaTarihi;
  DateTime? _sat;
  DateTime? _tdt;

  bool get _rizaVar => _rizaTarihi != null;
  bool get _gebelikVar => _sat != null || _tdt != null;

  GestationalAge get _yas => calculateGestationalAge(
    lmpDate: _sat,
    doctorDueDate: _tdt,
    today: const SystemClock().today(),
  );

  /// Giriş ya da rıza sonrası: rıza yoksa rıza, gebelik yoksa başlangıç formu.
  _Sayfa get _girisSonrasi {
    if (!_rizaVar) return _Sayfa.riza;
    return _gebelikVar ? _Sayfa.ana : _Sayfa.baslangic;
  }

  WeekContent _demoHafta(int hafta) => WeekContent(
    week: hafta,
    status: ContentStatus.published,
    title: '$hafta. hafta',
    baby: 'Bebeğin gelişimi sürüyor. Bu metin sunum için uydurulmuş örnek metindir.',
    mother: 'Bu metin de sunum için uydurulmuş örnek metindir.',
    tips: const ['Su içmeyi ihmal etme.', 'Doktorunla görüşmelerini aksatma.'],
    sourceIds: const [],
    writtenBy: 'demo',
  );

  void _ac(String baslik, Widget govde) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(baslik)),
          body: govde,
        ),
      ),
    );
  }

  void _haftayiAc(int hafta) => _ac(
    'Haftalık içerik',
    WeekDetailView(
      week: hafta,
      content: _demoHafta(hafta),
      sources: const [],
      onOpenSource: (_) {},
    ),
  );

  void _takvimiAc() => _ac(
    'Gebelik takvimi',
    PregnancyCalendarView(currentWeek: _yas.weeks, onOpenWeek: _haftayiAc),
  );

  void _gebeligiDuzenle() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (routeContext) => Scaffold(
        appBar: AppBar(title: const Text('Gebelik bilgileri')),
        body: Column(
          children: [
            Expanded(
              child: OnboardingView(
                today: const SystemClock().today(),
                showNameField: false,
                submitLabel: 'Kaydet',
                initialLmpDate: _sat,
                initialDoctorDueDate: _tdt,
                onSubmit: (input) async {
                  setState(() {
                    _sat = input.lmpDate;
                    _tdt = input.doctorDueDate;
                  });
                  Navigator.of(routeContext).pop();
                },
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: TextButton(
                  onPressed: () async {
                    final durum = await askEndPregnancy(routeContext);
                    if (durum == null || !routeContext.mounted) return;
                    Navigator.of(routeContext).pop();
                    _sat = null;
                    _tdt = null;
                    _git(_Sayfa.baslangic);
                  },
                  child: const Text('Gebelik takibini sonlandır'),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  void _git(_Sayfa s) => setState(() {
    _sayfa = s;
    _girisHatasi = null;
    _kodGitti = false;
  });

  @override
  Widget build(BuildContext context) {
    final icerik = switch (_sayfa) {
      _Sayfa.girisYap => SignInView(
        errorMessage: _girisHatasi,
        onSubmit: (eposta, sifre) async {
          if (eposta.toLowerCase() == demoEposta && sifre == demoSifre) {
            _ad = 'Ayşe';
            _git(_girisSonrasi);
          } else {
            setState(() => _girisHatasi = 'E-posta veya şifre hatalı.');
          }
        },
        onGoToSignUp: () => _git(_Sayfa.kayit),
        onForgotPassword: () => _git(_Sayfa.sifre),
      ),
      _Sayfa.kayit => SignUpView(
        onSubmit: (ad, _, _) async {
          _ad = ad;
          _rizaTarihi = null;
          _sat = null;
          _tdt = null;
          _git(_Sayfa.riza);
        },
        onGoToSignIn: () => _git(_Sayfa.girisYap),
      ),
      _Sayfa.sifre => ResetPasswordView(
        codeSent: _kodGitti,
        email: '',
        onSendCode: (_) async => setState(() => _kodGitti = true),
        onConfirm: (_, _) async => _git(_Sayfa.girisYap),
        onResendCode: () {},
        onBackToSignIn: () => _git(_Sayfa.girisYap),
        infoMessage: _kodGitti ? 'Kodu e-postana gönderdik.' : null,
      ),
      _Sayfa.riza => ConsentView(
        onAccept: () {
          _rizaTarihi = const SystemClock().now();
          _git(_girisSonrasi);
        },
        onSignOut: () => _git(_Sayfa.girisYap),
      ),
      _Sayfa.baslangic => OnboardingView(
        today: const SystemClock().today(),
        initialDisplayName: _ad,
        onSubmit: (input) async {
          _ad = input.displayName;
          _sat = input.lmpDate;
          _tdt = input.doctorDueDate;
          _git(_Sayfa.ana);
        },
      ),
      _Sayfa.ana => HomeView(
        displayName: _ad,
        pregnancySection: PregnancyProgressCard(
          age: _yas,
          onOpenWeek: () => _haftayiAc(_yas.weeks),
          onOpenCalendar: _takvimiAc,
        ),
        weeklyContentSection: WeeklyContentCard(
          week: _yas.weeks,
          onOpen: () => _haftayiAc(_yas.weeks),
          content: _demoHafta(_yas.weeks),
        ),
        appointmentSection: const _Yer('Randevular', 'Hafta 4’te gelecek.'),
        onOpenDangerSigns: () {},
      ),
      _Sayfa.profil => ProfileView(
        displayName: _ad,
        email: 'ayse.demo@example.com',
        hasConsent: _rizaVar,
        consentAt: _rizaTarihi,
        onSaveDisplayName: (ad) async => setState(() => _ad = ad),
        onEditPregnancy: _gebeligiDuzenle,
        onWithdrawConsent: () async {
          if (!await confirmWithdrawConsent(context) || !mounted) return;
          _rizaTarihi = null;
          _git(_Sayfa.riza);
        },
        signOutButton: AppButton(
          label: 'Çıkış yap',
          variant: AppButtonVariant.secondary,
          onPressed: () => _git(_Sayfa.girisYap),
        ),
      ),
    };
    final icerde = _sayfa == _Sayfa.ana || _sayfa == _Sayfa.profil;
    return Scaffold(
      body: _sayfa == _Sayfa.girisYap
          ? Column(
              children: [
                Expanded(child: icerik),
                if (MediaQuery.viewInsetsOf(context).bottom == 0)
                  const SafeArea(
                    top: false,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(20, 0, 20, 16),
                      child: InfoBanner(
                        text:
                            'Demo giriş bilgileri\nE-posta: $demoEposta\nŞifre: $demoSifre',
                      ),
                    ),
                  ),
              ],
            )
          : icerik,
      bottomNavigationBar: icerde
          ? NavigationBar(
              selectedIndex: _sayfa == _Sayfa.ana ? 0 : 1,
              onDestinationSelected: (i) =>
                  _git(i == 0 ? _Sayfa.ana : _Sayfa.profil),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  label: 'Ana sayfa',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  label: 'Profil',
                ),
              ],
            )
          : null,
    );
  }
}

class _Yer extends StatelessWidget {
  const _Yer(this.baslik, this.not);

  final String baslik;
  final String not;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(baslik, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(not),
        ],
      ),
    );
  }
}
