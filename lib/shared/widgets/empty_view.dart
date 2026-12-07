import 'package:flutter/material.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';

class EmptyView extends StatelessWidget {
  const EmptyView({super.key, this.text = 'Ҳоло чизе нест'});

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSizes.xl),
      child: Text(
        text,
        style: AppTextStyles.secondary,
        textAlign: TextAlign.center,
      ),
    ),
  );
}
