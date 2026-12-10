// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ПАЁМИ ОВОЗӢ дар чат: ▶/⏸ · хати пешравӣ · вақт (0:07).
// Барои пахш video_player истифода мешавад (он аудиоро ҳам мехонад),
// бинобар ин package-и нав лозим нест.
// Давомнокӣ: аз нишонаи «🎤voice:<сония>» ё аз худи файл.
// (Ҷустуҷӯ: "▶" — шарҳи ҳар қисм дар поён)
// ==========================================================
import 'package:flutter/material.dart';
import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:video_player/video_player.dart';

// ▶ ҲУБОБИ ОВОЗ.
class VoiceBubble extends StatefulWidget {
  const VoiceBubble({
    super.key,
    required this.file,
    required this.mine,
    this.seconds,
  });

  final String file;
  final bool mine;
  final int? seconds;

  @override
  State<VoiceBubble> createState() => _VoiceBubbleState();
}

class _VoiceBubbleState extends State<VoiceBubble> {
  VideoPlayerController? _v;
  bool _failed = false;
  bool _loading = false;

  @override
  void dispose() {
    _v?.removeListener(_tick);
    _v?.dispose();
    super.dispose();
  }

  void _tick() {
    if (!mounted) return;
    final v = _v!.value;
    if (v.hasError && !_failed) _failed = true;
    // Тамом шуд → ба аввал.
    if (v.isInitialized &&
        !v.isPlaying &&
        v.position >= v.duration &&
        v.duration > Duration.zero) {
      _v!.seekTo(Duration.zero);
    }
    setState(() {});
  }

  // ▶ ▶ / ⏸ (бори аввал файл бор мешавад).
  Future<void> _toggle() async {
    var v = _v;
    if (v == null) {
      setState(() {
        _loading = true;
        _failed = false;
      });
      v = VideoPlayerController.networkUrl(
        Uri.parse(ApiConfig.imageUrl(widget.file)),
      );
      try {
        await v.initialize();
      } catch (_) {
        await v.dispose();
        if (mounted) {
          setState(() {
            _loading = false;
            _failed = true;
          });
        }
        return;
      }
      v.addListener(_tick);
      _v = v;
      if (mounted) setState(() => _loading = false);
    }
    v.value.isPlaying ? await v.pause() : await v.play();
  }

  String _fmt(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final fg = widget.mine ? AppColors.onDark : AppColors.textPrimary;
    final v = _v?.value;
    final dur = (v != null && v.duration > Duration.zero)
        ? v.duration
        : Duration(seconds: widget.seconds ?? 0);
    final pos = v?.position ?? Duration.zero;
    final playing = v?.isPlaying ?? false;
    final progress = dur.inMilliseconds == 0
        ? 0.0
        : (pos.inMilliseconds / dur.inMilliseconds).clamp(0.0, 1.0);
    return Container(
      width: 230,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.s,
        vertical: AppSizes.xs,
      ),
      decoration: BoxDecoration(
        color: widget.mine ? AppColors.bubbleMine : AppColors.bubbleOther,
        borderRadius: BorderRadius.circular(AppSizes.radiusBubble),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: playing ? 'Пауза' : 'Гӯш кардан',
            onPressed: _loading ? null : _toggle,
            icon: _loading
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                  )
                : Icon(
                    playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: fg,
                  ),
          ),
          Expanded(
            child: _failed
                ? Text(
                    'Кушода нашуд — пахш кунед',
                    style: AppTextStyles.caption.copyWith(color: fg),
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 3,
                      color: fg,
                      backgroundColor: fg.withValues(alpha: 0.3),
                    ),
                  ),
          ),
          const SizedBox(width: AppSizes.s),
          Text(
            _fmt(playing || pos > Duration.zero ? pos : dur),
            style: AppTextStyles.caption.copyWith(color: fg),
          ),
          const SizedBox(width: AppSizes.xs),
        ],
      ),
    );
  }
}
