import '../core/supabase/supabase_providers.dart';

enum ConsentGate { loading, missing, given }

const _authLocations = {'/giris', '/kayit', '/sifre-sifirla'};
const _signedInLandingFrom = {'/acilis', '/giris', '/kayit', '/riza'};

String? redirectFor({
  required String location,
  required SessionStatus session,
  required ConsentGate consent,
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
          return _signedInLandingFrom.contains(location) ? '/ana-sayfa' : null;
      }
  }
}
