import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../domain/entities/member.dart';
import '../providers/member_provider.dart';

class MemberDetailScreen extends StatelessWidget {
  final String memberId;

  const MemberDetailScreen({super.key, required this.memberId});

  @override
  Widget build(BuildContext context) {
    return Consumer<MemberProvider>(
      builder: (context, provider, child) {
        final member = provider.getMemberById(memberId);

        if (member == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Member Details')),
            body: const Center(child: Text('Member not found')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Member Details'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => context.push('/edit-member/$memberId'),
              ),
              IconButton(
                icon: const Icon(Icons.delete),
                onPressed: () => _showDeleteDialog(context, provider, member),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Status Card
              _buildStatusCard(context, member),
              const SizedBox(height: 16),

              // Member Info Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow(context, 'Name', member.name, Icons.person),
                      const Divider(),
                      _buildInfoRow(
                        context,
                        'Phone',
                        member.phone,
                        Icons.phone,
                      ),
                      const Divider(),
                      _buildInfoRow(
                        context,
                        'Join Date',
                        DateFormat('dd MMM yyyy').format(member.joinDate),
                        Icons.calendar_today,
                      ),
                      const Divider(),
                      _buildInfoRow(
                        context,
                        'Plan',
                        member.membershipPlan,
                        Icons.card_membership,
                      ),
                      if (member.expiryDate != null) ...[
                        const Divider(),
                        _buildInfoRow(
                          context,
                          'Expiry Date',
                          DateFormat('dd MMM yyyy').format(member.expiryDate!),
                          Icons.event,
                        ),
                        const Divider(),
                        _buildInfoRow(
                          context,
                          'Days Remaining',
                          '${member.daysUntilExpiry} days',
                          Icons.timer,
                        ),
                      ],
                      if (member.isOnTrial && member.trialEndDate != null) ...[
                        const Divider(),
                        _buildInfoRow(
                          context,
                          'Trial Ends',
                          DateFormat(
                            'dd MMM yyyy',
                          ).format(member.trialEndDate!),
                          Icons.event,
                        ),
                        const Divider(),
                        _buildInfoRow(
                          context,
                          'Trial Days Left',
                          '${member.daysUntilTrialEnd} days',
                          Icons.timer,
                        ),
                      ],
                      if (member.notes != null && member.notes!.isNotEmpty) ...[
                        const Divider(),
                        _buildInfoRow(
                          context,
                          'Notes',
                          member.notes!,
                          Icons.note,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              if (member.isOnTrial)
                FilledButton.icon(
                  onPressed: () =>
                      _showConvertDialog(context, provider, member),
                  icon: const Icon(Icons.upgrade),
                  label: const Text('Convert to Paid'),
                )
              else if (member.status == MemberStatus.expired ||
                  member.status == MemberStatus.expiringSoon)
                FilledButton.icon(
                  onPressed: () => _showRenewDialog(context, provider, member),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Renew Membership'),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusCard(BuildContext context, Member member) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    switch (member.status) {
      case MemberStatus.active:
        statusColor = Colors.green;
        statusText = 'Active';
        statusIcon = Icons.check_circle;
        break;
      case MemberStatus.expiringSoon:
        statusColor = Colors.orange;
        statusText = 'Expiring Soon';
        statusIcon = Icons.warning;
        break;
      case MemberStatus.expired:
        statusColor = Colors.red;
        statusText = 'Expired';
        statusIcon = Icons.cancel;
        break;
      case MemberStatus.onTrial:
        statusColor = Colors.blue;
        statusText = 'On Trial';
        statusIcon = Icons.science;
        break;
    }

    return Card(
      color: statusColor.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(statusIcon, color: statusColor, size: 40),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusText,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                if (member.isOnTrial)
                  Text(
                    '${member.daysUntilTrialEnd} days remaining',
                    style: TextStyle(color: Colors.grey[600]),
                  )
                else if (member.expiryDate != null)
                  Text(
                    '${member.daysUntilExpiry} days remaining',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                Text(value, style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    MemberProvider provider,
    Member member,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Member'),
        content: Text('Are you sure you want to delete ${member.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              provider.deleteMember(member.id);
              Navigator.pop(context);
              context.go('/');
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showConvertDialog(
    BuildContext context,
    MemberProvider provider,
    Member member,
  ) {
    String selectedPlan = 'Monthly';
    final customDaysController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Convert to Paid'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: selectedPlan,
              decoration: const InputDecoration(labelText: 'Select Plan'),
              items: AppConstants.membershipPlans.map((plan) {
                return DropdownMenuItem(value: plan, child: Text(plan));
              }).toList(),
              onChanged: (value) => selectedPlan = value ?? 'Monthly',
            ),
            if (selectedPlan == 'Custom') ...[
              const SizedBox(height: 16),
              TextField(
                controller: customDaysController,
                decoration: const InputDecoration(labelText: 'Custom Days'),
                keyboardType: TextInputType.number,
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              int? customDays;
              if (selectedPlan == 'Custom' &&
                  customDaysController.text.isNotEmpty) {
                customDays = int.tryParse(customDaysController.text);
              }
              provider.convertTrialToPaid(
                member.id,
                selectedPlan,
                DateTime.now(),
                customDays,
              );
              Navigator.pop(context);
            },
            child: const Text('Convert'),
          ),
        ],
      ),
    );
  }

  void _showRenewDialog(
    BuildContext context,
    MemberProvider provider,
    Member member,
  ) {
    String selectedPlan = member.membershipPlan;
    final customDaysController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Renew Membership'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: selectedPlan,
              decoration: const InputDecoration(labelText: 'Select Plan'),
              items: AppConstants.membershipPlans.map((plan) {
                return DropdownMenuItem(value: plan, child: Text(plan));
              }).toList(),
              onChanged: (value) => selectedPlan = value ?? 'Monthly',
            ),
            if (selectedPlan == 'Custom') ...[
              const SizedBox(height: 16),
              TextField(
                controller: customDaysController,
                decoration: const InputDecoration(labelText: 'Custom Days'),
                keyboardType: TextInputType.number,
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              int? customDays;
              if (selectedPlan == 'Custom' &&
                  customDaysController.text.isNotEmpty) {
                customDays = int.tryParse(customDaysController.text);
              }
              provider.renewMembership(member.id, selectedPlan, customDays);
              Navigator.pop(context);
            },
            child: const Text('Renew'),
          ),
        ],
      ),
    );
  }
}
