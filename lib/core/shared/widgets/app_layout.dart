import 'dart:math' as math;

import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../cubits/app_user_cubit.dart';
import '../../router/routes.dart';
import 'dialogs/auth_bottom_sheet.dart';
import 'dialogs/confirm_dialog.dart';
import 'user_avatar.dart';

/// From this window width the persistent sidebar replaces the bottom bar and
/// the drawer. It shows icons only until [labeledSidebarLayoutWidth].
const double wideLayoutWidth = 600;

/// From this window width the sidebar shows labels.
const double labeledSidebarLayoutWidth = 750;

/// From this window width the side panel appears on the right.
const double sidePanelLayoutWidth = 1024;

/// Widest the page column gets.
const double pageMaxWidth = 600;

const double _compactSidebarWidth = 80;
const double _labeledSidebarWidth = 240;
const double _sidePanelMinWidth = 290;
const double _sidePanelMaxWidth = 350;

bool isWideLayout(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= wideLayoutWidth;

/// Frame around every main screen (tabs, posts, profiles, settings).
///
/// Below [wideLayoutWidth] the page fills the window; the tabs bring their
/// own bottom bar and drawer. Wider windows put a sidebar that stays in place
/// while pages change right next to the page column, and from
/// [sidePanelLayoutWidth] the [sidePanel] after it. The three are centered as
/// one group, so extra width goes to the window's edges, never between them.
class AppLayout extends StatelessWidget {
  const AppLayout({super.key, required this.child, this.sidePanel});

  final Widget child;

  /// Shown on the right from [sidePanelLayoutWidth], for example search and
  /// trends.
  final Widget? sidePanel;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < wideLayoutWidth) return child;
    final labeled = width >= labeledSidebarLayoutWidth;
    final sidebarWidth = labeled ? _labeledSidebarWidth : _compactSidebarWidth;
    final panel = width >= sidePanelLayoutWidth ? sidePanel : null;
    // The panel starts at its narrowest and grows once the page column is
    // at its widest.
    final panelWidth = panel == null
        ? 0.0
        : (width - sidebarWidth - pageMaxWidth)
              .clamp(_sidePanelMinWidth, _sidePanelMaxWidth)
              .toDouble();
    final pageWidth = math.min(pageMaxWidth, width - sidebarWidth - panelWidth);
    final theme = Theme.of(context);
    final edge = BorderSide(color: theme.dividerColor, width: 0.5);
    return Material(
      color: theme.scaffoldBackgroundColor,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: sidebarWidth,
            child: _Sidebar(extended: labeled),
          ),
          SizedBox(
            width: pageWidth,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: Border(left: edge, right: edge),
              ),
              // A route's barrier hides the semantics of everything painted
              // before it, up to the nearest container. Without this one,
              // screen readers would lose the sidebar.
              child: Semantics(container: true, child: child),
            ),
          ),
          if (panel != null) SizedBox(width: panelWidth, child: panel),
        ],
      ),
    );
  }
}

