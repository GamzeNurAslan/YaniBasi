# Kod Kalıpları ve Kurallar

- **Durum:** Accepted (2026-10-18)
- **Kime:** Ekibin beş üyesi ve onların kullandığı AI asistanları (Claude Code, Sonnet vb.)
- **Kural:** Yeni bir dosya yazmadan önce bu belgedeki kalıba bakın. Kalıp dışına çıkmanız gerekirse PR açıklamasında nedenini yazın.

> Dart parçaları Riverpod 3.4, go_router 18 ve supabase_flutter 2.18 API'lerine göre yazıldı. İlk gerçek uygulama Gamze'nin **G1.3** görevinde derleyiciyle doğrulandı (2026-10-26); Riverpod 3.4 ve go_router 18 kalıpları derlendi.

---

## 1. Klasörler ve adlandırma

```text
lib/features/<özellik>/
  data/<özellik>_repository.dart        # Supabase erişimi + repository provider'ı
  domain/<model>.dart                   # Elle yazılmış değişmez model
  domain/<konu>_validators.dart         # Saf doğrulama fonksiyonları
  domain/<hesap>.dart                   # Saf iş kuralları (ör. gestational_age.dart)
  presentation/<ad>_controller.dart     # Riverpod Notifier / AsyncNotifier
  presentation/<ad>_view.dart           # VERİYE BAĞLI OLMAYAN görünüm (parametre + callback)
  presentation/<ad>_screen.dart         # View'u controller'a bağlayan ConsumerWidget
test/unit/<özellik>/…_test.dart
test/widget/<özellik>/…_test.dart
test/fakes/fake_<özellik>_repository.dart
```

- Dosya adları `snake_case`, sınıf adları `PascalCase`, Türkçe karakter **dosya ve sınıf adında kullanılmaz**. Kullanıcıya görünen metinler Türkçedir.
- Kod içi tanımlayıcılar İngilizce (`pregnancy`, `measurement`). Yorumlar ve kullanıcı metinleri Türkçe.

## 2. View / Screen ayrımı (paralel çalışmanın temeli)

- **View** (`*_view.dart`): `StatelessWidget` (yalnızca form alanı gibi yerel durum için `StatefulWidget`). Riverpod'u, Supabase'i ve repository'yi **import etmez**. Görüntüleyeceği veriyi ve kullanıcı eylemlerini parametre olarak alır.
- **Screen** (`*_screen.dart`): `ConsumerWidget`. Controller'ı izler ve View'a veri ile callback geçirir. Rota tablosuna Screen eklenir.

```dart
// presentation/pregnancy_form_view.dart — Büşra Yaşar
class PregnancyFormView extends StatefulWidget {
  const PregnancyFormView({
    super.key,
    required this.onSubmit,
    this.isSubmitting = false,
    this.errorMessage,
  });

  final Future<void> Function(PregnancyFormInput input) onSubmit;
  final bool isSubmitting;
  final String? errorMessage;
  // …
}
```

```dart
// presentation/pregnancy_form_screen.dart — Büşra Tıraş
class PregnancyFormScreen extends ConsumerWidget {
  const PregnancyFormScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(activePregnancyProvider);
    return PregnancyFormView(
      isSubmitting: state.isLoading,
      errorMessage: state.hasError ? userMessageOf(state.error!) : null,
      onSubmit: (input) => ref
          .read(activePregnancyProvider.notifier)
          .create(lmpDate: input.lmpDate, doctorDueDate: input.doctorDueDate),
    );
  }
}
```

View testleri sahte veriyle doğrudan `pumpWidget` yapılır. Screen testleri repository override'ı ile yapılır (§8).

## 3. Model

