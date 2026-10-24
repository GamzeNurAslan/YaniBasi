abstract final class CalendarDate {
  static DateTime parse(String value) {
    final pattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

    if (!pattern.hasMatch(value)) {
      throw FormatException('Tarih biçimi yyyy-MM-dd olmalı.');
    }

    final parts = value.split('-');
    final year = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final day = int.parse(parts[2]);
    final date = DateTime(year, month, day);

    if (date.year != year || date.month != month || date.day != day) {
      throw FormatException('Geçersiz tarih.');
    }

    return date;
  }

  static DateTime? tryParse(String? value) {
    if (value == null) {
      return null;
    }

    try {
      return parse(value);
    } on FormatException {
      return null;
    }
  }

  static String format(DateTime date) {
    String pad(int value) => value.toString().padLeft(2, '0');

    return '${date.year.toString().padLeft(4, '0')}-'
        '${pad(date.month)}-${pad(date.day)}';
  }

  static String? formatOrNull(DateTime? date) {
    return date == null ? null : format(date);
  }

  static DateTime dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  static DateTime addDays(DateTime date, int days) {
    return DateTime(date.year, date.month, date.day + days);
  }

  static int daysBetween(DateTime from, DateTime to) {
    final fromUtc = DateTime.utc(from.year, from.month, from.day);
    final toUtc = DateTime.utc(to.year, to.month, to.day);

    return toUtc.difference(fromUtc).inDays;
  }
}
