// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ВИДЕОИ ОДДӢ ДАР ЧАТ (на reels — бе нишони reels).
//  ChatVideoThumb — дар ҳубоб: кадри аввал (220×360), ▶ дар мобайн, вақт.
//  openChatVideo  — пахш → тамоми экран, заминаи сиёҳ:
//    ✕ пӯшидан · видео (пахш → pause/play) · вақт · хати пешрафт · 🔊.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:video_player/video_player.dart';

String _fmt(Duration d) =>
    '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

// ▶ ВИДЕО ДАР ҲУБОБ.
class ChatVideoThumb extends StatefulWidget {
  const ChatVideoThumb({super.key, required this.file});

  final String file;

  @override
  State<ChatVideoThumb> createState() => _ChatVideoThumbState();
}

class _ChatVideoThumbState extends State<ChatVideoThumb> {
  late final VideoPlayerController _v = VideoPlayerController.networkUrl(
    Uri.parse(ApiConfig.imageUrl(widget.file)),
  );
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _v.setVolume(0);
    _v
        .initialize()
        .then((_) {
          if (mounted) setState(() => _ready = true);
        })
        .catchError((_) {
          if (mounted) setState(() => _failed = true);
        });
  }

  @override
  void dispose() {
    _v.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => openChatVideo(context, widget.file),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: 220,
          height: 360,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(color: AppColors.dark),
              if (_ready)
                FittedBox(
                  fit: BoxFit.cover,
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox(
                    width: _v.value.size.width,
                    height: _v.value.size.height,
                    child: VideoPlayer(_v),
                  ),
                ),
              Center(
                child: Icon(
                  _failed
                      ? Icons.videocam_off_outlined
                      : Icons.play_arrow_rounded,
                  size: _failed ? 32 : 64,
                  color: AppColors.onDark,
                ),
              ),
              if (_ready)
                Positioned(
                  left: 10,
                  bottom: 8,
                  child: Text(
                    _fmt(_v.value.duration),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.onDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ▶ ТАМОМИ ЭКРАН (заминаи сиёҳ).
Future<void> openChatVideo(BuildContext context, String file) {
  return Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (_, _, _) => _ChatVideoPage(file: file),
      transitionsBuilder: (_, a, _, child) =>
          FadeTransition(opacity: a, child: child),
    ),
  );
}

class _ChatVideoPage extends StatefulWidget {
  const _ChatVideoPage({required this.file});

  final String file;

  @override
  State<_ChatVideoPage> createState() => _ChatVideoPageState();
}

class _ChatVideoPageState extends State<_ChatVideoPage> {
  late final VideoPlayerController _v = VideoPlayerController.networkUrl(
    Uri.parse(ApiConfig.imageUrl(widget.file)),
  );
  bool _ready = false;
  bool _failed = false;
  bool _muted = false;

  @override
  void initState() {
    super.initState();
    _v.addListener(_tick);
    _v
        .initialize()
        .then((_) async {
          await _v.play();
          if (mounted) setState(() => _ready = true);
        })
        .catchError((_) {
          if (mounted) setState(() => _failed = true);
        });
  }

  void _tick() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _v.removeListener(_tick);
    _v.dispose();
    super.dispose();
  }

  // ▶ Pause / play (дар охир → аз аввал).
  void _toggle() {
    if (!_ready) return;
    final v = _v.value;
    if (v.isPlaying) {
      _v.pause();
    } else {
      if (v.position >= v.duration) _v.seekTo(Duration.zero);
      _v.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = _v.value;
    final white = AppTextStyles.caption.copyWith(color: AppColors.onDark);
    return Scaffold(
      backgroundColor: AppColors.dark,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                onTap: _toggle,
                child: Container(
                  color: AppColors.dark,
                  alignment: Alignment.center,
                  child: _failed
                      ? Text('Видео кушода нашуд', style: white)
                      : !_ready
                      ? const CircularProgressIndicator(strokeWidth: 2)
                      : AspectRatio(
                          aspectRatio: v.aspectRatio,
                          child: VideoPlayer(_v),
                        ),
                ),
              ),
            ),
            if (_ready && !v.isPlaying)
              const IgnorePointer(
                child: Center(
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: AppColors.onDark,
                    size: 84,
                  ),
                ),
              ),
            Positioned(
              left: 4,
              top: 4,
              child: IconButton(
                tooltip: 'Пӯшидан',
                icon: const Icon(Icons.close, color: AppColors.onDark),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            if (_ready)
              Positioned(
                left: 12,
                right: 4,
                bottom: 8,
                child: Row(
                  children: [
                    Text(_fmt(v.position), style: white),
                    const SizedBox(width: 8),
                    Expanded(
                      child: VideoProgressIndicator(
                        _v,
                        allowScrubbing: true,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        colors: VideoProgressColors(
                          playedColor: AppColors.onDark,
                          bufferedColor: AppColors.onDark.withValues(
                            alpha: 0.35,
                          ),
                          backgroundColor: AppColors.onDark.withValues(
                            alpha: 0.15,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(_fmt(v.duration), style: white),
                    IconButton(
                      tooltip: _muted ? 'Бо овоз' : 'Бе овоз',
                      icon: Icon(
                        _muted
                            ? Icons.volume_off_rounded
                            : Icons.volume_up_rounded,
                        color: AppColors.onDark,
                      ),
                      onPressed: () {
                        setState(() => _muted = !_muted);
                        _v.setVolume(_muted ? 0 : 1);
                      },
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
