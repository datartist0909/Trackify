import '../models/subscription.dart';

List<Subscription> demoSubscriptions() {
  return [
    Subscription(
      id: '1',
      name: 'Netflix',
      cost: 499,
      billingCycle: BillingCycle.monthly,
      nextRenewalDate: DateTime.now().add(const Duration(days: 5)),
      category: 'Entertainment',
    ),
    Subscription(
      id: '2',
      name: 'Spotify',
      cost: 119,
      billingCycle: BillingCycle.monthly,
      nextRenewalDate: DateTime.now().add(const Duration(days: 2)),
      category: 'Music',
    ),
    Subscription(
      id: '3',
      name: 'Gym',
      cost: 6000,
      billingCycle: BillingCycle.yearly,
      nextRenewalDate: DateTime.now().add(const Duration(days: 15)),
      category: 'Health & Fitness',
    ),
    Subscription(
      id: '4',
      name: 'Google Drive',
      cost: 130,
      billingCycle: BillingCycle.monthly,
      nextRenewalDate: DateTime.now().add(const Duration(days: 25)),
      category: 'Cloud & Storage',
    ),
    Subscription(
      id: '5',
      name: 'Amazon Prime',
      cost: 1499,
      billingCycle: BillingCycle.yearly,
      nextRenewalDate: DateTime.now().add(const Duration(days: 40)),
      category: 'Entertainment',
    ),
  ];
}