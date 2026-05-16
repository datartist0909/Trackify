import 'package:hive/hive.dart';
import '../models/subscription.dart';

class SubscriptionService {
  late Box<Subscription> _box;

  Future<void> update(Subscription sub) async {
    await _box.put(sub.id, sub);
  }

  Future<void> init() async {
    _box = await Hive.openBox<Subscription>('subscriptions');
  }

  List<Subscription> getAll() {
    return _box.values.toList();
  }

  Future<void> add(Subscription sub) async {
    await _box.put(sub.id, sub);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}