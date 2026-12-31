import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/theme/colors.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import '../../../../../core/widgets/blue_app_bar.dart';

const String kLangPrefKey = 'app_lang';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _lang = 'bn';

  @override
  void initState() {
    super.initState();
    _loadLang();
  }

  Future<void> _loadLang() async {
    try {
      final p = await SharedPreferences.getInstance();
      final v = p.getString(kLangPrefKey) ?? 'bn';
      if (mounted) setState(() => _lang = v);
    } catch (_) {}
  }

  Future<void> _setLang(String code) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(kLangPrefKey, code);
    } catch (_) {}
    if (mounted) setState(() => _lang = code);
  }

  String get _langLabel => _lang == 'en' ? 'English' : 'বাংলা';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: blueAppBar(context, 'Settings'),
      bottomNavigationBar: const AppBottomNav(currentIndex: -1),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _row(
            icon: Icons.lock_outline_rounded,
            color: AppColors.primary,
            title: 'Change Password',
            onTap: () => _soon(context),
          ),
          _row(
            icon: Icons.notifications_none_rounded,
            color: AppColors.orange,
            title: 'Notification Settings',
            onTap: () => _soon(context),
          ),
          _row(
            icon: Icons.language_rounded,
            color: AppColors.teal,
            title: 'Language',
            trailingText: _langLabel,
            onTap: _openLangDialog,
          ),
          _row(
            icon: Icons.info_outline_rounded,
            color: AppColors.purple,
            title: 'About CoachingSheba',
            onTap: () => _about(context),
          ),
          _row(
            icon: Icons.call_outlined,
            color: AppColors.green,
            title: 'Contact Us',
            onTap: () => _contact(context),
          ),
        ],
      ),
    );
  }

  void _openLangDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        String sel = _lang;
        return StatefulBuilder(
          builder: (ctx, setD) => AlertDialog(
            title: const Text('Language / ভাষা'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RadioListTile<String>(
                  value: 'bn',
                  groupValue: sel,
                  activeColor: AppColors.primary,
                  title: const Text('বাংলা'),
                  onChanged: (v) => setD(() => sel = v!),
                ),
                RadioListTile<String>(
                  value: 'en',
                  groupValue: sel,
                  activeColor: AppColors.primary,
                  title: const Text('English'),
                  onChanged: (v) => setD(() => sel = v!),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _setLang(sel);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(sel == 'en'
                          ? 'Language set to English'
                          : 'ভাষা বাংলা নির্বাচন করা হয়েছে'),
                    ),
                  );
                },
                child: const Text('Save'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _row({
    required IconData icon,
    required Color color,
    required String title,
    String? trailingText,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      color: color.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(11)),
                  child: Icon(icon, color: color, size: 21),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink)),
                ),
                if (trailingText != null) ...[
                  Text(trailingText,
                      style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary)),
                  const SizedBox(width: 6),
                ],
                const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _soon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('শীঘ্রই আসছে')),
    );
  }

  void _about(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'CoachingSheba',
      applicationVersion: 'Student Portal',
      applicationLegalese: 'A Product of Proxima IT Lab',
      children: const [
        SizedBox(height: 10),
        Text('স্মার্ট কোচিং এর স্মার্ট সমাধান।'),
      ],
    );
  }

  Future<void> _contact(BuildContext context) async {
    final uri = Uri.parse('mailto:support@coachingsheba.com');
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }
}
