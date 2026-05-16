import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/subscription_provider.dart';
import '../widgets/subscription_tile.dart';
import 'edit_subscription_screen.dart';

class SubscriptionsScreen extends StatelessWidget {
  const SubscriptionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<SubscriptionProvider>(
      builder: (context, provider, _) {
        final subs = provider.subscriptions;

        if (subs.isEmpty) {
          return const Center(child: Text("No subscriptions"));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: subs.length,
          itemBuilder: (context, index) {
            final s = subs[index];

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Dismissible(
                key: Key(s.id),

                direction: DismissDirection.endToStart,

                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),

                onDismissed: (_) {
                  provider.deleteSubscription(s.id);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("${s.name} deleted"),
                      action: SnackBarAction(
                        label: "UNDO",
                        onPressed: () {
                          provider.addSubscription(
                            name: s.name,
                            cost: s.cost,
                            billingCycle: s.billingCycle,
                            nextRenewalDate: s.nextRenewalDate,
                            category: s.category,
                            note: s.note,
                          );
                        },
                      ),
                    ),
                  );
                },

                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            EditSubscriptionScreen(subscription: s),
                      ),
                    );
                  },

                  child: SubscriptionTile(
                    subscription: s,
                    simulatedCancelled:
                    provider.isSimulatedCancelled(s.id),
                    onToggleSimulate: () =>
                        provider.toggleSimulateCancel(s.id),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}