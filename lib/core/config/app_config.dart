class AppConfig {
  const AppConfig({
    required this.supabaseUrl,
    required this.supabasePublishableKey,
  });

  final String supabaseUrl;
  final String supabasePublishableKey;

  static AppConfig validate({
    required String url,
    required String publishableKey,
  }) {
    final cleanUrl = url.trim();
    final cleanKey = publishableKey.trim();
    final problems = <String>[];

    if (cleanUrl.isEmpty) {
      problems.add('SUPABASE_URL eksik');
    } else {
      final parsed = Uri.tryParse(cleanUrl);
      final validScheme =
          parsed != null &&
          (parsed.scheme == 'http' || parsed.scheme == 'https');

      if (!validScheme || parsed.host.isEmpty) {
        problems.add('SUPABASE_URL geçerli bir adres değil');
      }
    }

    if (cleanKey.isEmpty) {
      problems.add('SUPABASE_PUBLISHABLE_KEY eksik');
    }

    if (problems.isNotEmpty) {
      throw AppConfigException(problems);
    }

    return AppConfig(supabaseUrl: cleanUrl, supabasePublishableKey: cleanKey);
  }

  static AppConfig fromEnvironment() {
    return validate(
      url: const String.fromEnvironment('SUPABASE_URL'),
      publishableKey: const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
    );
  }
}

class AppConfigException implements Exception {
  const AppConfigException(this.problems);

  final List<String> problems;
}
