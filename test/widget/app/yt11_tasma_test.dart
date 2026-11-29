import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:yanibasi_app/app/theme.dart';
import 'package:yanibasi_app/features/appointments/domain/appointment.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointment_detail_view.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointment_form_view.dart';
import 'package:yanibasi_app/features/appointments/presentation/appointment_list_view.dart';
import 'package:yanibasi_app/features/checklist/domain/checklist.dart';
import 'package:yanibasi_app/features/checklist/presentation/checklist_view.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_series.dart';
import 'package:yanibasi_app/features/measurements/domain/measurement_type.dart';
import 'package:yanibasi_app/features/measurements/presentation/measurement_form_view.dart';
import 'package:yanibasi_app/features/measurements/presentation/measurement_list_view.dart';
import 'package:yanibasi_app/features/pregnancy/presentation/pregnancy_calendar_view.dart';
import 'package:yanibasi_app/features/profile/presentation/profile_view.dart';
import 'package:yanibasi_app/features/report/presentation/report_options_view.dart';
import 'package:yanibasi_app/features/symptoms/domain/symptom_log.dart';
import 'package:yanibasi_app/features/symptoms/domain/symptom_type.dart';
import 'package:yanibasi_app/features/symptoms/presentation/symptom_form_view.dart';
import 'package:yanibasi_app/features/symptoms/presentation/symptom_list_view.dart';
import 'package:yanibasi_app/features/tools/domain/daily_reminders.dart';
import 'package:yanibasi_app/features/tools/domain/kick_counter.dart';
import 'package:yanibasi_app/features/tools/domain/local_models.dart';
import 'package:yanibasi_app/features/tools/presentation/baby_names_view.dart';
import 'package:yanibasi_app/features/tools/presentation/birth_plan_view.dart';
import 'package:yanibasi_app/features/tools/presentation/contraction_timer_view.dart';
import 'package:yanibasi_app/features/tools/presentation/daily_reminders_section.dart';
import 'package:yanibasi_app/features/tools/presentation/emergency_contact_view.dart';
import 'package:yanibasi_app/features/tools/presentation/kick_counter_view.dart';
import 'package:yanibasi_app/features/tools/presentation/routine_view.dart';
import 'package:yanibasi_app/features/tools/presentation/water_view.dart';

/// YT11: yeni tasarımdaki ekranlar 360×640 ve 1,3 yazı ölçeğinde taşmaz.
/// Her ekran en alta kadar kaydırılır; taşma hatası (RenderFlex overflow)
/// istisna olarak yakalanır.
final now = DateTime(2026, 11, 30, 10, 15);
final today = DateTime(2026, 11, 30);

