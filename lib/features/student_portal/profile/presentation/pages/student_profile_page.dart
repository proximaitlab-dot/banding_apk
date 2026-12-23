import 'package:flutter/material.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';

class StudentProfilePage extends StatelessWidget {
  const StudentProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
      appBar: AppBar(title: const Text('Student Profile')),
      body: const Center(child: Text('Profile Page')),
    );
  }
}
