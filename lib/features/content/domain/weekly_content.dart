import '../../../core/dates/calendar_date.dart';

enum ContentStatus { draft, published }

class ContentSource {
  const ContentSource({
    required this.id,
    required this.title,
    required this.publisher,
    required this.url,
    required this.accessedOn,
  });

  final String id;
  final String title;
  final String publisher;
  final String url;
  final DateTime accessedOn;

  factory ContentSource.fromJson(Map<String, dynamic> json) {
    return ContentSource(
      id: json['id'] as String,
      title: json['title'] as String,
      publisher: json['publisher'] as String,
      url: json['url'] as String,
      accessedOn: CalendarDate.parse(json['accessed_on'] as String),
    );
  }
}

class WeekContent {
  const WeekContent({
    required this.week,
    required this.status,
    required this.title,
    required this.baby,
    required this.mother,
    required this.tips,
    required this.sourceIds,
    required this.writtenBy,
    this.reviewedBy,
    this.reviewedOn,
  });

  final int week;
  final ContentStatus status;
  final String title;
  final String baby;
  final String mother;
  final List<String> tips;
  final List<String> sourceIds;
  final String writtenBy;
  final String? reviewedBy;
  final DateTime? reviewedOn;

  factory WeekContent.fromJson(Map<String, dynamic> json) {
    return WeekContent(
      week: json['week'] as int,
      // Bilinmeyen değer ArgumentError fırlatır: sessizce taslağa düşmez.
      status: ContentStatus.values.byName(json['status'] as String),
      title: json['title'] as String,
      baby: json['baby'] as String,
      mother: json['mother'] as String,
      tips: List<String>.from(json['tips'] as List),
      sourceIds: List<String>.from(json['source_ids'] as List),
      writtenBy: json['written_by'] as String,
      reviewedBy: json['reviewed_by'] as String?,
      reviewedOn: CalendarDate.tryParse(json['reviewed_on'] as String?),
    );
  }
}

class WeeklyContentFile {
  const WeeklyContentFile({
    required this.schemaVersion,
    required this.contentVersion,
    required this.sources,
    required this.weeks,
  });

  final int schemaVersion;
  final String contentVersion;
  final List<ContentSource> sources;
  final List<WeekContent> weeks;

  factory WeeklyContentFile.fromJson(Map<String, dynamic> json) {
    return WeeklyContentFile(
      schemaVersion: json['schema_version'] as int,
      contentVersion: json['content_version'] as String,
      sources: [
        for (final s in json['sources'] as List)
          ContentSource.fromJson(s as Map<String, dynamic>),
      ],
      weeks: [
        for (final w in json['weeks'] as List)
          WeekContent.fromJson(w as Map<String, dynamic>),
      ],
    );
  }

  /// Yalnızca `published` haftayı döndürür; taslak ve olmayan hafta `null`.
  WeekContent? publishedWeek(int week) {
    for (final w in weeks) {
      if (w.week == week && w.status == ContentStatus.published) return w;
    }
    return null;
  }

  ContentSource? sourceById(String id) {
    for (final s in sources) {
      if (s.id == id) return s;
    }
    return null;
  }
}
