import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';

import '../../core/constants.dart';

class TrialProvider extends ChangeNotifier {
  static const String _firstLaunchKey = 'trialFirstLaunchAt';

  final Box<dynamic> _settingsBox;

  late DateTime _firstLaunchAt;

  TrialProvider(this._settingsBox) {
    _firstLaunchAt = _readFirstLaunch();
  }

  DateTime get firstLaunchAt => _firstLaunchAt;

  DateTime get expiresAt =>
      _firstLaunchAt.add(const Duration(days: AppConstants.trialDays));

  int get daysRemaining {
    final remaining = expiresAt.difference(DateTime.now()).inDays + 1;
    return remaining < 0 ? 0 : remaining;
  }

  bool get isExpired => !DateTime.now().isBefore(expiresAt);

  bool canAddMember(int currentMemberCount) {
    return !isExpired && currentMemberCount < AppConstants.trialMemberLimit;
  }

  DateTime _readFirstLaunch() {
    final storedValue = _settingsBox.get(_firstLaunchKey) as String?;
    if (storedValue != null) {
      return DateTime.parse(storedValue);
    }

    final now = DateTime.now();
    _settingsBox.put(_firstLaunchKey, now.toIso8601String());
    return now;
  }
}
