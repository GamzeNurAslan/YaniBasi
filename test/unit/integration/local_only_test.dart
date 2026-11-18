import 'package:flutter_test/flutter_test.dart';

import '../../../integration_test/helpers/local_only.dart';

void main() {
  test('yerel Supabase adreslerine izin verir', () {
    expect(
      () => requireLocalSupabase(url: 'http://127.0.0.1:54321'),
      returnsNormally,
    );
    expect(
      () => requireLocalSupabase(url: 'http://localhost:54321'),
      returnsNormally,
    );
    expect(
      () => requireLocalSupabase(url: 'http://10.0.2.2:54321'),
      returnsNormally,
    );
  });

  test('bulut Supabase adresinde uygulama başlamadan durur', () {
    expect(
      () => requireLocalSupabase(url: 'https://ornek.supabase.co'),
      throwsA(isA<TestFailure>()),
    );
  });
}
