import 'package:flutter/material.dart';
import '../../core/branding/app_branding.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../theme/colors.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/blue_app_bar.dart';
import 'youtube_viewer_page.dart';

/// অ্যাপের ভেতরেই (header + footer + body) যেকোনো লিংক/ভিডিও/ফাইল খোলে।
/// বাইরের ব্রাউজারে যায় না, URL বার নেই (ছাত্র লিংক পায় না),
/// লং-প্রেস/সিলেকশন বন্ধ, YouTube ব্র্যান্ডিং/লোগো লুকানো।
/// needsMedia=true (Zoom live class) হলে ক্যামেরা/মাইক permission চাওয়া হয়।
void openInApp(BuildContext context, String url,
    {String title = '', bool needsMedia = false}) {
  if (url.trim().isEmpty) return;
  // YouTube হলে dedicated player (Error 153 এড়াতে youtube_player_iframe)
  final ytId = extractYouTubeId(url);
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ytId != null
          ? YoutubeViewerPage(videoId: ytId, title: title)
          : InAppViewerPage(url: url, title: title, needsMedia: needsMedia),
    ),
  );
}

class InAppViewerPage extends StatefulWidget {
  final String url;
  final String title;
  final bool needsMedia;
  const InAppViewerPage({
    super.key,
    required this.url,
    this.title = '',
    this.needsMedia = false,
  });

  @override
  State<InAppViewerPage> createState() => _InAppViewerPageState();
}

class _InAppViewerPageState extends State<InAppViewerPage> {
  late final WebViewController _controller;
  bool _loading = true;

  // ছাত্র যাতে লিংক/শেয়ার/YouTube-এ যেতে না পারে — এই CSS/JS ইনজেক্ট হয়।
  static const String _hardenJs = '''
    try {
      document.addEventListener('contextmenu', function(e){ e.preventDefault(); }, true);
      var css = document.createElement('style');
      css.innerHTML = `
        * { -webkit-user-select:none !important; user-select:none !important; -webkit-touch-callout:none !important; }
        .ytp-youtube-button, .ytp-chrome-top, .ytp-chrome-top-buttons, .ytp-share-button,
        .ytp-watch-later-button, .ytp-overflow-button, .ytp-title, .ytp-title-channel,
        .ytp-pause-overlay, .ytp-endscreen-content, .ytp-ce-element, .branding-img {
          display:none !important; opacity:0 !important; pointer-events:none !important; visibility:hidden !important;
        }
        a[href*="youtube.com"], a[href*="youtu.be"] { pointer-events:none !important; }
      `;
      (document.head || document.documentElement).appendChild(css);
    } catch(e) {}
  ''';

  String _resolve(String raw) {
    final u = raw.trim();
    // PDF/অফিস ফাইল — Google viewer দিয়ে WebView-এ রেন্ডার (ডাউনলোড/লিংক নয়)
    if (RegExp(r'\.(pdf|docx?|pptx?|xlsx?)(\?|#|$)', caseSensitive: false)
        .hasMatch(u)) {
      return 'https://docs.google.com/gview?embedded=true&url=${Uri.encodeComponent(u)}';
    }
    return u;
  }

  /// YouTube: embed URL সরাসরি load করলে Error 153 আসে (valid origin নেই)।
  /// তাই iframe-সহ একটা HTML পেজ বানিয়ে baseUrl=youtube.com দিয়ে load করি —
  /// এতে origin ঠিক থাকে, ভিডিও চলে, আর ভিডিও ফুল-স্ক্রিন ভরে।
  String _youTubeHtml(String id) {
    return '''<!DOCTYPE html><html><head>
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, user-scalable=no">
<style>
  html,body{margin:0;padding:0;background:#000;height:100%;overflow:hidden;}
  .wrap{position:fixed;top:0;left:0;right:0;bottom:0;}
  iframe{position:absolute;top:0;left:0;width:100%;height:100%;border:0;}
  *{-webkit-user-select:none;user-select:none;-webkit-touch-callout:none;}
</style></head><body>
<div class="wrap">
<iframe src="https://www.youtube.com/embed/$id?autoplay=1&playsinline=1&rel=0&modestbranding=1&fs=0&iv_load_policy=3&controls=1&disablekb=1"
 allow="autoplay; encrypted-media; picture-in-picture" allowfullscreen></iframe>
</div></body></html>''';
  }

  String? _youTubeId(String url) {
    final lower = url.toLowerCase();
    if (!lower.contains('youtu')) return null;
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    if (uri.host.contains('youtu.be')) {
      return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
    }
    if (uri.queryParameters['v'] != null) return uri.queryParameters['v'];
    final i = uri.pathSegments.indexOf('embed');
    if (i >= 0 && i + 1 < uri.pathSegments.length) {
      return uri.pathSegments[i + 1];
    }
    return null;
  }

  Future<void> _requestMedia() async {
    try {
      await [Permission.camera, Permission.microphone].request();
    } catch (_) {}
  }

  @override
  void initState() {
    super.initState();
    if (widget.needsMedia) _requestMedia();
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.black)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => _loading = true);
          },
          onPageFinished: (_) {
            _controller.runJavaScript(_hardenJs);
            if (mounted) setState(() => _loading = false);
          },
          onNavigationRequest: (req) {
            final u = req.url.toLowerCase();
            // iframe embed নিজে লোড হতে দিতে হবে; শুধু বাইরে যাওয়া বন্ধ
            if (u.contains('youtube.com/watch') ||
                u.contains('m.youtube.com') ||
                u.contains('youtube.com/channel') ||
                u.contains('youtube.com/@') ||
                u.contains('youtube.com/results')) {
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      );

    // YouTube হলে iframe HTML (origin ঠিক রাখতে), নইলে সরাসরি URL
    final ytId = _youTubeId(widget.url);
    if (ytId != null) {
      controller.loadHtmlString(
        _youTubeHtml(ytId),
        baseUrl: 'https://www.youtube.com',
      );
    } else {
      controller.loadRequest(Uri.parse(_resolve(widget.url)));
    }

    // Android: Zoom/ভিডিওর জন্য autoplay + ক্যামেরা/মাইক অনুমতি
    if (controller.platform is AndroidWebViewController) {
      final android = controller.platform as AndroidWebViewController;
      android.setMediaPlaybackRequiresUserGesture(false);
      android.setOnPlatformPermissionRequest((request) => request.grant());
    }

    _controller = controller;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: blueAppBar(context, widget.title.isEmpty ? AppBranding.name : widget.title),
      bottomNavigationBar: const AppBottomNav(currentIndex: -1),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading)
            const ColoredBox(
              color: AppColors.primaryDeep,
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation(Colors.white),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
