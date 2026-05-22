class AppConstants {
  static const String appName = 'GYM X FITNESS TRIAL';
  static const String memberBoxName = 'members';
  static const String settingsBoxName = 'settings';
  static const int trialDays = 40;
  static const int trialMemberLimit = 20;
  static const String developerName = 'Shiv';
  static const String developerContact =
      'Contact Shiv to activate full version';

  // Membership plans
  static const List<String> membershipPlans = [
    'Monthly',
    'Quarterly',
    'Half-Yearly',
    'Yearly',
    'Custom',
  ];

  // Plan durations in days
  static const Map<String, int> planDurations = {
    'Monthly': 30,
    'Quarterly': 90,
    'Half-Yearly': 180,
    'Yearly': 365,
    'Custom': 0,
  };

  // Days before expiry to show warning
  static const int expiryWarningDays = 7;

  // Reminder days before expiry
  static const List<int> defaultReminderDays = [3, 7];
  static const List<int> availableReminderDays = [1, 3, 7, 14, 30];
}
