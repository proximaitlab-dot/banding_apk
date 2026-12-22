import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/colors.dart';
import 'app_back_button.dart';

/// রেফারেন্স ডিজাইনের নীল অ্যাপ-বার (সাদা টাইটেল + ব্যাক + optional actions)।
PreferredSizeWidget blueAppBar(
  BuildContext context,
  String title, {
  List<Widget>? actions,
  bool showBack = true,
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
    leading: showBack
        ? IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white),
            onPressed: () => AppBackButton.handle(context),
          )
        : null,
    actions: actions,
  );
}
