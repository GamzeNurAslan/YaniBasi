import 'package:intl/intl.dart';

import '../domain/appointment.dart';

/// Yerel randevu zamanını "12 Kasım 2026 · 14:00" biçiminde gösterir.
String formatAppointmentAt(DateTime local) =>
    DateFormat('d MMMM y · HH:mm', 'tr_TR').format(local);

String appointmentStatusLabel(AppointmentStatus status) => switch (status) {
  AppointmentStatus.planned => 'Planlandı',
  AppointmentStatus.completed => 'Tamamlandı',
  AppointmentStatus.cancelled => 'İptal edildi',
};

String formatAppointmentDate(DateTime local) =>
    DateFormat('d MMMM y', 'tr_TR').format(local);

String formatAppointmentTime(DateTime local) =>
    DateFormat('HH:mm').format(local);
