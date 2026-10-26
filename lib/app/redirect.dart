import '../core/supabase/supabase_providers.dart';

String? redirectFor({
  required String location,
  required SessionStatus session,
}) {
  const authLocations = {'/giris', '/kayit', '/sifre-sifirla'};

  switch (session) {
    case SessionStatus.loading:
      return location == '/acilis' ? null : '/acilis';

    case SessionStatus.signedOut:
      return authLocations.contains(location) ? null : '/giris';

    case SessionStatus.signedIn:
      if (location == '/sifre-sifirla') {
        return null;
      }

      if (location == '/acilis' ||
          location == '/giris' ||
          location == '/kayit') {
        return '/ana-sayfa';
      }

      return null;
  }
}
