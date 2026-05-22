import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../../core/constants.dart';

class SettingsProvider extends ChangeNotifier {
  static const String _remindersEnabledKey = 'remindersEnabled';
  static const String _reminderDaysKey = 'reminderDays';

  final Box<dynamic> _settingsBox;

  late bool _remindersEnabled;
  late List<int> _reminderDays;

  SettingsProvider(this._settingsBox) {
    _remindersEnabled =
        _settingsBox.get(_remindersEnabledKey, defaultValue: true) as bool;
    _reminderDays = _readReminderDays();
  }

  bool get remindersEnabled => _remindersEnabled;

  List<int> get reminderDays => List.unmodifiable(_reminderDays);

  String get reminderDaysLabel {
    if (_reminderDays.isEmpty) return 'No reminder days selected';
    final daysText = _reminderDays.join(' and ');
    return '$daysText days before expiry';
  }

  Future<void> setRemindersEnabled(bool value) async {
    _remindersEnabled = value;
    await _settingsBox.put(_remindersEnabledKey, value);
    notifyListeners();
  }

  Future<void> setReminderDays(List<int> days) async {
    final cleanDays = days.toSet().toList()..sort();
    _reminderDays = cleanDays;
    await _settingsBox.put(_reminderDaysKey, cleanDays);
    notifyListeners();
  }

  List<int> _readReminderDays() {
    final rawDays = _settingsBox.get(
      _reminderDaysKey,
      defaultValue: AppConstants.defaultReminderDays,
    );

    if (rawDays is List) {
      final days = rawDays
          .whereType<num>()
          .map((day) => day.toInt())
          .where((day) => day > 0)
          .toSet()
          .toList()
        ..sort();
      if (days.isNotEmpty) return days;
    }

    return List<int>.from(AppConstants.defaultReminderDays);
  }
}