class _Item {
  const _Item({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.location,
    this.isTab = false,
    this.loginMessage,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// Where the item goes. Profile items are built per user.
  final String location;

  /// Tabs switch the tab shell; other items open a page on top of it.
  final bool isTab;

  /// Shown to guests instead of opening the page. Null for public pages.
  final String? loginMessage;
}

List<_Item> _items(String? username) => [
  const _Item(
    label: 'Home',
    icon: EneftyIcons.home_3_outline,
    selectedIcon: EneftyIcons.home_3_bold,
    location: Routes.home,
    isTab: true,
  ),
  const _Item(
    label: 'Search',
    icon: EneftyIcons.search_normal_outline,
    selectedIcon: EneftyIcons.search_normal_bold,
    location: Routes.search,
    isTab: true,
  ),
  const _Item(
    label: 'Notifications',
    icon: EneftyIcons.notification_bing_outline,
    selectedIcon: EneftyIcons.notification_bing_bold,
    location: Routes.notifications,
    isTab: true,
    loginMessage: 'Log in to see your notifications.',
  ),
  const _Item(
    label: 'Collections',
    icon: EneftyIcons.archive_book_outline,
    selectedIcon: EneftyIcons.archive_book_bold,
    location: Routes.collections,
    isTab: true,
    loginMessage: 'Log in to see your collections.',
  ),
  const _Item(
    label: 'Bookmarks',
    icon: EneftyIcons.bookmark_2_outline,
    selectedIcon: EneftyIcons.bookmark_2_bold,
    location: Routes.bookmarks,
    loginMessage: 'Log in to see your bookmarks.',
  ),
  _Item(
    label: 'Profile',
    icon: EneftyIcons.profile_circle_outline,
    selectedIcon: EneftyIcons.profile_circle_bold,
    location: username == null ? Routes.login : Routes.profile(username),
    loginMessage: 'Log in to see your profile.',
  ),
  const _Item(
    label: 'Settings',
    icon: EneftyIcons.setting_2_outline,
    selectedIcon: EneftyIcons.setting_2_bold,
    location: Routes.settings,
  ),
];

/// Which item a path belongs to, or null (for example someone else's
/// profile or a post). Indexes follow [_items].
int? _selectedIndex(String path, String? username) {
  bool under(String root) => path == root || path.startsWith('$root/');
  if (under(Routes.home)) return 0;
  if (under(Routes.search) || path.startsWith('/hashtag/')) return 1;
  if (under(Routes.notifications)) return 2;
  if (under(Routes.collections)) return 3;
  if (path == Routes.bookmarks) return 4;
  if (username != null) {
    final profile = Routes.profile(username);
    if (path == profile ||
        path.startsWith('$profile/') ||
        path == Routes.likedPosts ||
        path == Routes.myTemplates) {
      return 5;
    }
  }
  if (under(Routes.settings)) return 6;
  return null;
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.extended});

  final bool extended;

