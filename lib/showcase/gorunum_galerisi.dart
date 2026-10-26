import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../core/time/clock.dart';
import '../core/widgets/app_button.dart';
import '../core/widgets/app_card.dart';
import '../core/widgets/info_banner.dart';
import '../features/auth/presentation/reset_password_view.dart';
import '../features/auth/presentation/sign_in_view.dart';
import '../features/auth/presentation/sign_up_view.dart';
import '../features/consent/presentation/consent_view.dart';
import '../features/home/presentation/home_view.dart';
import '../features/profile/presentation/profile_view.dart';
import '../features/profile/presentation/withdraw_consent_dialog.dart';

/// Sunum için: görünümleri veri/Supabase olmadan gezilebilir gösterir.
/// Gerçek bağlama BT1.4'te yapılır; bu dosya o zaman silinebilir.
/// Rıza akışını sunum için gösterir; gerçek yönlendirme `redirect.dart` ile
/// çalışır. Rıza durumu yalnızca bellekte tutulur (sentetik, kalıcı değil).
class GorunumGalerisi extends StatelessWidget {
  const GorunumGalerisi({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Yanıbaşı',
      theme: buildAppTheme(),
      home: const _Akis(),
    );
  }
}

/// Sentetik demo hesabı (gerçek hesap değil).
const demoEposta = 'ayse.demo@example.com';
const demoSifre = 'demo12345';

enum _Sayfa { girisYap, kayit, sifre, riza, ana, profil }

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

  bool get _rizaVar => _rizaTarihi != null;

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
            _git(_rizaVar ? _Sayfa.ana : _Sayfa.riza);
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
          _git(_Sayfa.ana);
        },
        onSignOut: () => _git(_Sayfa.girisYap),
      ),
      _Sayfa.ana => HomeView(
        displayName: _ad,
        pregnancySection: const _Yer('Gebelik kartı', 'Hafta 2’de gelecek.'),
        appointmentSection: const _Yer('Randevular', 'Hafta 4’te gelecek.'),
        onOpenDangerSigns: () {},
      ),
      _Sayfa.profil => ProfileView(
        displayName: _ad,
        email: 'ayse.demo@example.com',
        hasConsent: _rizaVar,
        consentAt: _rizaTarihi,
        onSaveDisplayName: (ad) async => setState(() => _ad = ad),
        onEditPregnancy: () {},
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
