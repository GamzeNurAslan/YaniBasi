import 'package:intl/intl.dart';

/// Bildirim metni nötrdür: başlık, doktor, yer ve not **parametre olarak bile
/// yok** (security-and-privacy §6.5).
String reminderTitle() => 'Yanıbaşı';

String reminderBody(DateTime scheduledAtLocal) =>
    'Yaklaşan randevun var: ${DateFormat.Hm('tr_TR').format(scheduledAtLocal)}';
