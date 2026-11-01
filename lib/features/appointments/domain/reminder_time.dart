/// Bildirimin zamanı; kurulmaması gerekiyorsa null.
DateTime? reminderTimeFor({
  required DateTime scheduledAt,
  required int? offsetMinutes,
  required bool isPlanned,
  required DateTime now,
}) {
  if (offsetMinutes == null ||
      !isPlanned ||
      offsetMinutes < 0 ||
      offsetMinutes > 10080) {
    return null;
  }

  final reminderTime = scheduledAt.subtract(Duration(minutes: offsetMinutes));

  if (!reminderTime.isAfter(now)) {
    return null;
  }

  return reminderTime;
}

/// Randevu formunda sunulacak hatırlatma seçenekleri.
const reminderOffsetOptions = <int?>[null, 60, 1440, 2880];

String reminderOffsetLabel(int? offsetMinutes) => switch (offsetMinutes) {
  null => 'Yok',
  60 => '1 saat önce',
  1440 => '1 gün önce',
  2880 => '2 gün önce',
  _ => throw ArgumentError.value(
    offsetMinutes,
    'offsetMinutes',
    'Desteklenmeyen hatırlatma seçeneği',
  ),
};
