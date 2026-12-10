// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: ҲУБОБИ ПАЁМИ ОВОЗӢ.
// ▶/⏸ · мавҷҳо (қисми шунидашуда равшан) · вақт «0:07».
// Файл аз сервер (ApiConfig.mediaCandidates) — суроғаҳо ба навбат санҷида мешаванд.
// ==========================================================
import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:team3/shared/api/api_config.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';

class VoiceBubble extends StatefulWidget {
  const VoiceBubble({
    super.key,
    required this.file,
    required this.seconds,
    required this.mine,
    this.onLongPress,
  });

  final String file;

  /// Дарозӣ аз нишони паём (то файл бор шавад).
  final int seconds;
  final bool mine;
  final VoidCallback? onLongPress;

  @override
  State<VoiceBubble> createState() => _VoiceBubbleState();
}

class _VoiceBubbleState extends State<VoiceBubble> {
  static const int _bars = 28;

  final AudioPlayer _player = AudioPlayer();
  final List<StreamSubscription<dynamic>> _subs = [];
  PlayerState _state = PlayerState.stopped;
  Duration _position = Duration.zero;
  Duration? _duration;
  bool _loading = false;
  bool _failed = false;

  /// Баландии мавҷҳо — аз номи файл, то ҳар паём дигар хел бошад, вале ҳамеша якхела.
  late final List<double> _heights = () {
    var seed = widget.file.hashCode;
    return List<double>.generate(_bars, (i) {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      return 0.25 + (seed % 1000) / 1000 * 0.75;
    });
  }();

  @override
  void initState() {
    super.initState();
    _subs
      ..add(
        _player.onPlayerStateChanged.listen((s) {
          if (!mounted) return;
          setState(() {
            _state = s;
            if (s == PlayerState.completed) _position = Duration.zero;
          });
        }),
      )
      ..add(
        _player.onPositionChanged.listen((p) {
          if (mounted) setState(() => _position = p);
        }),
      )
      ..add(
        _player.onDurationChanged.listen((d) {
          if (mounted && d > Duration.zero) setState(() => _duration = d);
        }),
      );
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }

  bool get _playing => _state == PlayerState.playing;

  Future<void> _toggle() async {
    if (_loading) return;
    if (_playing) {
      await _player.pause();
      return;
    }
    if (_state == PlayerState.paused) {
      await _player.resume();
      return;
    }
    // Бори аввал: суроғаҳоро ба навбат месанҷем.
    setState(() {
      _loading = true;
      _failed = false;
    });
    var ok = false;
    for (final url in ApiConfig.mediaCandidates(widget.file)) {
      try {
        await _player.play(UrlSource(url));
        ApiConfig.rememberWorking(url);
        ok = true;
        break;
      } catch (_) {
        // Суроғаи навбатӣ.
      }
    }
    if (mounted) {
      setState(() {
        _loading = false;
        _failed = !ok;
      });
    }
  }

  String _format(Duration d) {
    final s = d.inSeconds;
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final fg = widget.mine ? AppColors.onDark : AppColors.textPrimary;
    final total = _duration ?? Duration(seconds: widget.seconds);
    final progress = total.inMilliseconds == 0
        ? 0.0
        : (_position.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
    final shown = _playing || _state == PlayerState.paused ? _position : total;

    return GestureDetector(
      onLongPress: widget.onLongPress,
      child: Container(
        width: 230,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.s,
          vertical: AppSizes.s,
        ),
        decoration: BoxDecoration(
          color: widget.mine ? AppColors.bubbleMine : AppColors.bubbleOther,
          borderRadius: BorderRadius.circular(AppSizes.radiusBubble),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: _toggle,
              child: SizedBox.square(
                dimension: 32,
                child: _loading
                    ? Padding(
                        padding: const EdgeInsets.all(AppSizes.s),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: fg,
                        ),
                      )
                    : Icon(
                        _failed
                            ? Icons.error_outline
                            : _playing
                            ? Icons.pause_rounded
                            : AppIcons.play,
                        color: fg,
                        size: 26,
                      ),
              ),
            ),
            const SizedBox(width: AppSizes.xs),
            Expanded(
              child: SizedBox(
                height: 28,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    for (var i = 0; i < _bars; i++)
                      Expanded(
                        child: Center(
                          child: Container(
                            width: 2.5,
                            height: 28 * _heights[i],
                            decoration: BoxDecoration(
                              color: (i + 0.5) / _bars <= progress
                                  ? fg
                                  : fg.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSizes.s),
            Text(
              _format(shown),
              style: AppTextStyles.caption.copyWith(color: fg),
            ),
          ],
        ),
      ),
    );
  }
}
