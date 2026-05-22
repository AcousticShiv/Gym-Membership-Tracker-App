import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../providers/member_provider.dart';
import '../widgets/stat_card.dart';
import '../widgets/expiring_member_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppConstants.appName)),
      body: Consumer<MemberProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadMembers(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Stats Grid
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.5,
                  children: [
                    StatCard(
                      title: 'Total Members',
                      count: provider.totalMembers,
                      icon: Icons.people,
                      color: Colors.blue,
                      onTap: () => context.go('/'),
                    ),
                    StatCard(
                      title: 'Active',
                      count: provider.activeCount,
                      icon: Icons.check_circle,
                      color: Colors.green,
                      onTap: () => context.go('/'),
                    ),
                    StatCard(
                      title: 'Expiring Soon',
                      count: provider.expiringSoonCount,
                      icon: Icons.warning,
                      color: Colors.orange,
                      onTap: () => context.go('/'),
                    ),
                    StatCard(
                      title: 'Expired',
                      count: provider.expiredCount,
                      icon: Icons.cancel,
                      color: Colors.red,
                      onTap: () => context.go('/'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // On Trial section
                if (provider.onTrialCount > 0) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'On Trial (${provider.onTrialCount})',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      TextButton(
                        onPressed: () => context.go('/'),
                        child: const Text('View All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...provider.onTrialMembers
                      .take(3)
                      .map((member) => ExpiringMemberCard(member: member)),
                  const SizedBox(height: 16),
                ],

                // Expiring Soon section
                if (provider.expiringSoonCount > 0) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Expiring Soon (${provider.expiringSoonCount})',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      TextButton(
                        onPressed: () => context.go('/'),
                        child: const Text('View All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ...provider.expiringSoonMembers
                      .take(5)
                      .map((member) => ExpiringMemberCard(member: member)),
                ],

                // Empty state
                if (provider.totalMembers == 0)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.person_add,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No members yet',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Add your first gym member to get started',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: Colors.grey[500]),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 24),
                          FilledButton.icon(
                            onPressed: () => context.push('/add-member'),
                            icon: const Icon(Icons.add),
                            label: const Text('Add Member'),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add-member'),
        child: const Icon(Icons.person_add),
      ),
    );
  }
}
