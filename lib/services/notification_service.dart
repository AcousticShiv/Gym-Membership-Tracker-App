import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../core/constants.dart';
import '../domain/entities/member.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initSettings = InitializationSettings(android: androidSettings);
    await _notifications.initialize(settings: initSettings);
  }

  Future<void> showExpiryReminder(Member member, int daysUntilExpiry) async {
    final androidDetails = AndroidNotificationDetails(
      'membership_reminders',
      'Membership Reminders',
      channelDescription: 'Reminders for expiring memberships',
      importance: Importance.high,
      priority: Priority.high,
    );

    final details = NotificationDetails(android: androidDetails);

    await _notifications.show(
      id: member.id.hashCode,
      title: 'Membership Expiring Soon',
      body: '${member.name}\'s membership expires in $daysUntilExpiry days',
      notificationDetails: details,
    );
  }

  Future<void> scheduleExpiryReminders(
    Member member, {
    bool remindersEnabled = true,
    List<int> reminderDays = AppConstants.defaultReminderDays,
  }) async {
    if (!remindersEnabled) return;
    if (member.expiryDate == null || member.isOnTrial) return;

    for (final days in reminderDays) {
      final reminderDate = member.expiryDate!.subtract(Duration(days: days));
      if (reminderDate.isAfter(DateTime.now())) {
        // For simplicity, showing immediately - in production you'd use
        // WorkManager for scheduled notifications
        await showExpiryReminder(member, days);
      }
    }
  }

  Future<void> cancelNotification(String memberId) async {
    await _notifications.cancel(id: memberId.hashCode);
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }
}
