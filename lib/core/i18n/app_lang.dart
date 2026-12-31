import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// অ্যাপের ভাষা (bn/en) — গ্লোবাল notifier.
/// Settings থেকে বদলালে পুরো অ্যাপ rebuild হয়ে nav/label বদলায়।
final ValueNotifier<String> appLang = ValueNotifier<String>('bn');

const String kLangPrefKey = 'app_lang';

Future<void> loadAppLang() async {
  try {
    final p = await SharedPreferences.getInstance();
    appLang.value = p.getString(kLangPrefKey) ?? 'bn';
  } catch (_) {}
}

Future<void> setAppLang(String code) async {
  appLang.value = code;
  try {
    final p = await SharedPreferences.getInstance();
    await p.setString(kLangPrefKey, code);
  } catch (_) {}
}

/// মূল navigation/label-এর অনুবাদ। নতুন key এখানে যোগ করা যাবে।
const Map<String, Map<String, String>> _dict = {
  'bn': {
    'dashboard': 'ড্যাশবোর্ড',
    'profile': 'প্রোফাইল',
    'live_class': 'লাইভ ক্লাস',
    'recorded_class': 'রেকর্ডেড ক্লাস',
    'class_content': 'ক্লাস কনটেন্ট',
    'routine': 'রুটিন',
    'attendance': 'অ্যাটেন্ডেন্স',
    'result': 'রেজাল্ট',
    'homework': 'হোমওয়ার্ক',
    'task_report': 'টাস্ক রিপোর্ট',
    'payment': 'পেমেন্ট',
    'settings': 'সেটিংস',
    'logout': 'লগ আউট',
    'home': 'হোম',
    'attend_short': 'অ্যাটেন্ডেন্স',
    'student_portal': 'স্টুডেন্ট পোর্টাল',
  },
  'en': {
    'dashboard': 'Dashboard',
    'profile': 'Profile',
    'live_class': 'Live Class',
    'recorded_class': 'Recorded Class',
    'class_content': 'Class Content',
    'routine': 'Routine',
    'attendance': 'Attendance',
    'result': 'Result',
    'homework': 'Homework',
    'task_report': 'Task Report',
    'payment': 'Payment',
    'settings': 'Settings',
    'logout': 'Logout',
    'home': 'Home',
    'attend_short': 'Attendance',
    'student_portal': 'Student Portal',
  },
};

String tr(String key) {
  final m = _dict[appLang.value] ?? _dict['bn']!;
  return m[key] ?? key;
}
