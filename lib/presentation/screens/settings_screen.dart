import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/member.dart';
import '../providers/member_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/trial_provider.dart';
import '../../services/backup_service.dart';
import '../../services/notification_service.dart';
import '../../core/constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const _SectionHeader(title: 'Notifications'),
          Consumer<SettingsProvider>(
            builder: (context, settings, child) {
              return Column(
                children: [
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications),
                    title: const Text('Membership Reminders'),
                    subtitle: const Text(
                      'Get notified before memberships expire',
                    ),
                    value: settings.remindersEnabled,
                    onChanged: (value) async {
                      await settings.setRemindersEnabled(value);
                      if (!value) {
                        await NotificationService().cancelAllNotifications();
                      }
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              value
                                  ? 'Membership reminders turned on'
                                  : 'Membership reminders turned off',
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  ListTile(
                    enabled: settings.remindersEnabled,
                    leading: const Icon(Icons.timer),
                    title: const Text('Reminder Days'),
                    subtitle: Text(settings.reminderDaysLabel),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: settings.remindersEnabled
                        ? () => _showReminderDaysDialog(context)
                        : null,
                  ),
                ],
              );
            },
          ),
          const Divider(),
          const _SectionHeader(title: 'Data'),
          ListTile(
            leading: const Icon(Icons.backup),
            title: const Text('Backup Data'),
            subtitle: const Text('Export your members data'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _backupData(context),
          ),
          ListTile(
            leading: const Icon(Icons.restore),
            title: const Text('Restore Data'),
            subtitle: const Text('Import from backup'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _restoreData(context),
          ),
          const Divider(),
          const _SectionHeader(title: 'About'),
          Consumer<TrialProvider>(
            builder: (context, trial, child) {
              return ListTile(
                leading: const Icon(Icons.workspace_premium),
                title: const Text('Trial Version'),
                subtitle: Text(
                  '${trial.daysRemaining} days left • '
                  '${AppConstants.trialMemberLimit} member limit',
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('App Version'),
            subtitle: const Text('1.0.0'),
          ),
          const ListTile(
            leading: Icon(Icons.fitness_center),
            title: Text('Developed by Shiv 💪🏋️‍♂️🔥'),
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever),
            title: const Text('Clear All Data'),
            subtitle: const Text('Delete all members permanently'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showClearDataDialog(context),
          ),
        ],
      ),
    );
  }

  Future<void> _backupData(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final members = context.read<MemberProvider>().allMembers;

    try {
      final path = await BackupService().saveBackup(members);
      if (path == null) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Backup cancelled')),
        );
        return;
      }

      messenger.showSnackBar(
        SnackBar(content: Text('Backup saved (${members.length} members)')),
      );
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text('Backup failed: $error')));
    }
  }

  Future<void> _restoreData(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);

    try {
      final members = await BackupService().pickAndReadBackup();
      if (members == null) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Restore cancelled')),
        );
        return;
      }

      if (!context.mounted) return;

      if (members.length > AppConstants.trialMemberLimit) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Trial restore supports up to 20 members. Contact Shiv for full version.',
            ),
          ),
        );
        return;
      }

      final confirmed = await _confirmRestore(context, members);
      if (!confirmed || !context.mounted) return;

      await context.read<MemberProvider>().replaceAllMembers(members);
      await NotificationService().cancelAllNotifications();

      if (context.mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text('Restored ${members.length} members')),
        );
      }
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text('Restore failed: $error')));
    }
  }

  Future<bool> _confirmRestore(
    BuildContext context,
    List<Member> members,
  ) async {
    final currentCount = context.read<MemberProvider>().totalMembers;

    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Restore Backup'),
            content: Text(
              'This will replace your current $currentCount members with '
              '${members.length} members from the backup file.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Restore'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _showReminderDaysDialog(BuildContext context) async {
    final settings = context.read<SettingsProvider>();
    final selectedDays = settings.reminderDays.toSet();

    final result = await showDialog<List<int>>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Reminder Days'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: AppConstants.availableReminderDays.map((day) {
                  return CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('$day days before expiry'),
                    value: selectedDays.contains(day),
                    onChanged: (checked) {
                      setDialogState(() {
                        if (checked == true) {
                          selectedDays.add(day);
                        } else {
                          selectedDays.remove(day);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: selectedDays.isEmpty
                      ? null
                      : () => Navigator.pop(
                            context,
                            selectedDays.toList()..sort(),
                          ),
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == null) return;

    await settings.setReminderDays(result);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Reminder days updated')));
    }
  }

  void _showClearDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'This will permanently delete all members and cannot be undone. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              await context.read<MemberProvider>().clearAllMembers();
              await NotificationService().cancelAllNotifications();
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('All data cleared')),
                );
              }
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }
}
