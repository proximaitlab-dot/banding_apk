import 'package:flutter/material.dart';
import '../../../../../core/i18n/app_lang.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../core/webview/in_app_viewer_page.dart';

import '../../../../../core/di/injection_container.dart';
import '../../../../../core/theme/colors.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import '../../../../../core/widgets/blue_app_bar.dart';
import '../../domain/entities/class_content_item.dart';
import '../bloc/class_content_bloc.dart';
import '../bloc/class_content_event.dart';
import '../bloc/class_content_state.dart';

class ClassContentPage extends StatelessWidget {
  const ClassContentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ClassContentBloc>()..add(LoadClassContents()),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: blueAppBar(context, tr('class_content')),
        body: const _ClassContentView(),
        bottomNavigationBar: const AppBottomNav(currentIndex: -1),
      ),
    );
  }
}

class _ClassContentView extends StatelessWidget {
  const _ClassContentView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClassContentBloc, ClassContentState>(
      builder: (context, state) {
        if (state is ClassContentLoading || state is ClassContentInitial) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is ClassContentError) {
          return _errorView(context, state.message);
        }
        if (state is ClassContentLoaded) {
          if (state.contents.isEmpty) {
            return _emptyView();
          }
          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async =>
                context.read<ClassContentBloc>().add(LoadClassContents()),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(18),
              itemCount: state.contents.length,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (_, i) => _ContentCard(item: state.contents[i]),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _emptyView() => ListView(
    children: [
      const SizedBox(height: 120),
      const Icon(Icons.folder_open_rounded, size: 56, color: Color(0xFFCBD5E1)),
      const SizedBox(height: 12),
      const Center(
        child: Text(
          'No content available',
          style: TextStyle(
            color: Color(0xFF94A3B8),
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    ],
  );

  Widget _errorView(BuildContext context, String message) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.danger,
            size: 56,
          ),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () =>
                context.read<ClassContentBloc>().add(LoadClassContents()),
            icon: const Icon(Icons.refresh_rounded),
            label: Text(tr('try_again')),
          ),
        ],
      ),
    ),
  );
}

class _ContentCard extends StatelessWidget {
  final ClassContentItem item;
  const _ContentCard({required this.item});

  IconData get _icon {
    switch (item.fileType) {
      case 'pdf':
        return Icons.picture_as_pdf_rounded;
      case 'image':
        return Icons.image_rounded;
      case 'video':
        return Icons.play_circle_fill_rounded;
      case 'link':
        return Icons.link_rounded;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  // HTML ট্যাগ/এন্টিটি সরিয়ে প্লেইন টেক্সট (সার্ভারের <p>…</p> যেন না দেখায়)
  String get _plainDescription {
    var t = item.description.replaceAll(RegExp(r'<[^>]*>'), ' ');
    t = t
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'");
    return t.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  Color get _color {
    switch (item.fileType) {
      case 'pdf':
        return AppColors.danger;
      case 'image':
        return AppColors.green;
      case 'video':
        return AppColors.purple;
      default:
        return AppColors.primary;
    }
  }

  void _open(BuildContext context) {
    if (item.openUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('no_file_open')),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    openInApp(context, item.openUrl, title: 'Class Content');
  }

  // ফাইল ডাউনলোড — ব্রাউজার/ডাউনলোড ম্যানেজারে খুলে সেভ হবে
  Future<void> _download(BuildContext context) async {
    if (item.openUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr('no_file_open')),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final uri = Uri.tryParse(item.openUrl.trim());
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Download failed'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final meta = <String>[
      if (item.className.isNotEmpty) item.className,
      if (item.subjectName.isNotEmpty) item.subjectName,
      if (item.batchName.isNotEmpty) item.batchName,
    ];

    return GestureDetector(
      onTap: item.hasFile ? () => _open(context) : null,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withOpacity(0.05),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: _color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(_icon, color: _color, size: 22),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  if (meta.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      meta.join('  •  '),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                  if (_plainDescription.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      _plainDescription,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ],
                  if (item.date.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.event_rounded,
                          size: 14,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          item.date,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (item.hasFile)
              IconButton(
                onPressed: () => _download(context),
                visualDensity: VisualDensity.compact,
                tooltip: tr('download'),
                icon: const Icon(
                  Icons.download_rounded,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
