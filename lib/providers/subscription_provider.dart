import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/subscription.dart';
import '../services/subscription_service.dart';
import '../utils/demo_data.dart';

class SubscriptionProvider extends ChangeNotifier {
  final SubscriptionService _service = SubscriptionService();
  final Uuid _uuid = const Uuid();

  Future<void> loadDemoData() async {
    await _service.init();

    final existing = _service.getAll();
    if (existing.isNotEmpty) return; // don’t overwrite real data

    final demo = demoSubscriptions();

    for (var sub in demo) {
      await _service.add(sub);
    }

    _subscriptions = _service.getAll();
    notifyListeners();
  }

  List<Subscription> _subscriptions = [];
  // IDs currently being excluded from totals (used by the \"What if I cancel?\"
  // simulation). Not persisted — lives only in memory.
  final Set<String> _simulatedCancellations = <String>{};

  List<Subscription> get subscriptions => List.unmodifiable(_subscriptions);

  /// Subscriptions the user has NOT simulated as cancelled.
  List<Subscription> get activeSubscriptions => _subscriptions
      .where((s) => !_simulatedCancellations.contains(s.id))
      .toList(growable: false);

  int get activeCount => activeSubscriptions.length;

  /// Total monthly spend, normalized across billing cycles.
  double get monthlyTotal => activeSubscriptions.fold<double>(
    0.0,
        (sum, s) => sum + s.monthlyCost,
  );

  /// Total yearly projected spend.
  double get yearlyTotal => monthlyTotal * 12;

  /// Subscriptions renewing within the next 30 days (and not overdue > 30).
  List<Subscription> get upcomingRenewals {
    final list = activeSubscriptions.where((s) {
      final days = s.daysUntilRenewal();
      return days >= 0 && days <= 30;
    }).toList();
    list.sort(
          (a, b) => a.nextRenewalDate.compareTo(b.nextRenewalDate),
    );
    return list;
  }

  /// Monthly spend grouped by category — fuels the fl_chart visualizations.
  Map<String, double> get spendByCategory {
    final Map<String, double> totals = {};
    for (final s in activeSubscriptions) {
      totals.update(
        s.category,
            (v) => v + s.monthlyCost,
        ifAbsent: () => s.monthlyCost,
      );
    }
    return totals;
  }

  bool isSimulatedCancelled(String id) => _simulatedCancellations.contains(id);

  // ---------------------------------------------------------------------------
  // Data lifecycle
  // ---------------------------------------------------------------------------

  Future<void> loadSubscriptions() async {
    _subscriptions = _service.getAll();

    _subscriptions.sort(
          (a, b) => a.nextRenewalDate.compareTo(b.nextRenewalDate),
    );



    notifyListeners();
  }

  Future<void> addSubscription({
    required String name,
    required double cost,
    required BillingCycle billingCycle,
    required DateTime nextRenewalDate,
    required String category,
    String? note,
  }) async {
    final sub = Subscription(
      id: _uuid.v4(),
      name: name.trim(),
      cost: cost,
      billingCycle: billingCycle,
      nextRenewalDate: nextRenewalDate,
      category: category,
      note: (note == null || note.trim().isEmpty) ? null : note.trim(),
    );
    await _service.add(sub);
    _subscriptions.add(sub);
    _subscriptions.sort(
          (a, b) => a.nextRenewalDate.compareTo(b.nextRenewalDate),
    );

    notifyListeners();
  }

  Future<void> deleteSubscription(String id) async {
    await _service.delete(id);
    _subscriptions.removeWhere((s) => s.id == id);
    _simulatedCancellations.remove(id);
    notifyListeners();
  }

  /// Toggle the in-memory \"what if I cancel?\" flag for a subscription.
  void toggleSimulateCancel(String id) {
    if (_simulatedCancellations.contains(id)) {
      _simulatedCancellations.remove(id);
    } else {
      _simulatedCancellations.add(id);
    }
    notifyListeners();
  }

  Future<void> updateSubscription(Subscription sub) async {
    // cancel old notification

    // update in DB
    await _service.update(sub);

    final index = _subscriptions.indexWhere((s) => s.id == sub.id);
    if (index != -1) {
      _subscriptions[index] = sub;
    }

    notifyListeners();
  }

  void clearSimulation() {
    if (_simulatedCancellations.isEmpty) return;
    _simulatedCancellations.clear();
    notifyListeners();
  }
}
