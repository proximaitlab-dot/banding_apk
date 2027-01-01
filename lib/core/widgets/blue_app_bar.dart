import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/colors.dart';

/// রেফারেন্স ডিজাইনের নীল অ্যাপ-বার।
/// উপরে-বাঁয়ে ব্যাক নয় — menu (hamburger) যেটা drawer খোলে।
/// (menu কাজ করতে Scaffold-এ `drawer: const AppDrawer()` থাকতে হবে।)
PreferredSizeWidget blueAppBar(
  BuildContext context,
  String title, {
  List<Widget>? actions,
  bool showBack = true, // পিছিয়ে-সামঞ্জস্যের জন্য রাখা; এখন menu-ই দেখায়
}) {
  return AppBar(
    backgroundColor: AppColors.primary,
    foregroundColor: Colors.white,
    elevation: 0,
    centerTitle: true,
    systemOverlayStyle: SystemUiOverlayStyle.light,
    title: Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white),
    ),
    leading: Builder(
      builder: (ctx) => IconButton(
        icon: const Icon(Icons.menu_rounded, color: Colors.white),
        onPressed: () {
          final scaffold = Scaffold.maybeOf(ctx);
          if (scaffold?.hasDrawer ?? false) {
            scaffold!.openDrawer();
          } else {
            Navigator.of(ctx).maybePop();
          }
        },
      ),
    ),
    actions: actions,
  );
}
