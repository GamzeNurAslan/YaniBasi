import 'dart:convert';

/// Acil durumda aranacak yakın kişi. Yalnızca cihazda tutulur.
class EmergencyContact {
  const EmergencyContact({
    required this.name,
    required this.phone,
    this.relation,
  });

  final String name;
  final String phone;

  /// Yakınlık (YT6.2, PNG 36): [relations]'tan biri ya da `null`. Eski kayıtta
  /// yoktur; o zaman `null` okunur.
  final String? relation;

  /// Yakınlık çipleri.
  static const relations = ['Eşim', 'Annem', 'Kardeşim', 'Arkadaşım', 'Diğer'];

  /// Arama düğmesi etiketi. Türkçe ek (Mehmet'i / Ayşe'yi) yazılmaz; mevcut
  /// "kişisini ara" biçimi korunur. Yakınlık varsa küçük harfle eklenir
  /// ("Diğer" eklenmez).
  String get callLabel {
    final r = relation;
    final base = '$name kişisini ara';
    if (r == null || r == 'Diğer') return base;
    return '$base · ${r.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase()}';
  }

  /// Aramaya hazır numara: rakamlar, baştaki `+` korunur.
  String get dialNumber => normalizePhone(phone);

  Uri get telUri => Uri(scheme: 'tel', path: dialNumber);

  String toJsonString() => jsonEncode({
    'name': name,
    'phone': phone,
    if (relation != null) 'relation': relation,
  });

  static EmergencyContact? tryFromJson(String? raw) {
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return null;
      final name = map['name'];
      final phone = map['phone'];
      final relation = map['relation'];
      if (name is String && phone is String) {
        return EmergencyContact(
          name: name,
          phone: phone,
          // Bilinmeyen ya da boş yakınlık yok sayılır.
          relation: relation is String && relations.contains(relation)
              ? relation
              : null,
        );
      }
    } on FormatException {
      return null;
    }
    return null;
  }
}

String normalizePhone(String input) {
  final trimmed = input.trim();
  final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
  return trimmed.startsWith('+') ? '+$digits' : digits;
}

String? contactNameError(String? value) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return 'Adı yaz.';
  if (v.length > 40) return 'En fazla 40 karakter.';
  return null;
}

String? contactPhoneError(String? value) {
  final digits = normalizePhone(value ?? '').replaceAll('+', '');
  if (digits.isEmpty) return 'Telefon numarasını yaz.';
  if (digits.length < 7 || digits.length > 15) {
    return 'Geçerli bir telefon numarası yaz.';
  }
  return null;
}

/// Doğum planındaki tek seçimli bir soru.
class BirthPlanQuestion {
  const BirthPlanQuestion(this.key, this.title, this.options);

  final String key;
  final String title;
  final List<String> options;
}

/// Doğum planı: kendi tercihlerinin notu. Tıbbi öneri içermez.
class BirthPlan {
  const BirthPlan({
    this.choices = const {},
    this.note = '',
    this.includeInReport = false,
  });

  static const questions = [
    BirthPlanQuestion('companion', 'Doğumda yanımda olacak kişi', [
      'Eşim',
      'Annem',
      'Başka bir yakınım',
      'Henüz karar vermedim',
    ]),
    BirthPlanQuestion('atmosphere', 'Ortam isteğim', [
      'Sakin ve loş',
      'Müzik',
      'Fark etmez',
    ]),
    BirthPlanQuestion('photos', 'Fotoğraf ve video', [
      'İstiyorum',
      'İstemiyorum',
      'Doktorumla konuşacağım',
    ]),
    BirthPlanQuestion('feeding', 'Bebeğimi beslemeyi düşünüyorum', [
      'Anne sütü',
      'Karma',
      'Henüz karar vermedim',
    ]),
    BirthPlanQuestion('skin', 'Bebekle ilk temas', [
      'Hemen kucağıma almak isterim',
      'Doktorumla konuşacağım',
    ]),
  ];

  static const maxNote = 500;

  /// Soru anahtarı → seçilen seçenek.
  final Map<String, String> choices;
  final String note;

  /// "Doktor raporuna ekle" (YT6.3): rapor ekranında "Doğum planı" bölümünün
  /// varsayılanı. Eski kayıtta yoksa `false`.
  final bool includeInReport;

  /// Cevaplanan soru sayısı.
  int get answered => questions.where((q) => choices.containsKey(q.key)).length;

  BirthPlan choose(String key, String? option) {
    final next = Map<String, String>.of(choices);
    if (option == null) {
      next.remove(key);
    } else {
      next[key] = option;
    }
    return BirthPlan(
      choices: next,
      note: note,
      includeInReport: includeInReport,
    );
  }

  BirthPlan withNote(String value) => BirthPlan(
    choices: choices,
    note: value.length > maxNote ? value.substring(0, maxNote) : value,
    includeInReport: includeInReport,
  );

  BirthPlan withIncludeInReport(bool value) =>
      BirthPlan(choices: choices, note: note, includeInReport: value);

  String toJsonString() => jsonEncode({
    'choices': choices,
    'note': note,
    'includeInReport': includeInReport,
  });

  static BirthPlan fromJsonString(String? raw) {
    if (raw == null) return const BirthPlan();
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return const BirthPlan();
      final choices = <String, String>{};
      final rawChoices = map['choices'];
      if (rawChoices is Map) {
        for (final q in questions) {
          final v = rawChoices[q.key];
          if (v is String && q.options.contains(v)) choices[q.key] = v;
        }
      }
      final note = map['note'];
      return BirthPlan(
        choices: choices,
        note: note is String ? note : '',
        includeInReport: map['includeInReport'] == true,
      );
    } on FormatException {
      return const BirthPlan();
    }
  }
}

