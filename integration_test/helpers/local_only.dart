import 'package:flutter_test/flutter_test.dart';

const _localSupabasePrefixes = [
  'http://127.0.0.1',
  'http://localhost',
  'http://10.0.2.2',
];

/// Uçtan uca testin yalnızca yerel Supabase yığınına yazmasına izin verir.
///
/// Bu kontrol, test çalıştırılmadan önce çağrılmalıdır; bulut demo projesine
/// sentetik kullanıcı veya sağlık verisi yazılmasını engeller.
void requireLocalSupabase({String? url}) {
  final configuredUrl = url ?? const String.fromEnvironment('SUPABASE_URL');
  final isLocal = _localSupabasePrefixes.any(configuredUrl.startsWith);

  if (!isLocal) {
    fail('Uçtan uca test yalnızca yerel Supabase ile çalışır');
  }
}
