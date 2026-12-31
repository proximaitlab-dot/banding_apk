import 'package:flutter/material.dart';
import '../../../../../core/i18n/app_lang.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';

class StudentProfilePage extends StatelessWidget {
  const StudentProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
      appBar: AppBar(title: Text(tr('student_profile'))),
      body: Center(child: Text(tr('profile_page'))),
    );
  }
}