/// Günlük su sayacı: bugünkü bardak sayısı ve kendi hedefin.
class WaterState {
  const WaterState({this.date = '', this.count = 0, this.goal = defaultGoal});

  static const defaultGoal = 8;
  static const minGoal = 1;
  static const maxGoal = 20;

  /// `yyyy-MM-dd`; farklı güne ait sayı sıfır sayılır.
  final String date;
  final int count;
  final int goal;

  /// [today] için geçerli bardak sayısı.
  int countFor(String today) => date == today ? count : 0;

  WaterState add(String today, int delta) {
    final next = (countFor(today) + delta).clamp(0, 99);
    return WaterState(date: today, count: next, goal: goal);
  }

  WaterState withGoal(int value) =>
      WaterState(date: date, count: count, goal: value.clamp(minGoal, maxGoal));

  String toJsonString() =>
      jsonEncode({'date': date, 'count': count, 'goal': goal});

  static WaterState fromJsonString(String? raw) {
    if (raw == null) return const WaterState();
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return const WaterState();
      final date = map['date'];
      final count = map['count'];
      final goal = map['goal'];
      return WaterState(
        date: date is String ? date : '',
        count: count is int ? count.clamp(0, 99) : 0,
        goal: goal is int ? goal.clamp(minGoal, maxGoal) : defaultGoal,
      );
    } on FormatException {
      return const WaterState();
    }
  }
}

/// Günlük rutin maddesi (kullanıcının kendi yazdığı).
class RoutineItem {
  const RoutineItem(this.id, this.title);

  final int id;
  final String title;
}

/// Günlük rutin: kendi eklediğin maddeler ve bugün işaretlediklerin.
class RoutineState {
  const RoutineState({
    this.items = const [],
    this.date = '',
    this.done = const {},
  });

  static const maxItems = 12;
  static const maxTitle = 40;

  final List<RoutineItem> items;
  final String date;
  final Set<int> done;

  Set<int> doneFor(String today) => date == today ? done : const {};

  RoutineState add(String title) {
    final t = title.trim();
    if (t.isEmpty || t.length > maxTitle || items.length >= maxItems) {
      return this;
    }
    final id = items.isEmpty
        ? 1
        : items.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1;
    return RoutineState(
      items: [...items, RoutineItem(id, t)],
      date: date,
      done: done,
    );
  }

  RoutineState remove(int id) => RoutineState(
    items: items.where((e) => e.id != id).toList(),
    date: date,
    done: done.difference({id}),
  );

  RoutineState toggle(String today, int id) {
    final current = Set<int>.of(doneFor(today));
    if (!current.remove(id)) current.add(id);
    return RoutineState(items: items, date: today, done: current);
  }

  String toJsonString() => jsonEncode({
    'items': [
      for (final e in items) {'id': e.id, 'title': e.title},
    ],
    'date': date,
    'done': done.toList(),
  });

  static RoutineState fromJsonString(String? raw) {
    if (raw == null) return const RoutineState();
    try {
      final map = jsonDecode(raw);
      if (map is! Map) return const RoutineState();
      final items = <RoutineItem>[];
      final rawItems = map['items'];
      if (rawItems is List) {
        for (final e in rawItems) {
          if (e is Map && e['id'] is int && e['title'] is String) {
            items.add(RoutineItem(e['id'] as int, e['title'] as String));
          }
        }
      }
      final done = <int>{};
      final rawDone = map['done'];
      if (rawDone is List) {
        done.addAll(rawDone.whereType<int>());
      }
      final date = map['date'];
      return RoutineState(
        items: items,
        date: date is String ? date : '',
        done: done,
      );
    } on FormatException {
      return const RoutineState();
    }
  }
}

/// Bebek ismi adayı.
class BabyName {
  const BabyName(this.name, {this.favorite = false});

  final String name;
  final bool favorite;
}

/// Bebek ismi listesi.
class BabyNamesState {
  const BabyNamesState([this.names = const []]);

  static const maxNames = 50;
  static const maxLength = 30;

  final List<BabyName> names;

  /// Favoriler önce, sonra eklenme sırası.
  List<BabyName> get sorted => [
    ...names.where((e) => e.favorite),
    ...names.where((e) => !e.favorite),
  ];

  BabyNamesState add(String value) {
    final v = value.trim();
    if (v.isEmpty || v.length > maxLength || names.length >= maxNames) {
      return this;
    }
    if (names.any((e) => e.name.toLowerCase() == v.toLowerCase())) return this;
    return BabyNamesState([...names, BabyName(v)]);
  }

  BabyNamesState toggleFavorite(String name) => BabyNamesState([
    for (final e in names)
      e.name == name ? BabyName(e.name, favorite: !e.favorite) : e,
  ]);

  BabyNamesState remove(String name) =>
      BabyNamesState(names.where((e) => e.name != name).toList());

  String toJsonString() => jsonEncode([
    for (final e in names) {'name': e.name, 'favorite': e.favorite},
  ]);

  static BabyNamesState fromJsonString(String? raw) {
    if (raw == null) return const BabyNamesState();
    try {
      final list = jsonDecode(raw);
      if (list is! List) return const BabyNamesState();
      return BabyNamesState([
        for (final e in list)
          if (e is Map && e['name'] is String)
            BabyName(e['name'] as String, favorite: e['favorite'] == true),
      ]);
    } on FormatException {
      return const BabyNamesState();
    }
  }
}
