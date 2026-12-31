import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../theme/colors.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/blue_app_bar.dart';

/// URL থেকে YouTube video id বের করে (watch?v=, youtu.be/, /embed/)।
String? extractYouTubeId(String url) {
  final lower = url.toLowerCase();
  if (!lower.contains('youtu')) return null;
  final uri = Uri.tryParse(url.trim());
  if (uri == null) return null;
  if (uri.host.contains('youtu.be')) {
    return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
  }
  if (uri.queryParameters['v'] != null) return uri.queryParameters['v'];
  final i = uri.pathSegments.indexOf('embed');
  if (i >= 0 && i + 1 < uri.pathSegments.length) {
    return uri.pathSegments[i + 1];
  }
  // shorts/ID
  final s = uri.pathSegments.indexOf('shorts');
  if (s >= 0 && s + 1 < uri.pathSegments.length) {
    return uri.pathSegments[s + 1];
  }
  return null;
}

/// অ্যাপের ভেতরেই YouTube ভিডিও চালায় — youtube_player_iframe দিয়ে
/// (সঠিক origin সেট হয় বলে Error 153 আসে না)। header + footer থাকে,
/// বাইরের লিংক/ব্রাউজারে যায় না।
class YoutubeViewerPage extends StatefulWidget {
  final String videoId;
  final String title;
  const YoutubeViewerPage({
    super.key,
    required this.videoId,
    this.title = '',
  });

  @override
  State<YoutubeViewerPage> createState() => _YoutubeViewerPageState();
}

class _YoutubeViewerPageState extends State<YoutubeViewerPage> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        mute: false,
        enableCaption: false,
        strictRelatedVideos: true,
        playsInline: true,
      ),
    );
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayerScaffold(
      controller: _controller,
      aspectRatio: 16 / 9,
      builder: (context, player) {
        return Scaffold(
          backgroundColor: Colors.black,
          appBar: blueAppBar(
              context, widget.title.isEmpty ? 'Recorded Class' : widget.title),
          bottomNavigationBar: const AppBottomNav(currentIndex: -1),
          body: Container(
            color: Colors.black,
            alignment: Alignment.center,
            child: player,
          ),
        );
      },
    );
  }
}
