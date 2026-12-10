import 'package:flutter/material.dart';
import 'package:team3/pages/reels/models/share_target_model.dart';
import 'package:team3/pages/reels/view_models/share_reel_view_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Варақаи «Поделиться» мисли Instagram: ҷустуҷӯ, одамон, «Отправить».
/// `true` — агар фиристода шуд, `false` — хато, `null` — пӯшиданд.
Future<bool?> showShareReelSheet(BuildContext context, {required String link}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusLarge),
      ),
    ),
    builder: (_) => ShareReelSheet(link: link),
  );
}

class ShareReelSheet extends StatefulWidget {
  const ShareReelSheet({super.key, required this.link});

  final String link;

  @override
  State<ShareReelSheet> createState() => _ShareReelSheetState();
}

class _ShareReelSheetState extends State<ShareReelSheet> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send(ShareReelViewModel vm) async {
    final ok = await vm.send(link: widget.link, note: _note.text);
    if (mounted) Navigator.pop(context, ok);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return ViewModelBuilder<ShareReelViewModel>(
      create: ShareReelViewModel.new,
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: SizedBox(
          height: media.size.height * 0.7,
          child: Column(
            children: [
              const SizedBox(height: AppSizes.s),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSizes.m),
                child: TextField(
                  onChanged: vm.search,
                  style: AppTextStyles.body,
                  decoration: const InputDecoration(
                    hintText: 'Поиск',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              Expanded(child: _people(vm)),
              if (vm.selected.isNotEmpty) _footer(vm),
            ],
          ),
        ),
      ),
    );
  }

  Widget _people(ShareReelViewModel vm) {
    if (vm.isLoading || vm.isSearching) {
      return const Center(child: CircularProgressIndicator());
    }
    final people = vm.people;
    if (people.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.xl),
          child: Text(
            vm.query.isEmpty
                ? 'Найдите человека через поиск'
                : 'Ничего не найдено',
            textAlign: TextAlign.center,
            style: AppTextStyles.secondary,
          ),
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.s),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 110,
        mainAxisExtent: 116,
      ),
      itemCount: people.length,
      itemBuilder: (_, i) => _PersonCell(
        person: people[i],
        selected: vm.isSelected(people[i]),
        onTap: () => vm.toggle(people[i]),
      ),
    );
  }

  Widget _footer(ShareReelViewModel vm) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.m,
          AppSizes.s,
          AppSizes.m,
          AppSizes.m,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _note,
              enabled: !vm.isSending,
              style: AppTextStyles.body,
              decoration: const InputDecoration(
                hintText: 'Напишите сообщение...',
              ),
            ),
            const SizedBox(height: AppSizes.s),
            FilledButton(
              onPressed: vm.canSend ? () => _send(vm) : null,
              child: vm.isSending
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      vm.selected.length == 1
                          ? 'Отправить'
                          : 'Отправить отдельно (${vm.selected.length})',
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonCell extends StatelessWidget {
  const _PersonCell({
    required this.person,
    required this.selected,
    required this.onTap,
  });

  final ShareTargetModel person;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.radius),
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.xs),
        child: Column(
          children: [
            Stack(
              children: [
                AvatarView(image: person.image, size: 64),
                if (selected)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(2),
                      child: const Icon(
                        Icons.check,
                        size: 16,
                        color: AppColors.onDark,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSizes.xs),
            Text(
              person.fullName.isNotEmpty ? person.fullName : person.userName,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
