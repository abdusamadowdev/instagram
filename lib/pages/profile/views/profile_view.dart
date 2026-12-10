import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/profile/models/highlight_model.dart';
import 'package:team3/pages/profile/models/picked_media_model.dart';
import 'package:team3/pages/profile/models/profile_model.dart';
import 'package:team3/pages/profile/view_models/profile_view_model.dart';
import 'package:team3/pages/profile/views/dashboard_view.dart';
import 'package:team3/pages/profile/views/edit_profile_view.dart';
import 'package:team3/pages/profile/views/follow_list_view.dart';
import 'package:team3/pages/profile/views/highlight_view.dart';
import 'package:team3/pages/profile/views/new_post_view.dart';
import 'package:team3/pages/profile/views/promote_view.dart';
import 'package:team3/pages/profile/views/share_profile_view.dart';
import 'package:team3/pages/profile/widgets/insta_sheet.dart';
import 'package:team3/pages/profile/widgets/media_picker.dart';
import 'package:team3/pages/profile/widgets/profile_button.dart';
import 'package:team3/pages/profile/widgets/profile_grid.dart';
import 'package:team3/pages/profile/widgets/profile_header.dart';
import 'package:team3/pages/profile/widgets/profile_tabs.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/loading_view.dart';
import 'package:team3/shared/widgets/state_view.dart';

/// Аргумент: `userId` (String) ё null — профили худам.
class ProfileView extends StatelessWidget {
  const ProfileView({super.key, this.userId, this.createViewModel});

  final String? userId;

  /// Барои тестҳо/скриншотҳо.
  final ProfileViewModel Function()? createViewModel;

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ProfileViewModel>(
      create: createViewModel ?? () => ProfileViewModel(userId),
      onReady: (vm) => vm.load(),
      builder: (context, vm) => _ProfileScaffold(vm: vm),
    );
  }
}

class _ProfileScaffold extends StatelessWidget {
  const _ProfileScaffold({required this.vm});

  final ProfileViewModel vm;

  bool _canPop(BuildContext context) => ModalRoute.of(context)?.canPop ?? false;

