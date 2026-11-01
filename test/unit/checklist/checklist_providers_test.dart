import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yanibasi_app/core/supabase/supabase_providers.dart';
import 'package:yanibasi_app/features/checklist/data/checklist_repository.dart';
import 'package:yanibasi_app/features/checklist/domain/checklist.dart';
import 'package:yanibasi_app/features/checklist/presentation/checklist_providers.dart';
import 'package:yanibasi_app/features/pregnancy/data/pregnancy_repository.dart';
import 'package:yanibasi_app/features/pregnancy/domain/pregnancy.dart';

import '../../fake/fake_checklist_repository.dart';
import '../../fake/fake_pregnancy_repository.dart';

const _template = ChecklistTemplate(
  listKey: 'hospital_bag',
  groupTitles: {'belgeler': 'Belgeler', 'anne': 'Senin için'},
  items: [
    ChecklistTemplateItem(
      key: 'kimlik_karti',
      title: 'Kimlik kartı',
      group: 'belgeler',
    ),
    ChecklistTemplateItem(key: 'sabahlik', title: 'Sabahlık', group: 'anne'),
  ],
);

ProviderContainer containerWith(
  FakeChecklistRepository checklist, {
  Pregnancy? active,
}) {
  final container = ProviderContainer(
    retry: (_, _) => null,
    overrides: [
      checklistRepositoryProvider.overrideWithValue(checklist),
      pregnancyRepositoryProvider.overrideWithValue(
        FakePregnancyRepository(active: active),
      ),
      currentUserIdProvider.overrideWithValue('user-a'),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

final _pregnancy = Pregnancy(
  id: 'p1',
  status: PregnancyStatus.active,
  lmpDate: DateTime(2026, 5, 17),
);

void main() {
  test('aktif gebeliğin işaretleri şablonla birleşir', () async {
    final repo = FakeChecklistRepository(
      template: _template,
      completed: {
        'p1': {'sabahlik', 'eski_madde'},
      },
    );
    final container = containerWith(repo, active: _pregnancy);

    final entries = await container.read(checklistProvider.future);

    expect(repo.lastPregnancyId, 'p1');
    expect([for (final e in entries) e.key], ['kimlik_karti', 'sabahlik']);
    expect([for (final e in entries) e.isDone], [false, true]);
  });

  test('ilerleme sağlayıcısı birleşik listeden hesaplanır', () async {
    final repo = FakeChecklistRepository(
      template: _template,
      completed: {
        'p1': {'kimlik_karti', 'sabahlik'},
      },
    );
    final container = containerWith(repo, active: _pregnancy);

    expect(await container.read(checklistProgressProvider.future), (
      done: 2,
      total: 2,
    ));
  });

  test('aktif gebelik yoksa sorgu yok, hepsi işaretsiz', () async {
    final repo = FakeChecklistRepository(template: _template);
    final container = containerWith(repo);

    final entries = await container.read(checklistProvider.future);

    expect(repo.fetchCalls, 0);
    expect(entries.every((e) => !e.isDone), isTrue);
    expect(entries, hasLength(2));
  });

  test('işaretten sonra yeniden okununca yeni durum gelir', () async {
    final repo = FakeChecklistRepository(template: _template);
    final container = containerWith(repo, active: _pregnancy);
    final sub = container.listen(checklistProvider, (_, _) {});
    addTearDown(sub.close);
    await container.read(checklistProvider.future);

    await repo.mark(pregnancyId: 'p1', itemKey: 'kimlik_karti');
    container.invalidate(checklistProvider);

    final entries = await container.read(checklistProvider.future);
    expect(entries.first.isDone, isTrue);
  });
}
