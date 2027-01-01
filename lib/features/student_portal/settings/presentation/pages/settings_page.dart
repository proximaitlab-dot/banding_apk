import 'package:flutter/material.dart';
import '../../../../../core/widgets/app_drawer.dart';
import '../../../../../core/branding/app_branding.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../core/i18n/app_lang.dart';
import '../../../../../core/theme/colors.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import '../../../../../core/widgets/blue_app_bar.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String get _lang => appLang.value;

  Future<void> _setLang(String code) async {
    await setAppLang(code);
    if (mounted) setState(() {});
  }

  String get _langLabel => _lang == 'en' ? 'English' : 'বাংলা';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      backgroundColor: AppColors.background,
      appBar: blueAppBar(context, tr('settings')),
      bottomNavigationBar: const AppBottomNav(currentIndex: -1),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _row(
            icon: Icons.lock_outline_rounded,
            color: AppColors.primary,
            title: tr('change_password'),
            onTap: () => _soon(context),
          ),
          _row(
            icon: Icons.notifications_none_rounded,
            color: AppColors.orange,
            title: tr('notification_settings'),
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
            title: tr('about'),
            onTap: () => _about(context),
          ),
          _row(
            icon: Icons.call_outlined,
            color: AppColors.green,
            title: tr('contact_us'),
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
                child: Text(tr('cancel')),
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
                child: Text(tr('save')),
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
      SnackBar(content: Text(tr('coming_soon'))),
    );
  }

  void _about(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 32),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 74,
                  height: 74,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 74,
                    height: 74,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(Icons.school_rounded,
                        color: AppColors.primary, size: 36),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppBranding.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                'Student Portal',
                style: TextStyle(fontSize: 13, color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              Divider(color: AppColors.line, height: 1),
              const SizedBox(height: 16),
              Text(
                AppBranding.tagline,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 13.5, color: AppColors.ink, height: 1.4),
              ),
              const SizedBox(height: 14),
              Text(
                'A Product of ${AppBranding.poweredBy}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    textStyle: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  child: Text(tr('close')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _contact(BuildContext context) async {
    final uri = Uri.parse('mailto:support@coachingsheba.com');
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }
}