  void _open(BuildContext context, _Item item, String currentPath) {
    final message = item.loginMessage;
    if (message != null && !ensureLoggedIn(context, message: message)) return;
    if (item.location == currentPath) return;
    if (item.isTab) {
      // Leaves any page opened on top of the tabs.
      context.go(item.location);
    } else if (context.canPop()) {
      // Swap the page on top instead of stacking sidebar pages.
      context.pushReplacement(item.location);
    } else {
      context.push(item.location);
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = GoRouter.of(context);
    final user = context.select((AppUserCubit cubit) => cubit.user);
    return ListenableBuilder(
      listenable: router.routerDelegate,
      builder: (context, _) {
        final path = router.state.uri.path;
        final items = _items(user?.username);
        final selected = _selectedIndex(path, user?.username);
        final alignment = extended
            ? CrossAxisAlignment.stretch
            : CrossAxisAlignment.center;
        // The page column draws the line between the sidebar and the page.
        return SizedBox.expand(
          child: SafeArea(
            right: false,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: extended ? 12 : 8,
                vertical: 12,
              ),
              child: Column(
                crossAxisAlignment: alignment,
                children: [
                  // Scrolls on short windows; the account stays at the bottom.
                  Expanded(
                    child: SingleChildScrollView(
                      primary: false,
                      child: Column(
                        crossAxisAlignment: alignment,
                        children: [
                          _Logo(extended: extended),
                          const SizedBox(height: 8),
                          for (var i = 0; i < items.length; i++)
                            _SidebarTile(
                              item: items[i],
                              selected: i == selected,
                              extended: extended,
                              onTap: () => _open(context, items[i], path),
                            ),
                          const SizedBox(height: 16),
                          _PostButton(extended: extended),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _AccountSection(extended: extended),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.extended});

  final bool extended;

  @override
  Widget build(BuildContext context) {
    final logo = ClipOval(
      child: Image.asset(
        'assets/mascots/beluga.png',
        width: 40,
        height: 40,
        fit: BoxFit.cover,
        semanticLabel: 'memer.in',
      ),
    );
    return Align(
      alignment: extended ? Alignment.centerLeft : Alignment.center,
      child: Tooltip(
        message: 'Home',
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => context.go(Routes.home),
          child: Padding(padding: const EdgeInsets.all(8), child: logo),
        ),
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.item,
    required this.selected,
    required this.extended,
    required this.onTap,
  });

  final _Item item;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final color = selected ? colors.primary : colors.onSurface;
    final icon = Icon(
      selected ? item.selectedIcon : item.icon,
      color: color,
      size: 26,
    );
    final content = extended
        ? Row(
            children: [
              icon,
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: color,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          )
        : icon;
    final tile = Material(
      color: selected
          ? colors.primaryContainer.withValues(alpha: 0.5)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: extended ? 16 : 14,
            vertical: 12,
          ),
          child: content,
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      // One node per item. It needs its own tap action because
      // excludeSemantics also drops the InkWell's.
      child: Semantics(
        button: true,
        selected: selected,
        label: item.label,
        onTap: onTap,
        excludeSemantics: true,
        // Icon-only items name themselves on hover.
        child: extended ? tile : Tooltip(message: item.label, child: tile),
      ),
    );
  }
}

class _PostButton extends StatelessWidget {
  const _PostButton({required this.extended});

  final bool extended;

  void _compose(BuildContext context) {
    if (ensureLoggedIn(context, message: 'Log in to post.')) {
      context.push(Routes.compose);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (extended) {
      return FilledButton.icon(
        onPressed: () => _compose(context),
        icon: const Icon(Icons.add),
        label: const Text('Post'),
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
      );
    }
    final colors = Theme.of(context).colorScheme;
    return IconButton.filled(
      tooltip: 'New post',
      onPressed: () => _compose(context),
      style: IconButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        minimumSize: const Size(52, 52),
      ),
      icon: const Icon(Icons.add, size: 28),
    );
  }
}

enum _AccountAction { likedPosts, templates, logOut }

/// The signed-in user at the bottom of the sidebar, with a small menu; or
/// log in and sign up buttons for guests.
class _AccountSection extends StatelessWidget {
  const _AccountSection({required this.extended});

  final bool extended;

  Future<void> _onAction(BuildContext context, _AccountAction action) async {
    switch (action) {
      case _AccountAction.likedPosts:
        context.push(Routes.likedPosts);
      case _AccountAction.templates:
        context.push(Routes.myTemplates);
      case _AccountAction.logOut:
        final confirmed = await showConfirmDialog(
          context,
          title: 'Log out?',
          message: 'You can log back in at any time.',
          confirmLabel: 'Log out',
        );
        if (confirmed && context.mounted) {
          context.read<AuthBloc>().add(const AuthLogoutRequested());
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.select((AppUserCubit cubit) => cubit.user);
    final theme = Theme.of(context);
    if (user == null) {
      if (!extended) {
        return IconButton(
          tooltip: 'Log in',
          onPressed: () => context.push(Routes.login),
          icon: const Icon(LucideIcons.logIn),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton(
            onPressed: () => context.push(Routes.login),
            child: const Text('Log in'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.push(Routes.signup),
            child: const Text('Create an account'),
          ),
        ],
      );
    }

    final avatar = UserAvatar(
      url: user.profileImgUrl,
      name: user.displayName,
      radius: 20,
    );
    return PopupMenuButton<_AccountAction>(
      tooltip: 'Account menu',
      position: PopupMenuPosition.over,
      onSelected: (action) => _onAction(context, action),
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: _AccountAction.likedPosts,
          child: Text('Liked posts'),
        ),
        const PopupMenuItem(
          value: _AccountAction.templates,
          child: Text('Your templates'),
        ),
        PopupMenuItem(
          value: _AccountAction.logOut,
          child: Text('Log out @${user.username}'),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: extended
            ? Row(
                children: [
                  avatar,
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall,
                        ),
                        Text(
                          '@${user.username}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(LucideIcons.ellipsis, size: 18),
                ],
              )
            : avatar,
      ),
    );
  }
}
