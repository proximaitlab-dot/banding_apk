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
    // nav / drawer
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
    // grid
    'my_courses': 'আমার কোর্স',
    'recorded': 'রেকর্ডেড',
    'results': 'রেজাল্ট',
    'notices': 'নোটিশ',
    // dashboard
    'see_all': 'সব দেখুন',
    'todays_class': 'আজকের ক্লাস',
    'class_label': 'ক্লাস',
    'batch_label': 'ব্যাচ',
    'institute_label': 'ইনস্টিটিউট',
    'upcoming_classes': 'আসন্ন ক্লাস',
    'upcoming': 'আসন্ন',
    'view_details': 'বিস্তারিত দেখুন',
    // titles
    'my_profile': 'আমার প্রোফাইল',
    'edit_profile': 'প্রোফাইল এডিট',
    'result_details': 'রেজাল্ট বিস্তারিত',
    'exam_result': 'পরীক্ষার ফলাফল',
    'online_exam': 'অনলাইন পরীক্ষা',
    'class_task_report': 'ক্লাস টাস্ক রিপোর্ট',
    'student_profile': 'স্টুডেন্ট প্রোফাইল',
    'profile_page': 'প্রোফাইল পেজ',
    // common
    'try_again': 'আবার চেষ্টা করুন',
    'load_failed': 'লোড করা যায়নি',
    'try_later': 'একটু পরে আবার চেষ্টা করুন',
    'retry': 'পুনরায়',
    'cancel': 'বাতিল',
    'save': 'সেভ',
    'close': 'বন্ধ',
    'start': 'শুরু',
    'download': 'ডাউনলোড',
    'coming_soon': 'শীঘ্রই আসছে',
    'add_money': 'টাকা যোগ করুন',
    'your_balance': 'আপনার ব্যালেন্স',
    'select_payment_method': 'পেমেন্ট মেথড বেছে নিন',
    'transaction_history': 'লেনদেনের ইতিহাস',
    'no_transactions': 'কোনো লেনদেন নেই',
    'history': 'ইতিহাস',
    'reports': 'রিপোর্ট',
    'present': 'উপস্থিত',
    'attendance_rate': 'উপস্থিতির হার',
    'no_attendance': 'এই মাসে কোনো উপস্থিতি নেই',
    'no_live_class': 'কোনো লাইভ ক্লাস নেই',
    'no_schedules': 'কোনো রুটিন পাওয়া যায়নি',
    'no_result': 'কোনো ফলাফল পাওয়া যায়নি',
    'no_notices': 'কোনো নোটিশ নেই',
    'no_courses': 'কোনো কোর্স নেই',
    'no_video_link': 'কোনো ভিডিও লিংক নেই।',
    'no_file_open': 'খোলার মতো কোনো ফাইল নেই।',
    'available_exams': 'উপলব্ধ পরীক্ষা',
    'no_exams': 'কোনো পরীক্ষা নেই',
    'live_exam': 'লাইভ পরীক্ষা',
    'take_exam_instant': 'পরীক্ষা দিয়ে সাথে সাথে ফলাফল দেখুন',
    'grade': 'গ্রেড',
    'due': 'শেষ তারিখ',
    'upload_profile_picture': 'প্রোফাইল ছবি আপলোড',
    'change_password': 'পাসওয়ার্ড পরিবর্তন',
    'notification_settings': 'নোটিফিকেশন সেটিংস',
    'language': 'ভাষা',
    'about': 'CoachingSheba সম্পর্কে',
    'contact_us': 'যোগাযোগ',
    'profile_loaded_fail': 'প্রোফাইল এখনো লোড হয়নি',
    'profile_updated': 'প্রোফাইল সফলভাবে আপডেট হয়েছে',
    'image_failed': 'নির্বাচিত ছবি প্রসেস করা যায়নি',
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
    'my_courses': 'My Courses',
    'recorded': 'Recorded',
    'results': 'Results',
    'notices': 'Notices',
    'see_all': 'See All',
    'todays_class': "Today's Class",
    'class_label': 'Class',
    'batch_label': 'Batch',
    'institute_label': 'Institute',
    'upcoming_classes': 'Upcoming Classes',
    'upcoming': 'Upcoming',
    'view_details': 'View Details',
    'my_profile': 'My Profile',
    'edit_profile': 'Edit Student Profile',
    'result_details': 'Result Details',
    'exam_result': 'Exam Result',
    'online_exam': 'Online Exam',
    'class_task_report': 'Class Task Report',
    'student_profile': 'Student Profile',
    'profile_page': 'Profile Page',
    'try_again': 'Try Again',
    'load_failed': "Couldn't load",
    'try_later': 'Please try again in a moment',
    'retry': 'Retry',
    'cancel': 'Cancel',
    'save': 'Save',
    'close': 'Close',
    'start': 'Start',
    'download': 'Download',
    'coming_soon': 'Coming soon',
    'add_money': 'Add Money',
    'your_balance': 'Your Balance',
    'select_payment_method': 'Select Payment Method',
    'transaction_history': 'Transaction History',
    'no_transactions': 'No transactions yet',
    'history': 'History',
    'reports': 'Reports',
    'present': 'Present',
    'attendance_rate': 'Attendance Rate',
    'no_attendance': 'No attendance record this month',
    'no_live_class': 'No live class available',
    'no_schedules': 'No schedules found',
    'no_result': 'No result found',
    'no_notices': 'No notices yet',
    'no_courses': 'No courses',
    'no_video_link': 'No video link.',
    'no_file_open': 'No file to open.',
    'available_exams': 'Available Exams',
    'no_exams': 'No exams available',
    'live_exam': 'Live Exam',
    'take_exam_instant': 'Take the exam and see result instantly',
    'grade': 'Grade',
    'due': 'Due',
    'upload_profile_picture': 'Upload Profile Picture',
    'change_password': 'Change Password',
    'notification_settings': 'Notification Settings',
    'language': 'Language',
    'about': 'About CoachingSheba',
    'contact_us': 'Contact Us',
    'profile_loaded_fail': 'Profile is not loaded yet',
    'profile_updated': 'Profile updated successfully',
    'image_failed': 'Failed to process selected image',
  },
};

String tr(String key) {
  final m = _dict[appLang.value] ?? _dict['bn']!;
  return m[key] ?? key;
}
