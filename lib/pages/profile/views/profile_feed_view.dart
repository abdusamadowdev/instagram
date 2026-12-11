import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/profile/models/profile_post_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/video_sound.dart';
import 'package:team3/shared/widgets/media_view.dart';

/// Пахши катак дар grid-и профил → ҳамаи публикацияҳо / Reels / репостҳои
/// ҳамон таб; боло-поён варақ мезанӣ — пости навбатӣ (мисли Reels).
class ProfileFeedView extends StatefulWidget {
  const ProfileFeedView({
    super.key,
    required this.posts,
    required this.initialIndex,
    required this.title,
    this.userName = '',
  });

  final List<ProfilePostModel> posts;
  final int initialIndex;
  final String title;
  final String userName;

  @override
  State<ProfileFeedView> createState() => _ProfileFeedViewState();
}

class _ProfileFeedViewState extends State<ProfileFeedView> {
  late final PageController _pages = PageController(
    initialPage: widget.initialIndex.clamp(0, widget.posts.length - 1),
  );
  late int _current = widget.initialIndex;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _openDetails(ProfilePostModel post) =>
      Navigator.pushNamed(context, AppRoutes.postDetails, arguments: post.id);

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.dark,
    extendBodyBehindAppBar: true,
    appBar: AppBar(
      backgroundColor: AppColors.transparent,
      foregroundColor: AppColors.onDark,
      elevation: 0,
      title: Text(
        widget.title,
        style: AppTextStyles.title.copyWith(color: AppColors.onDark),
      ),
    ),
    body: PageView.builder(
      controller: _pages,
      scrollDirection: Axis.vertical,
      itemCount: widget.posts.length,
      onPageChanged: (i) => setState(() => _current = i),
      itemBuilder: (context, i) {
        final post = widget.posts[i];
        return _FeedPage(
          key: ValueKey('${post.id}-$i'),
          post: post,
          // Танҳо видеои ҳамин саҳифа бозӣ мекунад.
          active: i == _current,
          userName: widget.userName,
          onOpen: () => _openDetails(post),
        );
      },
    ),
  );
}

/// Як пост дар тамоми экран: расм/видео (карусель — ба паҳлӯ) ва тугмаҳо.
class _FeedPage extends StatefulWidget {
  const _FeedPage({
    super.key,
    required this.post,
    required this.active,
    required this.userName,
    required this.onOpen,
  });

  final ProfilePostModel post;
  final bool active;
  final String userName;
  final VoidCallback onOpen;

  @override
  State<_FeedPage> createState() => _FeedPageState();
}

class _FeedPageState extends State<_FeedPage> {
  int _slide = 0;

  @override
  Widget build(BuildContext context) {
    final files = widget.post.files;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (files.isEmpty)
          const SizedBox.shrink()
        else
          PageView.builder(
            itemCount: files.length,
            onPageChanged: (i) => setState(() => _slide = i),
            itemBuilder: (context, i) => ValueListenableBuilder<bool>(
              valueListenable: VideoSound.muted,
              builder: (context, muted, _) => MediaView(
                key: ValueKey('${files[i]}-${widget.active && i == _slide}'),
                file: files[i],
                fit: BoxFit.contain,
                autoPlay: widget.active && i == _slide,
                muted: muted,
              ),
            ),
          ),
        // Нуқтаҳои карусель.
        if (files.length > 1)
          Positioned(
            left: 0,
            right: 0,
            bottom: 96,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < files.length; i++)
                  Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == _slide
                          ? AppColors.onDark
                          : AppColors.onDarkBorder,
                    ),
                  ),
              ],
            ),
          ),
        // Тугмаҳои рост: шарҳҳо / лайк дар саҳифаи пурраи пост.
        Positioned(
          right: AppSizes.m,
          bottom: 120,
          child: Column(
            children: [
              _SideButton(icon: Icons.favorite_border, onTap: widget.onOpen),
              _SideButton(
                icon: Icons.mode_comment_outlined,
                onTap: widget.onOpen,
              ),
              ValueListenableBuilder<bool>(
                valueListenable: VideoSound.muted,
                builder: (context, muted, _) => _SideButton(
                  icon: muted ? Icons.volume_off : Icons.volume_up,
                  onTap: VideoSound.toggle,
                ),
              ),
            ],
          ),
        ),
        if (widget.userName.isNotEmpty)
          Positioned(
            left: AppSizes.l,
            right: 80,
            bottom: 48,
            child: Text(
              widget.userName,
              style: AppTextStyles.username.copyWith(
                color: AppColors.onDark,
                fontSize: 15,
              ),
            ),
          ),
      ],
    );
  }
}

class _SideButton extends StatelessWidget {
  const _SideButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    iconSize: 30,
    color: AppColors.onDark,
    icon: Icon(icon),
    onPressed: onTap,
  );
}
