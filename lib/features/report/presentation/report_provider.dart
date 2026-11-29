import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/dates/calendar_date.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../core/time/clock.dart';
import '../../appointments/data/appointment_question_repository.dart';
import '../../appointments/data/appointment_repository.dart';
import '../../appointments/domain/appointment.dart';
import '../../appointments/domain/appointment_question.dart';
import '../../measurements/data/measurement_repository.dart';
import '../../measurements/domain/measurement.dart';
import '../../pregnancy/domain/gestational_age.dart';
import '../../pregnancy/presentation/active_pregnancy_controller.dart';
import '../../profile/presentation/profile_controller.dart';
import '../../tools/domain/local_models.dart';
import '../../tools/presentation/tools_providers.dart';
import '../domain/report_data.dart';

/// Rapor verisi: seçeneklere göre oturumdaki kullanıcının (RLS) ölçümleri,
/// randevuları ve soruları. Soru sorgusu randevu başına en fazla 1'dir.
final reportDataProvider = FutureProvider.autoDispose
    .family<ReportData, ReportOptions>((ref, options) async {
      ref.watch(currentUserIdProvider);
      final now = ref.watch(clockProvider).now();
      final measurementRepo = ref.watch(measurementRepositoryProvider);
      final appointmentRepo = ref.watch(appointmentRepositoryProvider);
      final questionRepo = ref.watch(appointmentQuestionRepositoryProvider);

      // Profil ve gebelik uygulamada zaten yüklü: ek sorgu yapılmaz.
      // `ref.watch` her zaman ilk `await`'ten önce çağrılır.
      final profileFuture = ref.watch(profileControllerProvider.future);
      final pregnancyFuture = ref.watch(activePregnancyProvider.future);
      // YT6.3: doğum planı yerel depodan (yalnızca seçenek açıksa).
      final birthPlanFuture = options.includeBirthPlan
          ? ref.watch(birthPlanProvider.future)
          : null;
      birthPlanFuture?.ignore();
      // Profil hata verirse gebelik hatası yakalanmamış kalmasın.
      pregnancyFuture.ignore();
      final profile = await profileFuture;
      final pregnancy = await pregnancyFuture;

      final types = options.types;
      final measurements = types.isEmpty
          ? const <Measurement>[]
          : await measurementRepo.list(
              // Tek tür seçiliyse sorguda süzülür; çok türde buildReportData süzer.
              type: types.length == 1 ? types.single : null,
              from: options.from,
              to: options.to,
              limit: 500,
            );

      final appointments = options.includeAppointments
          ? await appointmentRepo.listInRange(
              from: options.from,
              to: options.to,
            )
          : const <Appointment>[];

      final questionsByAppointment = <String, List<AppointmentQuestion>>{};
      if (options.includeAppointments && options.includeQuestions) {
        // İptal edilen randevu raporda yok; sorusu da istenmez.
        final listed = appointments
            .where((a) => a.status != AppointmentStatus.cancelled)
            .toList();
        final lists = await Future.wait([
          for (final a in listed) questionRepo.list(a.id),
        ]);
        for (var i = 0; i < listed.length; i++) {
          questionsByAppointment[listed[i].id] = lists[i];
        }
      }

      final plan = await birthPlanFuture;

      return buildReportData(
        options: options,
        now: now,
        displayName: profile?.displayName,
        pregnancy: pregnancy == null
            ? null
            : calculateGestationalAge(
                lmpDate: pregnancy.lmpDate,
                doctorDueDate: pregnancy.doctorDueDate,
                today: CalendarDate.dateOnly(now),
              ),
        measurements: measurements,
        appointments: appointments,
        questionsByAppointment: questionsByAppointment,
        birthPlan: [
          if (plan != null)
            for (final q in BirthPlan.questions)
              if (plan.choices[q.key] case final answer?)
                (question: q.title, answer: answer),
        ],
        birthPlanNote: plan?.note,
      );
    });
