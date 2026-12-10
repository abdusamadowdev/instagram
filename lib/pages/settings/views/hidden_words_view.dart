import 'package:flutter/material.dart';
import 'package:team3/pages/settings/view_models/hidden_words_view_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';

class HiddenWordsView extends StatefulWidget {
  const HiddenWordsView({super.key});

  @override
  State<HiddenWordsView> createState() => _HiddenWordsViewState();
}

class _HiddenWordsViewState extends State<HiddenWordsView> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _add(HiddenWordsViewModel vm) {
    if (_input.text.trim().isEmpty) return;
    vm.add(_input.text);
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<HiddenWordsViewModel>(
      create: HiddenWordsViewModel.new,
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        appBar: AppBar(title: const Text('Скрытые слова')),
        body: ListView(
          padding: const EdgeInsets.all(AppSizes.l),
          children: [
            Text(
              'Комментарии с этими словами, в том числе с ошибочным написанием, будут отфильтрованы и видны только авторам. '
              'Запросы на переписку с этими словами будут перенесены в папку "Спам".',
              style: AppTextStyles.secondary.copyWith(fontSize: 13),
            ),
            const SizedBox(height: AppSizes.l),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    onSubmitted: (_) => _add(vm),
                    decoration: const InputDecoration(
                      hintText: 'Добавьте слова через запятую...',
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _add(vm),
                  child: const Text('Добавить'),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: AppSizes.m),
            Wrap(
              spacing: AppSizes.s,
              runSpacing: AppSizes.s,
              children: [
                for (final w in vm.words)
                  InputChip(
                    label: Text(w, style: AppTextStyles.body),
                    backgroundColor: AppColors.inputFill,
                    side: BorderSide.none,
                    onDeleted: () => vm.remove(w),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
