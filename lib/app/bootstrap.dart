import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/app_config.dart';
import 'app.dart';
import 'config_error_app.dart';

// Aynı işlem içinde uygulama yeniden pump edildiğinde Supabase yeniden
// başlatılmaz. Bu, entegrasyon testindeki E6 yeniden başlatma adımı içindir.
var _supabaseInitialized = false;

Future<void> bootstrap({List<Override> overrides = const []}) async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr_TR');

  final AppConfig config;

  try {
    config = AppConfig.fromEnvironment();
  } on AppConfigException catch (error) {
    runApp(ConfigErrorApp(problems: error.problems));
    return;
  }

  if (!_supabaseInitialized) {
    await Supabase.initialize(
      url: config.supabaseUrl,
      publishableKey: config.supabasePublishableKey,
      // Varsayılan kDebugMode'dur; istek/oturum ayrıntısı konsola yazılmasın.
      debug: false,
    );
    _supabaseInitialized = true;
  }

  runApp(ProviderScope(overrides: overrides, child: const YanibasiApp()));
}
