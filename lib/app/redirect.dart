import '../core/supabase/supabase_providers.dart';

const _authLocations = {'/giris', '/kayit', '/sifre-sifirla'};
const _signedInLandingFrom = {'/acilis', '/giris', '/kayit'};

String? redirectFor({
  required String location,
  required SessionStatus session,
}) {
  switch (session) {
    case SessionStatus.loading:
      return location == '/acilis' ? null : '/acilis';
    case SessionStatus.signedOut:
      return _authLocations.contains(location) ? null : '/giris';
    case SessionStatus.signedIn:
      if (location == '/sifre-sifirla') return null;
      return _signedInLandingFrom.contains(location) ? '/ana-sayfa' : null;
  }
}
