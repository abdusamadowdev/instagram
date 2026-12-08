import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/explore/views/explore_view.dart';
import 'package:team3/pages/home_page/views/home_view.dart';
import 'package:team3/pages/profile/views/profile_view.dart';
import 'package:team3/pages/reels/views/reels_view.dart';
import 'package:team3/pages/stories/views/stories_bar_view.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_icons.dart';
import 'package:team3/shared/design/app_sizes.dart';

/// Менюи поён мисли Instagram: Home · Search · ➕ · Reels · Profile.
/// «➕» таб нест — экрани пости навро мекушояд.
/// Сатри stories ба Home ҳамчун `header` дода мешавад — Home stories-ро import намекунад.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.tabs});

  /// Барои тестҳо/скриншотҳо: табҳои дигар (Home, Explore, Reels, Profile).
  final List<Widget>? tabs;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  static const List<Widget> _tabs = [
    HomeView(header: StoriesBarView()),
    ExploreView(),
    ReelsView(),
    ProfileView(),
  ];

  /// Тартиби тугмаҳо дар меню → таб (null — «➕»).
  static const List<int?> _buttonToTab = [0, 1, null, 2, 3];

  int get _selectedButton => _buttonToTab.indexOf(_tab);

  void _onTap(int button) {
    final tab = _buttonToTab[button];
    if (tab == null) {
      Navigator.pushNamed(context, AppRoutes.newPost);
    } else {
      setState(() => _tab = tab);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = _tab == 2; // Reels — заминаи сиёҳ
    final iconColor = dark ? AppColors.onDark : AppColors.textPrimary;

    return Scaffold(
      body: IndexedStack(index: _tab, children: widget.tabs ?? _tabs),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: dark ? AppColors.dark : AppColors.background,
          border: Border(
            top: BorderSide(
              color: dark ? AppColors.dark : AppColors.divider,
              width: 0.5,
            ),
          ),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 50,
            child: Row(
              children: [
                for (var i = 0; i < _buttonToTab.length; i++)
                  Expanded(
                    child: InkResponse(
                      onTap: () => _onTap(i),
                      child: Icon(
                        _icon(i, selected: i == _selectedButton),
                        size: AppSizes.icon + 1,
                        color: iconColor,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _icon(int button, {required bool selected}) => switch (button) {
    0 => selected ? AppIcons.homeActive : AppIcons.home,
    1 => selected ? AppIcons.searchActive : AppIcons.search,
    2 => AppIcons.add,
    3 => selected ? AppIcons.reelsActive : AppIcons.reels,
    _ => selected ? AppIcons.profileActive : AppIcons.profile,
  };
}
