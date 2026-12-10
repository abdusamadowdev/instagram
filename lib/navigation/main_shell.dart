import 'package:flutter/material.dart';
import 'package:team3/pages/chat/views/chats_view.dart';
import 'package:team3/pages/explore/views/explore_view.dart';
import 'package:team3/pages/home_page/views/home_view.dart';
import 'package:team3/pages/profile/views/profile_view.dart';
import 'package:team3/pages/reels/views/reels_view.dart';
import 'package:team3/pages/stories/views/stories_bar_view.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/widgets/avatar_view.dart';

/// Менюи поён мисли Instagram-и ҳозира: Home · Reels · Messages · Search · Profile.
/// «➕» (пости нав) дар AppBar-и Home аст.
/// Сатри stories ба Home ҳамчун `header` дода мешавад — Home stories-ро import намекунад.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.tabs});

  /// Барои тестҳо/скриншотҳо: 5 таб (Home, Reels, Messages, Search, Profile).
  final List<Widget>? tabs;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  static const List<Widget> _tabs = [
    HomeView(header: StoriesBarView()),
    ReelsView(),
    ChatsView(),
    ExploreView(),
    ProfileView(),
  ];

  @override
  Widget build(BuildContext context) {
    final tabs = widget.tabs ?? _tabs;
    // Дар Reels — сатри ҳамвор дар тамоми паҳно (мисли Instagram),
    // дар дигар саҳифаҳо — ҳаби мудаввари шинокунанда.
    final flat = _tab == 1;
    final items = Row(
      children: [
        for (var i = 0; i < tabs.length; i++)
          Expanded(child: _tabButton(i, selected: i == _tab)),
      ],
    );
    return Scaffold(
      // Саҳифа то поёни экран меравад, меню болои он «шино мекунад».
      extendBody: !flat,
      body: IndexedStack(index: _tab, children: tabs),
      bottomNavigationBar: flat
          ? ColoredBox(
              color: AppColors.background,
              child: SafeArea(
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Container(
                      height: 60,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.s,
                        vertical: AppSizes.s - 2,
                      ),
                      child: items,
                    ),
                  ),
                ),
              ),
            )
          : SafeArea(
              minimum: const EdgeInsets.only(bottom: AppSizes.m),
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  // Дар экрани васеъ (компютер) меню дар марказ мемонад.
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Container(
                    height: 64,
                    margin: const EdgeInsets.symmetric(horizontal: AppSizes.l),
                    padding: const EdgeInsets.all(AppSizes.s - 2),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(32),
                      boxShadow: const [
                        BoxShadow(color: AppColors.overlay, blurRadius: 16),
                      ],
                    ),
                    child: items,
                  ),
                ),
              ),
            ),
    );
  }

  /// Таби интихобшуда заминаи равшантар (ҳаб) мегирад.
  Widget _tabButton(int i, {required bool selected}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _tab = i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: selected ? AppColors.inputFill : AppColors.transparent,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Center(child: _button(i, selected: selected)),
      ),
    );
  }

  Widget _button(int i, {required bool selected}) {
    if (i == 4) {
      // Profile — доираи расм, интихобшуда бо ҳалқаи сафед.
      return Container(
        padding: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.textPrimary : AppColors.transparent,
            width: 1.5,
          ),
        ),
        child: const AvatarView(image: null, size: 32),
      );
    }
    final icon = switch (i) {
      0 => selected ? AppIcons.homeActive : AppIcons.home,
      1 => selected ? AppIcons.reelsActive : AppIcons.reels,
      2 => selected ? AppIcons.messagesActive : AppIcons.messages,
      _ => selected ? AppIcons.searchActive : AppIcons.search,
    };
    return Icon(icon, size: AppSizes.icon + 5, color: AppColors.textPrimary);
  }
}
