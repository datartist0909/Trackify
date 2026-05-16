import 'package:hive/hive.dart';

class HiveService {
  static const String subscriptionBoxName = 'subscriptions';

  /// Generic method to open a Hive box
  Future<Box<T>> openBox<T>(String name) async {
    if (!Hive.isBoxOpen(name)) {
      return await Hive.openBox<T>(name);
    }
    return Hive.box<T>(name);
  }

  /// Get already opened box
  Box<T> getBox<T>(String name) {
    return Hive.box<T>(name);
  }

  /// Clear a box (useful for debugging/reset)
  Future<void> clearBox(String name) async {
    final box = Hive.box(name);
    await box.clear();
  }
}