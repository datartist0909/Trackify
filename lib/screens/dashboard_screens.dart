import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/subscription_provider.dart';
import '../utils/formatters.dart';
import '../utils/theme.dart';
import '../widgets/category_pie_chart.dart';
import '../widgets/section_header.dart';
import '../widgets/subscription_tile.dart';
import '../widgets/summary_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SubscriptionProvider>(
      builder: (context, provider, _) {
        final simulating = provider.subscriptions.any(
              (s) => provider.isSimulatedCancelled(s.id),
        );

        return RefreshIndicator(
          onRefresh: provider.loadSubscriptions,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              // Header
              const SizedBox(height: 8),
              Text(
                _greeting(),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Subscription Tracker',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 24),

              // Summary cards
              Row(
                children: [
                  Expanded(
                    child: SummaryCard(
                      label: 'Monthly spend',
                      value: Formatters.currency(provider.monthlyTotal),
                      icon: Icons.savings_outlined,
                      accent: AppColors.primary,
                      caption:
                      '≈ ${Formatters.currency(provider.yearlyTotal)} / year',
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: SummaryCard(
                      label: 'Active subs',
                      value: '${provider.activeCount}',
                      icon: Icons.auto_awesome,
                      accent: AppColors.accent,
                      caption: simulating
                          ? 'Simulating cancellations'
                          : 'All running',
                    ),
                  ),
                ],
              ),

              if (simulating) ...[
                const SizedBox(height: 16),
                _SimulationBanner(onReset: provider.clearSimulation),
              ],

              const SizedBox(height: 28),

              // Upcoming renewals
              SectionHeader(
                title: 'Upcoming renewals',
                actionLabel: provider.upcomingRenewals.isNotEmpty
                    ? '${provider.upcomingRenewals.length} in 30d'
                    : null,
                onAction: () {},
              ),
              const SizedBox(height: 12),
              if (provider.upcomingRenewals.isEmpty)
                _EmptyNote(
                  icon: Icons.event_available_outlined,
                  text: 'Nothing renews in the next 30 days. ',
                )
              else
                Column(
                  children: provider.upcomingRenewals
                      .take(5)
                      .map(
                        (s) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SubscriptionTile(
                        subscription: s,
                        simulatedCancelled:
                        provider.isSimulatedCancelled(s.id),
                        onToggleSimulate: () =>
                            provider.toggleSimulateCancel(s.id),
                      ),
                    ),
                  )
                      .toList(),
                ),

              const SizedBox(height: 28),

              // Category breakdown chart
              const SectionHeader(title: 'Spending by category'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: CategoryPieChart(data: provider.spendByCategory),
              ),
            ],
          ),
        );
      },
    );
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}

class _SimulationBanner extends StatelessWidget {
  final VoidCallback onReset;
  const _SimulationBanner({required this.onReset});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.bolt, color: AppColors.warning, size: 18),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Simulating cancellations. Totals reflect the new plan.',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          TextButton(
            onPressed: onReset,
            child: const Text(
              'Reset',
              style: TextStyle(
                color: AppColors.warning,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyNote extends StatelessWidget {
  final IconData icon;
  final String text;
  const _EmptyNote({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
