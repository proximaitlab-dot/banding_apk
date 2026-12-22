import 'package:flutter/material.dart';
import 'package:coachingsheba/core/widgets/app_drawer.dart';
import 'package:coachingsheba/core/widgets/app_bottom_nav.dart';
import 'package:coachingsheba/core/widgets/header_widget.dart';

class CustomScaffold extends StatelessWidget {
  final Widget body;
  final String? title;
  final List<Widget>? actions;
  final List<Widget>? drawerItems;
  final bool showAppBar;
  final bool showDrawer;
  final Widget? floatingActionButton;

  const CustomScaffold({
    super.key,
    required this.body,
    this.title,
    this.actions,
    this.drawerItems,
    this.showAppBar = true,
    this.showDrawer = true,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: showAppBar
          ? HeaderWidget(title: title, actions: actions) as PreferredSizeWidget
          : null,

      // Drawer তখনই দেখাবে যদি showDrawer true হয় এবং আইটেম থাকে
      drawer: showDrawer ? AppDrawer(menuItems: drawerItems) : null,

      body: SafeArea(child: body),

      floatingActionButton: floatingActionButton,

      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
    );
  }
}
