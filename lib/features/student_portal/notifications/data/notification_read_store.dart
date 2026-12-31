import 'package:shared_preferences/shared_preferences.dart';

/// নোটিফিকেশন/নোটিশ লোকালি "পড়া" হিসেবে মার্ক রাখে।
/// সার্ভার read_status না দিলেও — ছাত্র দেখলে badge count কমবে।
class NotificationReadStore {
  static const String _key = 'read_notification_ids';

  static Future<Set<int>> getRead() async {
    try {
      final p = await SharedPreferences.getInstance();
      return (p.getStringList(_key) ?? [])
          .map(int.tryParse)
          .whereType<int>()
          .toSet();
    } catch (_) {
      return <int>{};
    }
  }

  static Future<void> markRead(Iterable<int> ids) async {
    try {
      final p = await SharedPreferences.getInstance();
      final cur = (p.getStringList(_key) ?? []).toSet();
      cur.addAll(ids.map((e) => e.toString()));
      await p.setStringList(_key, cur.toList());
    } catch (_) {}
  }
}
