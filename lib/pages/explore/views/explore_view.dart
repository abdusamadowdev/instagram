import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/explore/models/explore_post_model.dart';
import 'package:team3/pages/explore/models/search_user_model.dart';
import 'package:team3/pages/explore/view_models/explore_view_model.dart';
import 'package:team3/pages/explore/widgets/explore_mosaic.dart';
import 'package:team3/pages/explore/widgets/search_user_tile.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';
import 'package:team3/shared/widgets/loading_view.dart';
import 'package:team3/shared/widgets/state_view.dart';

/// Explore мисли Instagram: сатри «Поиск», мозаикаи постҳо,
/// ҷустуҷӯи корбарон ва таърихи ҷустуҷӯ.
class ExploreView extends StatelessWidget {
  const ExploreView({super.key});

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<ExploreViewModel>(
      create: ExploreViewModel.new,
      onReady: (vm) => vm.load(),
      builder: (context, vm) => Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _SearchBar(vm: vm),
              Expanded(
                child: vm.isSearchMode
                    ? _SearchResults(vm: vm)
                    : _ExploreGrid(vm: vm),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchBar extends StatefulWidget {
  const _SearchBar({required this.vm});

  final ExploreViewModel vm;

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (_focus.hasFocus) widget.vm.enterSearch();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _cancel() {
    _controller.clear();
    _focus.unfocus();
    widget.vm.cancelSearch();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    // Матн аз таърих интихоб шуд — ба майдон менависем.
    if (vm.query.isNotEmpty && _controller.text.trim() != vm.query) {
      _controller.value = TextEditingValue(
        text: vm.query,
        selection: TextSelection.collapsed(offset: vm.query.length),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSizes.m,
        AppSizes.s,
        AppSizes.m,
        AppSizes.s,
      ),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 38,
              child: TextField(
                controller: _controller,
                focusNode: _focus,
                onChanged: vm.onQueryChanged,
                onSubmitted: vm.submitQuery,
                textInputAction: TextInputAction.search,
                style: AppTextStyles.body,
                decoration: InputDecoration(
                  hintText: 'Поиск',
                  hintStyle: AppTextStyles.secondary,
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                  suffixIcon: vm.query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(
                            Icons.cancel,
                            size: 18,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () {
                            _controller.clear();
                            vm.onQueryChanged('');
                          },
                        ),
                  filled: true,
                  fillColor: AppColors.inputFill,
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.m),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.m),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.m),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
          ),
          if (vm.isSearchMode)
            GestureDetector(
              onTap: _cancel,
              child: Padding(
                padding: const EdgeInsets.only(left: AppSizes.m),
                child: Text(
                  'Отмена',
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ExploreGrid extends StatefulWidget {
  const _ExploreGrid({required this.vm});

  final ExploreViewModel vm;

  @override
  State<_ExploreGrid> createState() => _ExploreGridState();
}

class _ExploreGridState extends State<_ExploreGrid> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 400) {
        widget.vm.loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _open(ExplorePostModel post) {
    Navigator.pushNamed(context, AppRoutes.postDetails, arguments: post.id);
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    return StateView(
      viewModel: vm,
      isEmpty: vm.posts.isEmpty,
      onRetry: vm.load,
      emptyText: 'Публикаций пока нет',
      child: RefreshIndicator(
        onRefresh: vm.load,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final tile = (constraints.maxWidth - exploreGap * 2) / 3;
            final blocks = (vm.posts.length / 5).ceil();
            final hasFooter = vm.isLoadingMore || vm.loadMoreError != null;
            return ListView.builder(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: blocks + (hasFooter ? 1 : 0),
              itemBuilder: (context, b) {
                if (b >= blocks) {
                  if (vm.loadMoreError != null) {
                    return Padding(
                      padding: const EdgeInsets.all(AppSizes.l),
                      child: Column(
                        children: [
                          Text(
                            vm.loadMoreError!,
                            textAlign: TextAlign.center,
                            style: AppTextStyles.secondary,
                          ),
                          TextButton(
                            onPressed: vm.retryLoadMore,
                            child: Text('Такрор', style: AppTextStyles.link),
                          ),
                        ],
                      ),
                    );
                  }
                  return const Padding(
                    padding: EdgeInsets.all(AppSizes.l),
                    child: LoadingView(),
                  );
                }
                final start = b * 5;
                final end = (start + 5).clamp(0, vm.posts.length);
                return Padding(
                  padding: const EdgeInsets.only(bottom: exploreGap),
                  child: ExploreMosaicBlock(
                    posts: vm.posts.sublist(start, end),
                    tileSize: tile,
                    tallOnRight: b.isEven,
                    onTap: _open,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.vm});

  final ExploreViewModel vm;

  void _openUser(BuildContext context, SearchUserModel user) {
    vm.openUser(user);
    Navigator.pushNamed(context, AppRoutes.profile, arguments: user.id);
  }

  @override
  Widget build(BuildContext context) {
    // Майдон холӣ — таърихи ҷустуҷӯ («Недавнее»).
    if (vm.query.isEmpty) return _history(context);

    if (vm.isSearchingUsers && vm.users.isEmpty) return const LoadingView();
    if (vm.users.isEmpty) {
      return Center(
        child: Text('Ничего не найдено', style: AppTextStyles.secondary),
      );
    }
    return ListView(
      children: [
        for (final user in vm.users)
          SearchUserTile(user: user, onTap: () => _openUser(context, user)),
      ],
    );
  }

  Widget _history(BuildContext context) {
    if (!vm.hasHistory) return const SizedBox.shrink();
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.l,
            AppSizes.s,
            AppSizes.s,
            AppSizes.xs,
          ),
          child: Row(
            children: [
              Expanded(child: Text('Недавнее', style: AppTextStyles.title)),
              TextButton(
                onPressed: vm.clearHistory,
                child: Text('Очистить всё', style: AppTextStyles.link),
              ),
            ],
          ),
        ),
        for (final item in vm.userHistory)
          SearchUserTile(
            user: item.user,
            onTap: () => _openUser(context, item.user),
            onRemove: () => vm.removeUserHistory(item),
          ),
        for (final item in vm.textHistory)
          ListTile(
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.divider),
              ),
              child: const Icon(Icons.search, color: AppColors.textPrimary),
            ),
            title: Text(item.text, style: AppTextStyles.body),
            trailing: IconButton(
              icon: const Icon(
                Icons.close,
                size: 20,
                color: AppColors.textSecondary,
              ),
              onPressed: () => vm.removeTextHistory(item),
            ),
            onTap: () => vm.onQueryChanged(item.text),
          ),
      ],
    );
  }
}