Future<void> tara(WidgetTester tester, Widget screen) async {
  await initializeDateFormatting('tr_TR');
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: MediaQuery(
        data: const MediaQueryData(
          size: Size(360, 640),
          textScaler: TextScaler.linear(1.3),
        ),
        child: Scaffold(body: screen),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
  expect(tester.takeException(), isNull);
  final scrollables = find.byType(Scrollable);
  for (var i = 0; i < 8 && scrollables.evaluate().isNotEmpty; i++) {
    await tester.drag(scrollables.first, const Offset(0, -500));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  }
}

Appointment appt(String id, String title, DateTime at, {String? doctor}) =>
    Appointment(
      id: id,
      pregnancyId: 'p',
      title: title,
      scheduledAt: at,
      status: AppointmentStatus.planned,
      doctorName: doctor,
      location: 'Kadın Doğum Polikliniği, 2. kat, oda 214',
      notes: 'Son tahlil sonuçlarını yanında götür.',
      reminderOffsetMinutes: 1440,
    );

void main() {
  testWidgets('takvim', (t) async {
    await tara(
      t,
      PregnancyCalendarView(
        currentWeek: 24,
        currentDays: 3,
        start: DateTime(2026, 6, 11),
        edd: DateTime(2027, 3, 18),
        appointmentWeeks: const {26},
        upcoming: [
          (week: 26, title: 'Rutin kontrol', at: DateTime(2026, 12, 12, 10)),
        ],
        onOpenWeek: (_) {},
      ),
    );
  });

  testWidgets('çanta', (t) async {
    await tara(
      t,
      ChecklistView(
        entries: const [
          ChecklistEntry(
            key: 'k',
            title: 'Kimlik kartı ve sigorta belgeleri',
            group: 'belgeler',
            isDone: true,
          ),
        ],
        groupTitles: const {'belgeler': 'Belgeler'},
        onToggle: (_, _) async {},
      ),
    );
  });

  testWidgets('ölçüm listesi ve formu', (t) async {
    await tara(
      t,
      MeasurementListView(
        items: [
          Measurement(
            id: 'm',
            pregnancyId: 'p',
            type: MeasurementType.bloodGlucose,
            measuredAt: now,
            glucoseMgDl: 95,
            glucoseContext: GlucoseContext.fasting,
            note: 'Not',
          ),
        ],
        selectedType: null,
        selectedRange: MeasurementRange.last30Days,
        onTypeChanged: (_) {},
        onRangeChanged: (_) {},
        onAdd: () {},
        onEdit: (_) {},
        onDelete: (_) async {},
        now: now,
      ),
    );
    await tara(
      t,
      MeasurementFormView(
        now: now,
        initialType: MeasurementType.bloodPressure,
        onSubmit: (_) async {},
      ),
    );
  });

  testWidgets('belirti listesi ve formu', (t) async {
    await tara(
      t,
      SymptomListView(
        items: [
          SymptomLog(
            id: 's',
            symptom: SymptomType.headache,
            severity: 4,
            loggedAt: now,
            note: 'Akşama doğru arttı',
          ),
        ],
        onAdd: () {},
        onDelete: (_) async {},
        now: now,
      ),
    );
    await tara(t, SymptomFormView(now: now, onSubmit: (_) async {}));
  });

  testWidgets('randevu listesi, detay, form', (t) async {
    await tara(
      t,
      AppointmentListView(
        today: today,
        nextQuestionCount: 3,
        upcoming: [
          appt(
            'a',
            'Ultrason ve rutin kontrol',
            DateTime(2026, 12, 3, 10, 30),
            doctor: 'Dr. Elif Kaya',
          ),
        ],
        past: [appt('b', 'Kan tahlili', DateTime(2026, 11, 2, 9))],
        onOpen: (_) {},
        onAdd: () {},
      ),
    );
    await tara(
      t,
      AppointmentDetailView(
        appointment: appt(
          'a',
          'Ultrason ve rutin kontrol',
          DateTime(2026, 12, 3, 10, 30),
          doctor: 'Dr. Elif Kaya',
        ),
        today: today,
        week: 25,
        askedCount: 0,
        questionCount: 3,
        questionsSection: const SizedBox(height: 200),
        onEdit: () {},
        onChangeStatus: (_) async {},
      ),
    );
    await tara(
      t,
      AppointmentFormView(
        now: now,
        pregnancyId: 'p',
        initial: AppointmentInput(
          pregnancyId: 'p',
          title: 'Rutin kontrol',
          scheduledAt: DateTime(2026, 12, 3, 10, 30),
          reminderOffsetMinutes: 1440,
        ),
        onSubmit: (_) async {},
      ),
    );
  });

  testWidgets('profil ve rapor', (t) async {
    await tara(
      t,
      ProfileView(
        displayName: 'Ayşe',
        email: 'ayse.demo@example.com',
        hasConsent: true,
        consentAt: DateTime(2026, 10, 12),
        consentVersion: '2026-12-v2',
        pregnancy: (
          weeks: 24,
          days: 3,
          trimester: 2,
          lmp: DateTime(2026, 6, 11),
          edd: DateTime(2027, 3, 18),
        ),
        onSaveDisplayName: (_) async {},
        onEditPregnancy: () {},
        onOpenReport: () {},
        onOpenEmergencyContact: () {},
        onOpenReminders: () {},
        onWithdrawConsent: () {},
        signOutButton: OutlinedButton(
          onPressed: () {},
          child: const Text('Çıkış yap'),
        ),
      ),
    );
    await tara(
      t,
      ReportOptionsView(
        today: today,
        pregnancyStart: DateTime(2026, 6, 11),
        birthPlanCount: 3,
        onPreview: (_) {},
      ),
    );
  });

  testWidgets('araçlar: kasılma, tekme, su ve hatırlatıcılar', (t) async {
    await tara(t, ContractionTimerView(now: () => now));
    await tara(
      t,
      KickCounterView(
        now: () => now,
        initial: const KickCounterState().add(now).add(now),
      ),
    );
    const s = DailyReminderSettings(waterOn: true, vitaminOn: true);
    await tara(
      t,
      WaterView(
        count: 5,
        goal: 20,
        onAdd: (_) {},
        onGoalChanged: (_) {},
        waterReminder: WaterReminderRows(
          settings: s,
          now: now,
          onChanged: (_) {},
        ),
        extra: [
          VitaminCard(
            settings: s,
            log: const VitaminLog({'2026-11-30'}),
            today: today,
            onChanged: (_) {},
            onToggleToday: () {},
          ),
          QuietHoursRow(settings: s, onChanged: (_) {}),
        ],
      ),
    );
  });

  testWidgets('araçlar: doğum planı, acil kişi, rutin, isimler', (t) async {
    await tara(
      t,
      BirthPlanView(
        plan: const BirthPlan(
          choices: {'skin': 'Hemen kucağıma almak isterim'},
        ),
        onChoose: (_, _) {},
        onSaveNote: (_) {},
        onIncludeInReport: (_) {},
      ),
    );
    await tara(
      t,
      EmergencyContactView(
        contact: null,
        onSave: (_) async {},
        onClear: () async {},
        onCall: (_) {},
      ),
    );
    await tara(
      t,
      EmergencyContactView(
        contact: const EmergencyContact(
          name: 'Mehmet Yılmazoğlu',
          phone: '0532 123 45 67',
          relation: 'Arkadaşım',
        ),
        onSave: (_) async {},
        onClear: () async {},
        onCall: (_) {},
      ),
    );
    await tara(
      t,
      RoutineView(
        items: const [RoutineItem(1, 'Akşam yürüyüşü ve esneme')],
        done: const {1},
        onToggle: (_) {},
        onAdd: (_) {},
        onRemove: (_) {},
      ),
    );
    await tara(
      t,
      BabyNamesView(
        names: const [
          BabyName('Defne', favorite: true),
          BabyName('Ahmet Selim'),
        ],
        onAdd: (_) {},
        onToggleFavorite: (_) {},
        onRemove: (_) {},
      ),
    );
  });
}
