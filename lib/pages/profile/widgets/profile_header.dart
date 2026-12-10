import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:team3/pages/profile/models/highlight_model.dart';
import 'package:team3/pages/profile/models/profile_extras_model.dart';
import 'package:team3/pages/profile/models/profile_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/count_format.dart';
import 'package:team3/shared/widgets/avatar_view.dart';
import 'package:team3/shared/widgets/network_image_view.dart';

/// Қисми болои профил: avatar · ном · шумораҳо · категория · биография ·
/// ссылкаҳо · контакт · «Актуальное».
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.profile,
    required this.postCount,
    required this.isMine,
    required this.aboutExpanded,
    required this.onExpandAbout,
    required this.onFollowers,
    required this.onFollowing,
    this.onAddStory,
    this.onAvatarTap,
    this.displayName = '',
    this.extras = const ProfileExtrasModel(),
    this.highlights = const [],
    this.onHighlight,
    this.onHighlightLongPress,
    this.onNewHighlight,
    this.onContact,
    this.onAddBanner,
    this.avatar,
  });

  final ProfileModel profile;
  final int postCount;
  final bool isMine;
  final bool aboutExpanded;
  final VoidCallback onExpandAbout;
  final VoidCallback onFollowers;
  final VoidCallback onFollowing;
  final VoidCallback? onAddStory;
  final VoidCallback? onAvatarTap;

  /// Номе, ки нишон дода мешавад (бо иваз дар «Редактировать профиль»).
  final String displayName;
  final ProfileExtrasModel extras;
  final List<HighlightModel> highlights;
  final ValueChanged<HighlightModel>? onHighlight;
  final ValueChanged<HighlightModel>? onHighlightLongPress;

  /// «Новое» — танҳо барои профили худам.
  final VoidCallback? onNewHighlight;
  final VoidCallback? onContact;
  final VoidCallback? onAddBanner;

  /// Суроғаи расм бо `?v=` — то пас аз иваз расми кӯҳна аз cache нишон дода нашавад.
  final String? avatar;

  @override
  Widget build(BuildContext context) {
    final p = profile;
    final e = extras;
    final name = displayName.isNotEmpty ? displayName : p.fullName;
    final hasCategory = e.showCategory && e.category.isNotEmpty;
    final showContact = e.showContact && e.hasContact;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSizes.l,
        isMine ? AppSizes.xxl : AppSizes.s,
        AppSizes.l,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onAvatarTap,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AvatarView(
                      image: avatar ?? p.image,
                      size: AppSizes.avatarProfile,
                    ),
                    if (isMine)
                      const Positioned(
                        top: -26,
                        left: -4,
                        child: _NoteBubble(),
                      ),
                    if (isMine)
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: GestureDetector(
                          onTap: onAddStory,
                          child: Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              color: AppColors.textPrimary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.background,
                                width: 2.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.add,
                              size: 16,
                              color: AppColors.background,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.xl),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (name.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSizes.xs),
                        child: Text.rich(
                          TextSpan(
                            text: name,
                            children: [
                              if (e.pronouns.isNotEmpty)
                                TextSpan(
                                  text: '  ${e.pronouns}',
                                  style: AppTextStyles.secondary.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.username.copyWith(fontSize: 15),
                        ),
                      ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _Counter(value: postCount, label: 'posts'),
                        _Counter(
                          value: p.subscribersCount,
                          label: 'followers',
                          onTap: onFollowers,
                        ),
                        _Counter(
                          value: p.subscriptionsCount,
                          label: 'following',
                          onTap: onFollowing,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (hasCategory)
            Padding(
              padding: const EdgeInsets.only(top: AppSizes.m),
              child: Text(e.category, style: AppTextStyles.secondary),
            ),
          if (p.about.isNotEmpty) ...[
            SizedBox(height: hasCategory ? 2 : AppSizes.m),
            _About(
              text: p.about,
              expanded: aboutExpanded,
              onExpand: onExpandAbout,
            ),
          ],
          if (e.aiLabel)
            Padding(
              padding: const EdgeInsets.only(top: AppSizes.xs),
              child: Row(
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppSizes.xs),
                  Text(
                    'AI-generated profile',
                    style: AppTextStyles.secondary.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
          if (e.links.isNotEmpty) _LinkLine(links: e.links),
          if (showContact || isMine)
            Padding(
              padding: const EdgeInsets.only(top: AppSizes.s),
              child: Wrap(
                spacing: AppSizes.s,
                runSpacing: AppSizes.s,
                children: [
                  if (showContact)
                    _Chip(
                      icon: Icons.phone_outlined,
                      text: 'Contact',
                      onTap: onContact,
                    ),
                  if (isMine)
                    _Chip(icon: Icons.add, text: 'Add', onTap: onAddBanner),
                ],
              ),
            ),
          if (highlights.isNotEmpty || onNewHighlight != null)
            SizedBox(
              height: 106,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(top: AppSizes.m),
                children: [
                  for (final h in highlights)
                    _HighlightCircle(
                      title: h.title,
                      cover: h.cover,
                      onTap: () => onHighlight?.call(h),
                      onLongPress: () => onHighlightLongPress?.call(h),
                    ),
                  if (onNewHighlight != null)
                    _HighlightCircle(title: 'New', onTap: onNewHighlight!),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _LinkLine extends StatelessWidget {
  const _LinkLine({required this.links});

  final List<String> links;

  @override
  Widget build(BuildContext context) {
    final first = links.first.replaceFirst(RegExp(r'^https?://'), '');
    final more = links.length > 1 ? ' and ${links.length - 1} more' : '';
    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.xs),
      child: GestureDetector(
        onTap: () async {
          await Clipboard.setData(ClipboardData(text: links.first));
          if (context.mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Link copied')));
          }
        },
        child: Row(
          children: [
            const Icon(Icons.link, size: 16, color: AppColors.link),
            const SizedBox(width: AppSizes.xs),
            Flexible(
              child: Text(
                '$first$more',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.username.copyWith(
                  fontSize: 14,
                  color: AppColors.link,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.text, this.onTap});

  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.background,
    shape: const StadiumBorder(side: BorderSide(color: AppColors.divider)),
    child: InkWell(
      customBorder: const StadiumBorder(),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.m,
          vertical: 6,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16),
            const SizedBox(width: AppSizes.xs),
            Text(text, style: AppTextStyles.username.copyWith(fontSize: 13)),
          ],
        ),
      ),
    ),
  );
}

/// Доираи «Актуальное».
class _HighlightCircle extends StatelessWidget {
  const _HighlightCircle({
    required this.title,
    required this.onTap,
    this.cover,
    this.onLongPress,
  });

  final String title;
  final String? cover;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    onLongPress: onLongPress,
    child: SizedBox(
      width: 80,
      child: Column(
        children: [
          Container(
            width: 66,
            height: 66,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.divider),
            ),
            child: ClipOval(
              child: cover == null
                  ? const ColoredBox(
                      color: AppColors.background,
                      child: Center(child: Icon(Icons.add, size: 30)),
                    )
                  : ColoredBox(
                      color: AppColors.inputFill,
                      child: NetworkImageView(image: cover),
                    ),
            ),
          ),
          const SizedBox(height: AppSizes.xs),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(color: AppColors.textPrimary),
          ),
        ],
      ),
    ),
  );
}

class _Counter extends StatelessWidget {
  const _Counter({required this.value, required this.label, this.onTap});

  final int value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_format(value), style: AppTextStyles.count),
        Text(label, style: AppTextStyles.body.copyWith(fontSize: 13)),
      ],
    ),
  );

  static String _format(int n) => formatCount(n, compact: true);
}

/// Пуфаки «Note...» болои аватар — мисли Instagram.
class _NoteBubble extends StatelessWidget {
  const _NoteBubble();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: AppColors.inputFill,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Text(
      'Note...',
      style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
    ),
  );
}

/// Биография: 3 сатр ва «... ещё».
class _About extends StatelessWidget {
  const _About({
    required this.text,
    required this.expanded,
    required this.onExpand,
  });

  final String text;
  final bool expanded;
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    if (expanded) return Text(text, style: AppTextStyles.body);
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: AppTextStyles.body),
          maxLines: 3,
          textDirection: Directionality.of(context),
        )..layout(maxWidth: constraints.maxWidth);
        if (!painter.didExceedMaxLines) {
          return Text(text, style: AppTextStyles.body);
        }
        return GestureDetector(
          onTap: onExpand,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                text,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body,
              ),
              Text('more', style: AppTextStyles.secondary),
            ],
          ),
        );
      },
    );
  }
}
