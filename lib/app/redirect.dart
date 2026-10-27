import '../core/supabase/supabase_providers.dart';

enum ConsentGate { loading, missing, given }

enum PregnancyGate { loading, none, active }

const _authLocations = {'/giris', '/kayit', '/sifre-sifirla'};
const _signedInLandingFrom = {'/acilis', '/giris', '/kayit', '/riza'};

String? redirectFor({
  required String location,
  required SessionStatus session,
  required ConsentGate consent,
  PregnancyGate pregnancy = PregnancyGate.active,
}) {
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
        case ConsentGate.loading:
          return location == '/acilis' ? null : '/acilis';

        case ConsentGate.missing:
          return location == '/riza' ? null : '/riza';

        case ConsentGate.given:
          switch (pregnancy) {
            case PregnancyGate.loading:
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
