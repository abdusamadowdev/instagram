// ===================== ХАРИТАИ ФАЙЛ =====================
// Вазифа: САТРИ САБТИ ОВОЗ (ба ҷои майдони навиштан).
// 🗑 бекор · 🔴 0:07 «Сабт мешавад…» · ➤ фиристодан.
// Сабт ҳамин ки сатр пайдо шуд сар мешавад (агар микрофон иҷозат дошта бошад).
// ==========================================================
import 'dart:async';

import 'package:cross_file/cross_file.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:team3/shared/api/api_file.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';

class VoiceRecorderBar extends StatefulWidget {
  const VoiceRecorderBar({
    super.key,
    required this.onCancel,
    required this.onSend,
    this.onError,
  });

  final VoidCallback onCancel;

  /// Файли тайёр (майдони `File`) ва дарозӣ бо сония.
  final void Function(ApiFile file, int seconds) onSend;

  /// Масалан «Ба микрофон иҷозат нест».
  final ValueChanged<String>? onError;

  @override
  State<VoiceRecorderBar> createState() => _VoiceRecorderBarState();
}

class _VoiceRecorderBarState extends State<VoiceRecorderBar> {
  final AudioRecorder _recorder = AudioRecorder();
  final Stopwatch _watch = Stopwatch();
  Timer? _ticker;
  bool _started = false;
  bool _busy = false;

  /// Сервер видеои .mp4-ро ҳатман қабул мекунад (reels) — овоз (AAC) дар ҳамон
  /// контейнер фиристода мешавад. Дар web — opus (webm).
  String get _fileName => kIsWeb ? 'voice.webm' : 'voice.mp4';

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      if (!await _recorder.hasPermission()) {
        widget.onError?.call('Allow microphone access to send voice messages');
        widget.onCancel();
        return;
      }
      final path = kIsWeb
          ? ''
          : '${(await getTemporaryDirectory()).path}/'
                'voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(
        RecordConfig(
          encoder: kIsWeb ? AudioEncoder.opus : AudioEncoder.aacLc,
          numChannels: 1,
        ),
        path: path,
      );
      if (!mounted) return;
      _watch.start();
      _ticker = Timer.periodic(
        const Duration(milliseconds: 250),
        (_) => setState(() {}),
      );
      setState(() => _started = true);
    } catch (_) {
      widget.onError?.call("Couldn't start recording");
      widget.onCancel();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _cancel() async {
    _ticker?.cancel();
    try {
      await _recorder.cancel();
    } catch (_) {
      // Сабт аллакай қатъ шуда буд.
    }
    widget.onCancel();
  }

  Future<void> _send() async {
    if (_busy || !_started) return;
    setState(() => _busy = true);
    _ticker?.cancel();
    _watch.stop();
    final seconds = (_watch.elapsedMilliseconds / 1000).round();
    try {
      final path = await _recorder.stop();
      if (path == null || seconds < 1) {
        widget.onError?.call('Voice message is too short');
        widget.onCancel();
        return;
      }
      final bytes = await XFile(path).readAsBytes();
      widget.onSend(
        ApiFile(field: 'File', fileName: _fileName, bytes: bytes),
        seconds,
      );
    } catch (_) {
      widget.onError?.call("Couldn't record voice message");
      widget.onCancel();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _watch.elapsed.inSeconds;
    final time = '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
    // Нуқтаи сурх милт-милт мекунад.
    final blink = _watch.elapsedMilliseconds ~/ 500 % 2 == 0;

    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.all(AppSizes.s),
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.xs),
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.inputFill,
          borderRadius: BorderRadius.circular(AppSizes.radiusBubble),
        ),
        child: Row(
          children: [
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(AppIcons.delete, color: AppColors.error),
              onPressed: _busy ? null : _cancel,
            ),
            AnimatedOpacity(
              opacity: blink ? 1 : 0.2,
              duration: const Duration(milliseconds: 200),
              child: Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  color: AppColors.like,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(width: AppSizes.s),
            Text(time, style: AppTextStyles.username),
            const SizedBox(width: AppSizes.m),
            Expanded(
              child: Text(
                _started ? 'Recording…' : 'Microphone…',
                style: AppTextStyles.secondary,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.xs),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _busy || !_started ? null : _send,
                child: Container(
                  padding: const EdgeInsets.all(AppSizes.s),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: _busy
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onDark,
                          ),
                        )
                      : const Icon(
                          AppIcons.share,
                          size: 20,
                          color: AppColors.onDark,
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