```dart
// domain/pregnancy.dart
import '../../../core/dates/calendar_date.dart';

enum PregnancyStatus { active, completed, ended }

class Pregnancy {
  const Pregnancy({
    required this.id,
    required this.status,
    this.lmpDate,
    this.doctorDueDate,
    this.endedOn,
  });

  final String id;
  final PregnancyStatus status;
  final DateTime? lmpDate; // yalnızca tarih: yerel gece yarısı
  final DateTime? doctorDueDate;
  final DateTime? endedOn;

  factory Pregnancy.fromJson(Map<String, dynamic> json) {
    return Pregnancy(
      id: json['id'] as String,
      // Bilinmeyen değer ArgumentError fırlatır: sessizce varsayılana düşmez.
      status: PregnancyStatus.values.byName(json['status'] as String),
      lmpDate: CalendarDate.tryParse(json['lmp_date'] as String?),
      doctorDueDate: CalendarDate.tryParse(json['doctor_due_date'] as String?),
      endedOn: CalendarDate.tryParse(json['ended_on'] as String?),
    );
  }

  /// Insert/update gövdesi. id, user_id, created_at, updated_at GÖNDERİLMEZ.
  Map<String, dynamic> toWriteJson() => {
        'lmp_date': CalendarDate.formatOrNull(lmpDate),
        'doctor_due_date': CalendarDate.formatOrNull(doctorDueDate),
        'status': status.name,
        'ended_on': CalendarDate.formatOrNull(endedOn),
      };
}
```

