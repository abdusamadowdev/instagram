import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_colors.dart';

/// Хатҳои боло: гузаштаҳо — пур, ҳозира — бо таймер, оянда — холӣ.
class StoryProgressBars extends StatelessWidget {
  const StoryProgressBars({
    super.key,
    required this.count,
    required this.index,
    required this.progress,
  });

  final int count;
  final int index;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) => Row(
        children: [
          for (var i = 0; i < count; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1.5),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    minHeight: 2.5,
                    value: i < index ? 1 : (i == index ? progress.value : 0),
                    backgroundColor: AppColors.overlay,
                    valueColor: const AlwaysStoppedAnimation(AppColors.onDark),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
