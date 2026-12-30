import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/cubits/app_user_cubit.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/shared/widgets/app_drawer_profile.dart';
import '../../../../core/shared/widgets/dialogs/auth_bottom_sheet.dart';
import '../../../../core/shared/widgets/drawer_menu.dart';
import '../../../../core/shared/widgets/responsive_page.dart';
import '../bloc/navigation_bloc.dart';
import '../widgets/bottom_button.dart';

const _animationDuration = Duration(milliseconds: 250);

/// A tab of the shell. The order matches the router's branches.
class _Destination {
  const _Destination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.loginMessage,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// Shown to guests instead of opening the tab. Null for public tabs.
  final String? loginMessage;
}

const _destinations = [
  _Destination(
    label: 'Home',
    icon: EneftyIcons.home_3_outline,
    selectedIcon: EneftyIcons.home_3_bold,
  ),
  _Destination(
    label: 'Search',
    icon: EneftyIcons.search_normal_outline,
    selectedIcon: EneftyIcons.search_normal_bold,
  ),
  _Destination(
    label: 'Notifications',
    icon: EneftyIcons.notification_bing_outline,
    selectedIcon: EneftyIcons.notification_bing_bold,
    loginMessage: 'Log in to see your notifications.',
  ),
  _Destination(
    label: 'Collections',
    icon: EneftyIcons.archive_book_outline,
    selectedIcon: EneftyIcons.archive_book_bold,
    loginMessage: 'Log in to see your collections.',
  ),
];

/// The shell around the four tab branches: 0 home, 1 search,
/// 2 notifications, 3 collections.
///
/// The selected tab always comes from [StatefulNavigationShell.currentIndex],
/// so browser back and forward stay in sync with the bar.
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  /// Windows at least this wide get a navigation rail instead of the
  /// bottom bar.
  static const wideLayoutWidth = 900.0;

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  bool? _wasWide;

  @override
  void didUpdateWidget(covariant MainNavigationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.navigationShell.currentIndex !=
        widget.navigationShell.currentIndex) {
      // The bar hidden by scrolling one tab must not stay hidden on another.
      context.read<NavigationBloc>().add(const NavigationBarShowEvent());
    }
  }

  void _select(int index) {
    final loginMessage = _destinations[index].loginMessage;
    if (loginMessage != null && !context.read<AppUserCubit>().isLoggedIn) {
      showAuthRequiredSheet(context, message: loginMessage);
      return;
    }
    final shell = widget.navigationShell;
    // Tapping the current tab goes back to the root of its branch.
    shell.goBranch(index, initialLocation: index == shell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final isWide =
        MediaQuery.sizeOf(context).width >=
        MainNavigationScreen.wideLayoutWidth;
    if (_wasWide == true && !isWide) {
      // Scrolling may have "hidden" the bar while the rail was shown.
      context.read<NavigationBloc>().add(const NavigationBarShowEvent());
    }
    _wasWide = isWide;
    final currentIndex = widget.navigationShell.currentIndex;
    return Scaffold(
      key: appDrawerScaffoldKey,
      drawer: const DrawerMenu(),
      body: isWide
          ? Row(
              children: [
                _SideRail(currentIndex: currentIndex, onSelect: _select),
                const VerticalDivider(width: 1, thickness: 0.5),
                Expanded(child: ResponsivePage(child: widget.navigationShell)),
              ],
            )
          : widget.navigationShell,
      bottomNavigationBar: isWide
          ? null
          : _BottomBar(currentIndex: currentIndex, onSelect: _select),
      floatingActionButton: _NewPostButton(alwaysVisible: isWide),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.currentIndex, required this.onSelect});

  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final visible = context.select(
      (NavigationBloc bloc) => bloc.state.showBottomBar,
    );
    final theme = Theme.of(context);
    final bar = DecoratedBox(
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant, width: 0.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              for (var index = 0; index < _destinations.length; index++)
                Expanded(
                  child: BottomButton(
                    icon: _destinations[index].icon,
                    selectedIcon: _destinations[index].selectedIcon,
                    label: _destinations[index].label,
                    isSelected: index == currentIndex,
                    onTap: () => onSelect(index),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return _Hideable(
      visible: visible,
      child: ClipRect(
        child: AnimatedAlign(
          duration: _animationDuration,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          heightFactor: visible ? 1 : 0,
          child: bar,
        ),
      ),
    );
  }
}

class _SideRail extends StatelessWidget {
  const _SideRail({required this.currentIndex, required this.onSelect});

  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      right: false,
      child: NavigationRail(
        selectedIndex: currentIndex,
        onDestinationSelected: onSelect,
        labelType: NavigationRailLabelType.all,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        destinations: [
          for (final destination in _destinations)
            NavigationRailDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.selectedIcon),
              label: Text(destination.label),
            ),
        ],
      ),
    );
  }
}

class _NewPostButton extends StatelessWidget {
  const _NewPostButton({required this.alwaysVisible});

  /// Wide layouts never hide the button.
  final bool alwaysVisible;

  @override
  Widget build(BuildContext context) {
    final barVisible = context.select(
      (NavigationBloc bloc) => bloc.state.showBottomBar,
    );
    final visible = alwaysVisible || barVisible;
    final colors = Theme.of(context).colorScheme;
    return _Hideable(
      visible: visible,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0, 2),
        duration: _animationDuration,
        curve: Curves.easeOutCubic,
        child: AnimatedScale(
          scale: visible ? 1 : 0,
          duration: _animationDuration,
          curve: Curves.easeOutCubic,
          child: FloatingActionButton(
            tooltip: 'New post',
            backgroundColor: colors.primary,
            foregroundColor: colors.onPrimary,
            shape: const CircleBorder(),
            onPressed: () {
              if (ensureLoggedIn(context, message: 'Log in to post.')) {
                context.push(Routes.compose);
              }
            },
            child: const Icon(Icons.add, size: 32),
          ),
        ),
      ),
    );
  }
}

/// Keeps hidden controls out of taps, keyboard focus and screen readers.
class _Hideable extends StatelessWidget {
  const _Hideable({required this.visible, required this.child});

  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !visible,
      child: ExcludeFocus(
        excluding: !visible,
        child: ExcludeSemantics(excluding: !visible, child: child),
      ),
    );
  }
}