**Tarih kuralları** ([data-model.md §4.3](data-model.md#43-tarih-aritmetiği-saat-dilimi-güvenliği)):

- `date` kolonu → `CalendarDate.parse/format` (`'YYYY-MM-DD'`). **Asla** `toIso8601String()` veya `toUtc()` kullanılmaz.
- `timestamptz` kolonu → okurken `DateTime.parse(s).toLocal()`, yazarken `value.toUtc().toIso8601String()`.
- İki gün arasındaki fark → `CalendarDate.daysBetween(a, b)` (UTC tabanlı).
- "Bugün" → `ref.read(clockProvider).today()`. `DateTime.now()` doğrudan çağrılmaz, aksi hâlde testler saate bağımlı olur.

Her model için gidiş-dönüş testi yazılır: `fromJson(toJson)` ve bilinmeyen `status` değerinin hata vermesi.

## 4. Repository

```dart
// data/pregnancy_repository.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/dates/calendar_date.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/pregnancy.dart';

class PregnancyRepository {
  PregnancyRepository(this._client);

  final SupabaseClient _client;

  static const _table = 'pregnancies';
  static const _columns = 'id, status, lmp_date, doctor_due_date, ended_on';

  Future<Pregnancy?> fetchActive() => guardSupabase(() async {
        final row = await _client
            .rest
            .from(_table)
            .select(_columns)
            .eq('status', 'active')
            .maybeSingle();
        return row == null ? null : Pregnancy.fromJson(row);
      });

  Future<void> create({DateTime? lmpDate, DateTime? doctorDueDate}) =>
      guardSupabase(() async {
        await _client.rest.from(_table).insert({
          'lmp_date': CalendarDate.formatOrNull(lmpDate),
          'doctor_due_date': CalendarDate.formatOrNull(doctorDueDate),
        });
      });
}

final pregnancyRepositoryProvider = Provider<PregnancyRepository>(
  (ref) => PregnancyRepository(ref.watch(supabaseClientProvider)),
);
```

- Tablolara `_client.rest.from(...)` ile erişilir. supabase 2.16.5'te `_client.from(...)` `bootstrap.dart`'taki yeniden deneme ve zaman aşımı ayarını yok sayıyor (#130); `test/unit/app/postgrest_options_test.dart` bunu denetler.
- `user_id` **gönderilmez**. DB varsayılanı `auth.uid()` doldurur, RLS doğrular.
- `select('*')` kullanılmaz; kolonlar açıkça yazılır.
- Liste sorgularında `.order(...)` ve `.limit(...)` bulunur (ör. son 100 kayıt).
- Bütün Supabase çağrıları `guardSupabase` içinde yapılır. Bu fonksiyon hataları `AppFailure` türüne çevirir (§6).
- Supabase istemcisi **yalnızca** `data/` klasöründe kullanılır.

## 5. Controller (Riverpod 3, kod üretimi yok)

```dart
// presentation/active_pregnancy_controller.dart
class ActivePregnancyController extends AsyncNotifier<Pregnancy?> {
  @override
  Future<Pregnancy?> build() {
    // Kullanıcı değişince bu sağlayıcı yeniden kurulur: önceki kullanıcının verisi kalmaz.
    ref.watch(currentUserIdProvider);
    return ref.watch(pregnancyRepositoryProvider).fetchActive();
  }

  Future<void> create({DateTime? lmpDate, DateTime? doctorDueDate}) async {
    final repo = ref.read(pregnancyRepositoryProvider);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await repo.create(lmpDate: lmpDate, doctorDueDate: doctorDueDate);
      return repo.fetchActive();
    });
  }
}

final activePregnancyProvider =
    AsyncNotifierProvider<ActivePregnancyController, Pregnancy?>(
  ActivePregnancyController.new,
);
```

Parametreli veri (ör. bir randevunun soruları):

```dart
final appointmentQuestionsProvider =
    FutureProvider.autoDispose.family<List<AppointmentQuestion>, String>(
  (ref, appointmentId) {
    ref.watch(currentUserIdProvider);
    return ref.watch(appointmentRepositoryProvider).fetchQuestions(appointmentId);
  },
);
```

Parametreli Notifier gerekirse argüman **kurucu** üzerinden alınır (Riverpod 3):

```dart
class QuestionsController extends AsyncNotifier<List<AppointmentQuestion>> {
  QuestionsController(this.appointmentId);
  final String appointmentId;
  // build() ve metotlar…
}

final questionsControllerProvider = AsyncNotifierProvider.autoDispose
    .family<QuestionsController, List<AppointmentQuestion>, String>(
  QuestionsController.new,
);
```

**Kurallar**

- Kullanıcıya özel her sağlayıcı `ref.watch(currentUserIdProvider)` çağırır.
- Controller içinde `await` sonrasında sağlayıcı kapanmış olabilir. Uzun işlemlerden sonra state yazmadan önce `if (!ref.mounted) return;` kontrolü yapılır.
- Ekranda bir kez okunacak değerler `ref.read`, izlenecekler `ref.watch` ile alınır. `build` içinde `ref.read` kullanılmaz.
- Global `providers.dart` yok. Sağlayıcı, ilgili sınıfın dosyasında tanımlanır.

## 6. Hatalar

`lib/core/errors/app_failure.dart` (Gamze, G1.1):

```dart
sealed class AppFailure implements Exception {
  const AppFailure(this.userMessage);
  final String userMessage; // Türkçe, teknik ayrıntı yok
}
final class NetworkFailure extends AppFailure { … }       // "Bağlantı kurulamadı. Tekrar dene."
final class UnauthorizedFailure extends AppFailure { … }  // RLS 42501, oturum yok
final class ConflictFailure extends AppFailure { … }      // 23505 unique
final class ValidationFailure extends AppFailure { … }    // 23514 check, 23503 fk, form
final class AuthFailure extends AppFailure { … }          // yanlış şifre, kullanılan e-posta…
final class UnknownFailure extends AppFailure { … }

Future<T> guardSupabase<T>(Future<T> Function() body);   // yakalar ve eşler
String userMessageOf(Object error);                       // AppFailure ise mesajı, değilse genel mesaj
```

- Kullanıcıya **asla** `e.toString()`, SQL mesajı veya kayıt içeriği gösterilmez.
- Log yalnızca debug modda yazılır (`dart:developer` `log()`), yalnızca hata türü ve kodu içerir. **Ölçüm değeri, not, soru, tarih, e-posta, token loglanmaz.** `print` yasak (`avoid_print` lint).

## 7. Ortak widget'lar (GC1.1, sahibi Büşra Yaşar)

| Widget | Kullanım |
|---|---|
| `AsyncValueView<T>(value:, data:, isEmpty:, empty:, onRetry:)` | Bütün asenkron listeler/ekranlar: yükleniyor, hata (tekrar dene), boş, veri |
| `AppButton(label:, onPressed:, isLoading:)` | `isLoading` iken devre dışı ve dönen gösterge: çift tıklamayı engeller |
| `AppTextField(...)` | Etiket, hata metni, Türkçe klavye ayarları |
| `AppCard`, `EmptyState`, `ErrorState`, `SectionHeader` | — |

```dart
AsyncValueView<List<Measurement>>(
  value: ref.watch(measurementsProvider),
  isEmpty: (items) => items.isEmpty,
  empty: const EmptyState(message: 'Henüz ölçüm eklemedin.'),
  onRetry: () => ref.invalidate(measurementsProvider),
  data: (items) => MeasurementListView(items: items, onEdit: …, onDelete: …),
)
```

`AsyncValueView` içinde `switch (value) { AsyncData(:final value) => …, AsyncError(:final error) => …, _ => loading }` kalıbı kullanılır.

## 8. Testler

```dart
// test/fakes/fake_pregnancy_repository.dart — repository sahibi yazar
class FakePregnancyRepository implements PregnancyRepository {
  Pregnancy? active;
  Object? errorToThrow;

  @override
  Future<Pregnancy?> fetchActive() async {
    if (errorToThrow != null) throw errorToThrow!;
    return active;
  }

  @override
  Future<void> create({DateTime? lmpDate, DateTime? doctorDueDate}) async { … }
}
```

```dart
// Widget testi: Supabase başlatılmaz
testWidgets('aktif gebelik yoksa boş durum görünür', (tester) async {
  final fake = FakePregnancyRepository();
  await tester.pumpApp(               // test/helpers/pump_app.dart (Gamze, G1.3)
    const HomeScreen(),
    overrides: [
      pregnancyRepositoryProvider.overrideWithValue(fake),
      currentUserIdProvider.overrideWithValue('user-a'),
      clockProvider.overrideWithValue(FixedClock(DateTime(2026, 11, 1))),
    ],
  );
  await tester.pumpAndSettle();
  expect(find.text('Gebelik bilgilerini ekle'), findsOneWidget);
});
```

- Mock paketi kullanılmaz; fake sınıflar `implements` ile yazılır.
- Her ekran için en az **yükleniyor**, **boş**, **hata**, **veri** durumları test edilir.
- Saf fonksiyonlar (hesap, doğrulama, seri) için sınır değer testleri yazılır.

## 9. Migration (Büşra Tıraş) ve RLS (Meyrem)

**Tablo migration'ı:** `supabase migration new create_<tablo>` komutuyla oluşturulur.

```sql
-- supabase/migrations/<zaman>_create_pregnancies.sql
create table public.pregnancies (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles(id) on delete cascade,
  lmp_date date,
  doctor_due_date date,
  status text not null default 'active' check (status in ('active', 'completed', 'ended')),
  ended_on date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint pregnancies_has_a_date check (lmp_date is not null or doctor_due_date is not null),
  constraint pregnancies_due_after_lmp check (lmp_date is null or doctor_due_date is null or doctor_due_date > lmp_date),
  constraint pregnancies_ended_on_matches_status check ((status = 'active') = (ended_on is null)),
  constraint pregnancies_id_user_unique unique (id, user_id)
);
create unique index pregnancies_one_active_per_user on public.pregnancies (user_id) where status = 'active';
create index pregnancies_user_created_idx on public.pregnancies (user_id, created_at desc);
create trigger pregnancies_set_updated_at before update on public.pregnancies
  for each row execute function public.set_updated_at();

-- Kilitli başla: politika ve yetki Meyrem'in migration'ında gelir.
alter table public.pregnancies enable row level security;
revoke all on public.pregnancies from anon, authenticated;
```

**RLS migration'ı:** `supabase migration new rls_<tablo>` komutuyla oluşturulur. Tablo migration'ı birleştikten **sonra** oluşturulur ki zaman damgası daha yeni olsun.

```sql
-- supabase/migrations/<zaman>_rls_pregnancies.sql
grant select, insert, update on public.pregnancies to authenticated;

create policy pregnancies_select_own on public.pregnancies
  for select to authenticated using ((select auth.uid()) = user_id);
create policy pregnancies_insert_own on public.pregnancies
  for insert to authenticated with check ((select auth.uid()) = user_id);
create policy pregnancies_update_own on public.pregnancies
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
-- DELETE yok (MVP): docs/security-and-privacy.md §3.1
```

**Kurallar**

- Uygulanmış (main'e birleşmiş) bir migration dosyası **değiştirilmez**. Düzeltme yeni migration ile yapılır.
- Yerelde `supabase db reset` her migration'ı baştan uygular ve `seed.sql` dosyasını çalıştırır. Her PR'dan önce çalıştırılır.
- Buluta yalnızca Büşra Tıraş, yalnızca `main` dalından, `supabase db push` ile uygular.

## 10. pgTAP testleri (Meyrem)

Dosya: `supabase/tests/database/<sıra>-<tablo>.test.sql`. İskelet için [testing-strategy.md §4](testing-strategy.md#4-veritabanı-ve-rls-testleri-pgtap). Her tablo için [security-and-privacy.md §13](security-and-privacy.md#13-iki-kullanıcılı-rls-test-senaryoları) içindeki ilgili R senaryoları yazılır.

## 11. Git akışı

```bash
git switch main && git pull                 # her görevden önce
git switch -c feature/bt1-auth              # dal adı planda yazar
# … çalış …
dart format lib test && flutter analyze && flutter test
git add -A && git commit -m "BT1.3: Giriş ve kayıt controller'ları"
git push -u origin feature/bt1-auth         # main'e ASLA
# GitHub'da PR aç: başlık "BT1.3: …", şablonu doldur, gözden geçirici ata
```

- `main` dalına doğrudan push **yok**. `.github/hooks/pre-push` kancası engeller. Kurulum: `git config core.hooksPath .github/hooks`.
- PR birleştirme yöntemi: **Squash and merge**. Commit başlığı görev kimliğiyle başlar; `/durum` komutu biten işi buradan anlar.
- Kendi PR'ını kendin onaylayamazsın. Gözden geçirici eşleşmeleri [ANA-PLAN](planlar/ANA-PLAN.md#8-gözden-geçirme-eşleşmeleri) içinde.
- Çakışma olursa: `git fetch origin && git rebase origin/main`, çakışmayı çöz, `git push --force-with-lease`. Bu komut **yalnızca kendi dalında** kullanılır.

## 12. Yerel çalıştırma

```bash
cp .env.example.json .env.local.json        # değerleri doldur, commit'leme
flutter run --dart-define-from-file=.env.local.json
```

- Yerel Supabase + **Android emülatörü**: URL `http://10.0.2.2:54321` olur. Emülatörde `127.0.0.1` emülatörün kendisini gösterir.
- Yerel Supabase + **gerçek telefon**: bilgisayarın yerel ağ IP adresi kullanılır (`http://192.168.x.x:54321`), telefon aynı Wi-Fi ağında olmalıdır.
- Bulut demo projesi: Gamze'nin özel kanaldan paylaştığı URL ve publishable key `.env.demo.json` içine yazılır.

## 13. Tasarım

Renk, biçim ve yasaklar [ui/tasarim-kurallari.md](ui/tasarim-kurallari.md) içindedir. Kısaca: renkler yalnızca `AppColors` ve `Theme.of(context).colorScheme`'den alınır; `ColorScheme.fromSeed`, mor tonlar (`AppColors.rose` dışında), degrade, cam/parlama efektleri ve yapay zekâ çağrıştıran ikonlar kullanılmaz.
