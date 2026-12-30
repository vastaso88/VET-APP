/// The reminder pages. Kept as the one import the routes and the other features
/// use; the pages themselves live in their own files (QK-22).
library;

export 'reminder_create_edit_pages.dart' show ReminderCreatePage, ReminderEditPage, openReminderCreate;
export 'reminder_detail_page.dart' show ReminderDetailPage;
export 'reminders_calendar_page.dart' show RemindersCalendarPage;
export '../widgets/month_calendar.dart' show MonthDayCell;
export '../widgets/reminder_page_parts.dart' show saveReminderInBackground, saveReminderKeepingForm, showReminderFailure;
