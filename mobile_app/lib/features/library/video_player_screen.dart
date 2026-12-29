import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/models/grade_models.dart';
import '../../core/state/app_controller.dart';

class VideoPlayerScreen extends StatefulWidget {
  const VideoPlayerScreen({super.key, required this.video});
  final ChapterVideo video;

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  VideoPlayerController? _vc;
  ChewieController? _cc;
  bool _isFavorite = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    final ctrl = context.read<AppController>();
    final saved = ctrl.storage.getVideoProgress(widget.video.id);
    _isFavorite = (saved?['is_favorite'] ?? false) as bool;
    final resumeSec = ((saved?['position_seconds'] ?? 0) as num).toInt();

    try {
      final vc = VideoPlayerController.networkUrl(
        Uri.parse(widget.video.videoUrl),
      );
      await vc.initialize();
      if (resumeSec > 0 && resumeSec < vc.value.duration.inSeconds) {
        await vc.seekTo(Duration(seconds: resumeSec));
      }
      final cc = ChewieController(
        videoPlayerController: vc,
        autoPlay: false,
        looping: false,
        allowFullScreen: true,
        playbackSpeeds: const [0.5, 0.75, 1.0, 1.25, 1.5, 2.0],
      );
      if (mounted) {
        setState(() {
          _vc = vc;
          _cc = cc;
        });
      }
      await ctrl.recordLastStudy(widget.video.titleFa, 'video');
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  Future<void> _saveProgress() async {
    final pos = _vc?.value.position.inSeconds ?? 0;
    await context.read<AppController>().storage.saveVideoProgress(
      widget.video.id,
      {'position_seconds': pos, 'is_favorite': _isFavorite},
    );
  }

  @override
  void dispose() {
    _saveProgress();
    _cc?.dispose();
    _vc?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final mins = widget.video.durationSeconds ~/ 60;
    final secs = (widget.video.durationSeconds % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.video.titleFa),
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: _isFavorite ? Colors.redAccent : null,
            ),
            onPressed: () {
              setState(() => _isFavorite = !_isFavorite);
              _saveProgress();
            },
          ),
        ],
      ),
      body: ListView(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              color: Colors.black,
              child: _error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          l10n.isFa
                              ? 'پخش ویدئو ناموفق بود. اتصال اینترنت یا آدرس فایل را بررسی کنید.'
                              : 'Video playback failed. Check your connection or URL.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    )
                  : _cc == null
                      ? const Center(child: CircularProgressIndicator())
                      : Chewie(controller: _cc!),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.video.titleFa,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    if (widget.video.durationSeconds > 0)
                      Chip(
                        avatar: const Icon(Icons.timer_outlined, size: 16),
                        label: Text('$mins:$secs'),
                      ),
                    if (widget.video.instructorName.isNotEmpty)
                      Chip(
                        avatar: const Icon(Icons.person_outline, size: 16),
                        label: Text(widget.video.instructorName),
                      ),
                  ],
                ),
                if (widget.video.descriptionFa.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    widget.video.descriptionFa,
                    style: const TextStyle(height: 1.7),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
