/// Uygulamayla gelen liste şablonu (BY4.2). Kullanıcıya kopyalanmaz;
/// veritabanında yalnızca işaretlenen maddelerin anahtarı durur.
class ChecklistTemplate {
  const ChecklistTemplate({
    required this.listKey,
    required this.groupTitles,
    required this.items,
  });

  final String listKey;

  /// Grup anahtarı → başlık, şablondaki sırayla.
  final Map<String, String> groupTitles;
  final List<ChecklistTemplateItem> items;

  factory ChecklistTemplate.fromJson(Map<String, dynamic> json) {
    final groups = (json['groups'] as List).cast<Map<String, dynamic>>();
    final items = (json['items'] as List).cast<Map<String, dynamic>>();
    return ChecklistTemplate(
      listKey: json['list_key'] as String,
      groupTitles: {
        for (final g in groups) g['key'] as String: g['title'] as String,
      },
      items: [for (final i in items) ChecklistTemplateItem.fromJson(i)],
    );
  }
}

class ChecklistTemplateItem {
  const ChecklistTemplateItem({
    required this.key,
    required this.title,
    required this.group,
  });

  final String key;
  final String title;
  final String group;

  factory ChecklistTemplateItem.fromJson(Map<String, dynamic> json) =>
      ChecklistTemplateItem(
        key: json['key'] as String,
        title: json['title'] as String,
        group: json['group'] as String,
      );
}

class ChecklistEntry {
  const ChecklistEntry({
    required this.key,
    required this.title,
    required this.group,
    required this.isDone,
  });

  final String key;
  final String title;
  final String group;
  final bool isDone;
}

/// Şablon sırasıyla birleşik liste. Şablonda olmayan anahtar yok sayılır
/// (şablondan kaldırılmış madde).
List<ChecklistEntry> mergeChecklist(
  List<ChecklistTemplateItem> template,
  Set<String> completedKeys,
) => [
  for (final item in template)
    ChecklistEntry(
      key: item.key,
      title: item.title,
      group: item.group,
      isDone: completedKeys.contains(item.key),
    ),
];

({int done, int total}) progressOf(List<ChecklistEntry> entries) =>
    (done: entries.where((e) => e.isDone).length, total: entries.length);