  /// «+» — менюи «Создать»: Видео Reels · Публикация · История · Instants ·
  /// Актуальное · Объявление — мисли Instagram.
  Future<void> _openCreate(BuildContext context) async {
    final item = await showInstaSheet<String>(
      context,
      title: 'Create',
      items: const [
        SheetItem(
          value: 'reel',
          title: 'Reels',
          icon: Icons.slow_motion_video_outlined,
        ),
        SheetItem(value: 'post', title: 'Post', icon: Icons.grid_on),
        SheetItem(
          value: 'story',
          title: 'Story',
          icon: Icons.add_circle_outline,
        ),
        SheetItem(
          value: 'instants',
          title: 'Instants',
          icon: Icons.flash_on_outlined,
        ),
        SheetItem(
          value: 'highlight',
          title: 'Highlights',
          icon: Icons.favorite_border,
        ),
        SheetItem(value: 'ad', title: 'Ad', icon: Icons.campaign_outlined),
        SheetItem(
          value: 'dashboard',
          title: 'Professional dashboard',
          icon: Icons.insights_outlined,
        ),
      ],
    );
    if (!context.mounted || item == null) return;
    switch (item) {
      case 'reel':
        await _openNewPost(context, CreateMode.reel);
      case 'post':
        await _openNewPost(context, CreateMode.post);
      case 'story':
        await _openNewPost(context, CreateMode.story);
      case 'instants':
        await _instants(context);
      case 'highlight':
        await _newHighlight(context);
      case 'ad':
        final done = await Navigator.push<bool>(
          context,
          MaterialPageRoute(builder: (_) => const PromoteView()),
        );
        if (done == true) vm.loadLocal();
      case 'dashboard':
        final p = vm.profile;
        if (p == null) return;
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DashboardView(
              followers: p.subscribersCount,
              following: p.subscriptionsCount,
              posts: vm.postCount,
              reels: vm.reels.length,
              promotions: vm.promotions,
            ),
          ),
        );
    }
  }

  /// «Instants» — расм аз камера фавран ба история.
  Future<void> _instants(BuildContext context) async {
    final file = await MediaPicker.image('Image', camera: true);
    if (file == null || !context.mounted) return;
    showToast(context, 'Sharing…');
    final ok = await vm.addStory(file);
    if (context.mounted) {
      showToast(
        context,
        ok ? 'Instants shared' : (vm.error ?? 'Couldn\'t share'),
      );
    }
  }

  Future<void> _newHighlight(BuildContext context) async {
    final done = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const HighlightCreateView()),
    );
    if (done == true) vm.loadLocal();
  }

  Future<void> _deleteHighlight(BuildContext context, HighlightModel h) async {
    final delete = await showInstaSheet<bool>(
      context,
      title: h.title,
      items: const [
        SheetItem(
          value: true,
          title: 'Remove from highlights',
          icon: Icons.delete_outline,
          danger: true,
        ),
      ],
    );
    if (delete == true) await vm.deleteHighlight(h);
  }

  Future<void> _showContact(BuildContext context) async {
    final e = vm.extras;
    final value = await showInstaSheet<String>(
      context,
      title: 'Contact info',
      items: [
        if (e.phone.isNotEmpty)
          SheetItem(value: e.phone, title: e.phone, icon: Icons.phone_outlined),
        if (e.email.isNotEmpty)
          SheetItem(value: e.email, title: e.email, icon: Icons.mail_outline),
      ],
    );
    if (value == null) return;
    await Clipboard.setData(ClipboardData(text: value));
    if (context.mounted) showToast(context, 'Copied');
  }

  Future<void> _openNewPost(BuildContext context, CreateMode mode) async {
    final posted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => NewPostView(mode: mode)),
    );
    if (posted == true) {
      vm.load();
      if (context.mounted) {
        showToast(context, switch (mode) {
          CreateMode.reel => 'Reel shared',
          CreateMode.post => 'Post shared',
          CreateMode.story => 'Story shared',
        });
      }
    }
  }

  Future<void> _openAccounts(BuildContext context, ProfileModel p) async {
    final add = await showInstaSheet<bool>(
      context,
      items: [
        SheetItem(value: false, title: p.userName, icon: Icons.check_circle),
        const SheetItem(
          value: true,
          title: 'Add Instagram account',
          icon: Icons.add,
        ),
      ],
    );
    if (add == true && context.mounted) {
      Navigator.pushNamed(context, AppRoutes.login);
    }
  }

  Future<void> _openOtherMenu(BuildContext context, ProfileModel p) async {
    final copy = await showInstaSheet<bool>(
      context,
      items: const [
        SheetItem(value: true, title: 'Copy username', icon: Icons.link),
      ],
    );
    if (copy == true) {
      await Clipboard.setData(ClipboardData(text: '@${p.userName}'));
      if (context.mounted) showToast(context, 'Copied');
    }
  }

  Future<void> _openFollowList(BuildContext context, int tab) async {
    final p = vm.profile;
    if (p == null) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FollowListView(
          userId: p.userId,
          userName: p.userName,
          initialTab: tab,
          followersCount: p.subscribersCount,
          followingCount: p.subscriptionsCount,
        ),
      ),
    );
    vm.load();
  }

  Future<void> _openEdit(BuildContext context) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EditProfileView(profile: vm.profile)),
    );
    if (changed == true) {
      vm.imageChanged();
      vm.load();
    }
  }

  Future<void> _toggleFollow(BuildContext context) async {
    final ok = await vm.toggleFollow();
    if (!ok && context.mounted && vm.error != null) {
      showToast(context, vm.error!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = vm.profile;
    final canPop = _canPop(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: canPop ? const BackButton() : null,
        titleSpacing: canPop ? 0 : AppSizes.l,
        centerTitle: false,
        title: GestureDetector(
          onTap: p == null || !vm.isMine
              ? null
              : () => _openAccounts(context, p),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (vm.isMine) ...[
                const Icon(AppIcons.lock, size: 18),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  vm.displayUserName,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.title.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (vm.isMine && p != null) ...[
                const SizedBox(width: 4),
                const Icon(AppIcons.chevronDown, size: 18),
              ],
            ],
          ),
        ),
        actions: [
          if (vm.isMine) ...[
            IconButton(
              icon: const Icon(AppIcons.threads, size: 26),
              onPressed: () => showToast(context, 'Threads'),
            ),
            IconButton(
              icon: const Icon(AppIcons.plus, size: 28),
              onPressed: () => _openCreate(context),
            ),
            IconButton(
              icon: const Icon(AppIcons.menu, size: 28),
              onPressed: () async {
                await Navigator.pushNamed(context, AppRoutes.settings);
                vm.load();
              },
            ),
          ] else if (p != null)
            IconButton(
              icon: const Icon(AppIcons.more),
              onPressed: () => _openOtherMenu(context, p),
            ),
        ],
      ),
      body: StateView(
        viewModel: vm,
        isEmpty: p == null,
        onRetry: vm.load,
        child: p == null
            ? const SizedBox.shrink()
            : RefreshIndicator(
                onRefresh: vm.load,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: ProfileHeader(
                        profile: p,
                        avatar: vm.avatar,
                        postCount: vm.postCount,
                        isMine: vm.isMine,
                        aboutExpanded: vm.aboutExpanded,
                        onExpandAbout: vm.expandAbout,
                        onFollowers: () => _openFollowList(context, 0),
                        onFollowing: () => _openFollowList(context, 1),
                        onAddStory: () =>
                            _openNewPost(context, CreateMode.story),
                        displayName: vm.displayName,
                        extras: vm.extras,
                        highlights: vm.highlights,
                        onHighlight: (h) => Navigator.push(
                          context,
                          MaterialPageRoute(
                            fullscreenDialog: true,
                            builder: (_) => HighlightPlayerView(highlight: h),
                          ),
                        ),
                        onHighlightLongPress: vm.isMine
                            ? (h) => _deleteHighlight(context, h)
                            : null,
                        onNewHighlight: vm.isMine && vm.highlights.isNotEmpty
                            ? () => _newHighlight(context)
                            : null,
                        onContact: () => _showContact(context),
                        onAddBanner: () => _openEdit(context),
                      ),
                    ),
                    SliverToBoxAdapter(child: _buttons(context, p)),
                    const SliverToBoxAdapter(
                      child: SizedBox(height: AppSizes.s),
                    ),
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: ProfileTabsDelegate(
                        selected: vm.tab,
                        onTap: vm.selectTab,
                      ),
                    ),
                    ..._content(context),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buttons(BuildContext context, ProfileModel p) {
    final List<Widget> children = vm.isMine
        ? [
            Expanded(
              child: ProfileButton(
                label: 'Edit profile',
                onTap: () => _openEdit(context),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: ProfileButton(
                label: 'Share profile',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ShareProfileView(userName: p.userName, image: p.image),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            _SquareButton(
              icon: AppIcons.addPerson,
              onTap: () => _openFollowList(context, 1),
            ),
          ]
        : [
            Expanded(
              child: ProfileButton(
                label: vm.isFollowing ? 'Following' : 'Follow',
                icon: vm.isFollowing ? Icons.keyboard_arrow_down : null,
                primary: !vm.isFollowing,
                loading: vm.isLoading,
                onTap: () => _toggleFollow(context),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: ProfileButton(
                label: 'Message',
                onTap: () => Navigator.pushNamed(context, AppRoutes.chats),
              ),
            ),
          ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSizes.l, AppSizes.m, AppSizes.l, 0),
      child: Row(children: children),
    );
  }

  List<Widget> _content(BuildContext context) {
    final posts = vm.visiblePosts;
    if (posts.isNotEmpty) {
      return [
        ProfileGrid(
          posts: posts,
          onTap: (post) => Navigator.pushNamed(
            context,
            AppRoutes.postDetails,
            arguments: post.id,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSizes.xxl)),
      ];
    }
    if (vm.isLoading) {
      return const [
        SliverToBoxAdapter(child: SizedBox(height: 200, child: LoadingView())),
      ];
    }
    final mine = vm.isMine;
    final empty = switch (vm.tab) {
      ProfileTab.posts => ProfileEmptyTab(
        icon: AppIcons.camera,
        title: mine ? 'Create your first post' : 'No posts yet',
        subtitle: mine ? 'Give this space some love.' : null,
      ),
      ProfileTab.reels => ProfileEmptyTab(
        icon: AppIcons.reels,
        title: mine ? 'Create your first reel' : 'No reels yet',
        subtitle: mine ? 'Give this space some love.' : null,
      ),
      ProfileTab.reposts => ProfileEmptyTab(
        icon: AppIcons.repost,
        title: 'No reposts yet',
        subtitle: mine
            ? 'Posts and reels that you repost will appear here.'
            : null,
      ),
      ProfileTab.tagged => ProfileEmptyTab(
        icon: AppIcons.tagged,
        title: mine ? 'Photos and videos of you' : 'No tagged posts yet',
        subtitle: mine
            ? 'When people tag you in photos and videos, they will appear here.'
            : null,
      ),
    };
    return [
      SliverToBoxAdapter(
        child: Column(
          children: [
            empty,
            if (mine &&
                vm.tab != ProfileTab.tagged &&
                vm.tab != ProfileTab.reposts)
              SizedBox(
                width: 120,
                child: ProfileButton(
                  label: 'Create',
                  primary: true,
                  height: 40,
                  onTap: () => _openNewPost(
                    context,
                    vm.tab == ProfileTab.reels
                        ? CreateMode.reel
                        : CreateMode.post,
                  ),
                ),
              ),
          ],
        ),
      ),
    ];
  }
}

/// Тугмаи хурди чоркунҷа (👤+) — мисли Instagram.
class _SquareButton extends StatelessWidget {
  const _SquareButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.inputFill,
    borderRadius: BorderRadius.circular(AppSizes.radius),
    child: InkWell(
      borderRadius: BorderRadius.circular(AppSizes.radius),
      onTap: onTap,
      child: SizedBox(
        width: 40,
        height: 34,
        child: Icon(icon, size: 18, color: AppColors.textPrimary),
      ),
    ),
  );
}
