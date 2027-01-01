import 'package:flutter/material.dart';
import '../../../../../core/widgets/app_drawer.dart';
import '../../../../../core/i18n/app_lang.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import '../../../../../core/widgets/blue_app_bar.dart';

class StudentProfilePage extends StatelessWidget {
  const StudentProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
      appBar: blueAppBar(context, tr('student_profile')),
      body: Center(child: Text(tr('profile_page'))),
    );
  }
}
