import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../../../../core/di/injection_container.dart';
import '../../../../../core/i18n/app_lang.dart';
import '../../../../../core/theme/colors.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import '../../../../../core/widgets/app_drawer.dart';
import '../../../../../core/widgets/app_error_view.dart';
import '../../../../../core/widgets/blue_app_bar.dart';
import '../../../../auth/data/datasources/auth_local_data_source.dart';

class AdmitCardPage extends StatefulWidget {
  const AdmitCardPage({super.key});

  @override
  State<AdmitCardPage> createState() => _AdmitCardPageState();
}

class _AdmitCardPageState extends State<AdmitCardPage> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final token = await sl<AuthLocalDataSource>().getLastToken();
    final res = await sl<Dio>().get(
      'v1/student/admit-cards',
      options: Options(headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      }),
    );
    final data = res.data;
    if (data is Map && data['admit_cards'] is List) {
      return (data['admit_cards'] as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return [];
  }

  void _retry() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(),
      backgroundColor: AppColors.background,
      appBar: blueAppBar(context, tr('admit_card')),
      bottomNavigationBar: const AppBottomNav(currentIndex: -1),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return AppErrorView(message: snap.error.toString(), onRetry: _retry);
          }
          final cards = snap.data ?? [];
          if (cards.isEmpty) return _empty();
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            itemCount: cards.length,
            separatorBuilder: (_, __) => const SizedBox(height: 14),
            itemBuilder: (_, i) => _AdmitCard(data: cards[i]),
          );
        },
      ),
    );
  }

  Widget _empty() => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.10),
                  shape: BoxShape.circle),
              child: const Icon(Icons.badge_outlined,
                  color: AppColors.primary, size: 40),
            ),
            const SizedBox(height: 16),
            Text(tr('no_admit_card'),
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink)),
          ],
        ),
      );
}

class _AdmitCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _AdmitCard({required this.data});

  String _s(String k) => (data[k] ?? '').toString();

  @override
  Widget build(BuildContext context) {
    final rules = (data['rules'] is List)
        ? (data['rules'] as List).map((e) => e.toString()).toList()
        : <String>[];
    final logo = _s('institute_logo');
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // header
          Container(
            decoration: const BoxDecoration(gradient: AppColors.heroGradient),
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: logo.isNotEmpty
                      ? Image.network(logo,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                              Icons.school_rounded,
                              color: AppColors.primary))
                      : const Icon(Icons.school_rounded,
                          color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_s('institute_name'),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(tr('admit_card').toUpperCase(),
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 11,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // body
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_s('exam_name'),
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink)),
                if (_s('category').isNotEmpty || _s('subject_name').isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    [_s('category'), _s('subject_name')]
                        .where((e) => e.isNotEmpty)
                        .join(' • '),
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.muted),
                  ),
                ],
                const SizedBox(height: 12),
                _kv('Admit No', _s('admit_no'), strong: true),
                _kv('Name', _s('student_name')),
                _kv('Reg. ID', _s('student_registration_id')),
                _kv('Class', _s('class_name')),
                _kv('Batch', _s('batch_name')),
                if (_s('exam_date').isNotEmpty)
                  _kv('Date', _s('exam_date').split('T').first),
                if (_s('exam_time').isNotEmpty) _kv('Time', _s('exam_time')),
                if (rules.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  const Divider(height: 1, color: AppColors.line),
                  const SizedBox(height: 10),
                  const Text('Instructions',
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink)),
                  const SizedBox(height: 6),
                  ...rules.map((r) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('•  ',
                                style: TextStyle(color: AppColors.muted)),
                            Expanded(
                              child: Text(r,
                                  style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.muted,
                                      height: 1.4)),
                            ),
                          ],
                        ),
                      )),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kv(String k, String v, {bool strong = false}) {
    if (v.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 82,
            child: Text(k,
                style: const TextStyle(
                    fontSize: 12, color: AppColors.muted)),
          ),
          Expanded(
            child: Text(v,
                style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
                    color: strong ? AppColors.primary : AppColors.ink)),
          ),
        ],
      ),
    );
  }
}
