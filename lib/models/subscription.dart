import 'package:hive/hive.dart';

/// Billing frequency for a subscription.
enum BillingCycle { weekly, monthly, yearly }

extension BillingCycleX on BillingCycle {
  String get label {
    switch (this) {
      case BillingCycle.weekly:
        return 'Weekly';
      case BillingCycle.monthly:
        return 'Monthly';
      case BillingCycle.yearly:
        return 'Yearly';
    }
  }

  /// Converts the subscription cost to an equivalent monthly value so the
  /// dashboard can aggregate across cycles consistently.
  double monthlyEquivalent(double cost) {
    switch (this) {
      case BillingCycle.weekly:
        return cost * 52 / 12;
      case BillingCycle.monthly:
        return cost;
      case BillingCycle.yearly:
        return cost / 12;
    }
  }
}

/// Core subscription entity persisted in Hive.
class Subscription {
  final String id;
  final String name;
  final double cost;
  final BillingCycle billingCycle;
  final DateTime nextRenewalDate;
  final String category;
  final String? note;

  const Subscription({
    required this.id,
    required this.name,
    required this.cost,
    required this.billingCycle,
    required this.nextRenewalDate,
    required this.category,
    this.note,
  });

  /// Returns a normalized monthly cost regardless of the billing cycle.
  double get monthlyCost => billingCycle.monthlyEquivalent(cost);

  /// Days remaining until the next renewal (can be negative if overdue).
  int daysUntilRenewal() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final renewal = DateTime(
      nextRenewalDate.year,
      nextRenewalDate.month,
      nextRenewalDate.day,
    );
    return renewal.difference(today).inDays;
  }

  Subscription copyWith({
    String? id,
    String? name,
    double? cost,
    BillingCycle? billingCycle,
    DateTime? nextRenewalDate,
    String? category,
    String? note,
  }) {
    return Subscription(
      id: id ?? this.id,
      name: name ?? this.name,
      cost: cost ?? this.cost,
      billingCycle: billingCycle ?? this.billingCycle,
      nextRenewalDate: nextRenewalDate ?? this.nextRenewalDate,
      category: category ?? this.category,
      note: note ?? this.note,
    );
  }
}

/// Hand-written TypeAdapter so we don't need build_runner.
class SubscriptionAdapter extends TypeAdapter<Subscription> {
  @override
  final int typeId = 1;

  @override
  Subscription read(BinaryReader reader) {
    final fields = <int, dynamic>{
      for (var i = 0; i < reader.readByte(); i++) reader.readByte(): reader.read(),
    };
    return Subscription(
      id: fields[0] as String,
      name: fields[1] as String,
      cost: fields[2] as double,
      billingCycle: BillingCycle.values[fields[3] as int],
      nextRenewalDate: fields[4] as DateTime,
      category: fields[5] as String,
      note: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Subscription obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.cost)
      ..writeByte(3)
      ..write(obj.billingCycle.index)
      ..writeByte(4)
      ..write(obj.nextRenewalDate)
      ..writeByte(5)
      ..write(obj.category)
      ..writeByte(6)
      ..write(obj.note);
  }
}
