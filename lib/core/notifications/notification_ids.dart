/// Yerel bildirim kimlik aralıkları (plan YT10 §5.7-2).
///
/// Randevu hatırlatmaları UUID'den türetilir (31 bit); günlük hatırlatmalar
/// (su, vitamin) ayrılmış [dailyReminderIdBase]…+99 aralığını kullanır.
/// Randevu kimliği bu aralığa düşerse kaydırılır; böylece biri ötekini silmez.
const dailyReminderIdBase = 900000;
const dailyReminderIdCount = 100;

bool isDailyReminderId(int id) =>
    id >= dailyReminderIdBase &&
    id < dailyReminderIdBase + dailyReminderIdCount;

/// Su hatırlatması: günün i. saati (0–23).
int waterReminderId(int index) => dailyReminderIdBase + index;

/// Vitamin hatırlatması.
const vitaminReminderId = dailyReminderIdBase + 50;
