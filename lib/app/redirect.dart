import '../core/supabase/supabase_providers.dart';

/// `error`: hiç yüklenemedi (ör. ağ yok). "Rıza yok" / "gebelik yok" ile
/// karıştırılmaz; kullanıcı açılışta kalır ve tekrar deneyebilir (#178).
enum ConsentGate { loading, error, missing, given }

enum PregnancyGate { loading, error, none, active }

const _authLocations = {'/giris', '/kayit', '/sifre-sifirla'};
const _signedInLandingFrom = {'/acilis', '/giris', '/kayit', '/riza'};

/// Oturum, rıza ve gebelik durumundan bağımsız açılan bilgi ekranları. Health
/// Connect gizlilik ekranını uygulama kapalıyken de açabilir (BT7.H3); ekran
/// kişisel veri göstermez.
const _publicLocations = {'/gizlilik/health-connect'};

String? redirectFor({
  required String location,
  required SessionStatus session,
  required ConsentGate consent,
  PregnancyGate pregnancy = PregnancyGate.active,
}) {
  if (_publicLocations.contains(location)) return null;

  switch (session) {
    case SessionStatus.loading:
      return location == '/acilis' ? null : '/acilis';

    case SessionStatus.signedOut:
      return _authLocations.contains(location) ? null : '/giris';

    case SessionStatus.signedIn:
      if (location == '/sifre-sifirla') {
        return null;
      }

      switch (consent) {
        case ConsentGate.loading || ConsentGate.error:
          return location == '/acilis' ? null : '/acilis';

        case ConsentGate.missing:
          return location == '/riza' ? null : '/riza';

        case ConsentGate.given:
          switch (pregnancy) {
            case PregnancyGate.loading || PregnancyGate.error:
              return location == '/acilis' ? null : '/acilis';

            case PregnancyGate.none:
              return location == '/baslangic' ? null : '/baslangic';

            case PregnancyGate.active:
              return _signedInLandingFrom.contains(location) ||
                      location == '/baslangic'
                  ? '/ana-sayfa'
                  : null;
          }
      }
  }
}
