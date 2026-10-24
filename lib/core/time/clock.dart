import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../dates/calendar_date.dart';

abstract interface class Clock {
  DateTime now();

  DateTime today();
}

class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() {
    return DateTime.now();
  }

  @override
  DateTime today() {
    return CalendarDate.dateOnly(DateTime.now());
  }
}

class FixedClock implements Clock {
  FixedClock(this._now);

  final DateTime _now;

  @override
  DateTime now() {
    return _now;
  }

  @override
  DateTime today() {
    return CalendarDate.dateOnly(_now);
  }
}

final clockProvider = Provider<Clock>((ref) {
  return const SystemClock();
});
