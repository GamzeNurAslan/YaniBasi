import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'showcase/gorunum_galerisi.dart';

/// Supabase gerektirmez: `flutter run -t lib/main_gorunumler.dart`
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr_TR');
  runApp(const GorunumGalerisi());
}
