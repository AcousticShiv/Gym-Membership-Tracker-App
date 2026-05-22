import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/member.dart';

class ExpiringMemberCard extends StatelessWidget {
  final Member member;

  const ExpiringMemberCard({super.key, required this.member});

  @override
  Widget build(BuildContext context) {
    final isTrial = member.isOnTrial;
    final daysLeft =
        isTrial ? member.daysUntilTrialEnd ?? 0 : member.daysUntilExpiry ?? 0;

    Color statusColor;
    if (isTrial) {
      statusColor = Colors.blue;
    } else if (daysLeft <= 3) {
      statusColor = Colors.red;
    } else {
      statusColor = Colors.orange;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: statusColor.withOpacity(0.2),
          child: Icon(
            isTrial ? Icons.science : Icons.warning,
            color: statusColor,
          ),
        ),
        title: Text(member.name),
        subtitle: Text(
          isTrial
              ? 'Trial ends in $daysLeft days'
              : 'Expires in $daysLeft days (${DateFormat('dd MMM').format(member.expiryDate!)})',
          style: TextStyle(color: statusColor),
        ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
