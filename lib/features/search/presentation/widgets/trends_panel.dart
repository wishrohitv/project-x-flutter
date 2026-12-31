import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/cubits/app_user_cubit.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/shared/widgets/user/user_tile.dart';
import '../../../domains/user/cubit/user_relations_cubit.dart';
import '../cubit/trends_cubit.dart';
import 'panel_search_box.dart';
import 'trending_hashtag_tile.dart';

/// The panel on the right of wide windows: a search box, then trending
/// people, then trending hashtags.
///
/// The search pages have their own field, so the box is hidden there, and
/// the search tab already lists the trending hashtags.
class TrendsPanel extends StatefulWidget {
  const TrendsPanel({super.key});

  @override
  State<TrendsPanel> createState() => _TrendsPanelState();
}

class _TrendsPanelState extends State<TrendsPanel> {
  @override
  void initState() {
    super.initState();
    // Asks the server only for lists that are missing or stale.
    context.read<TrendsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final router = GoRouter.of(context);
    return ListenableBuilder(
      listenable: router.routerDelegate,
      builder: (context, _) {
        final path = router.state.uri.path;
        final onSearchTab = path == Routes.search;
        final showSearchBox = !onSearchTab && path != Routes.searchResultsPath;
        return SafeArea(
          left: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (showSearchBox) ...[
                  const PanelSearchBox(),
                  const SizedBox(height: 12),
                ],
                Expanded(
                  child: SingleChildScrollView(
                    primary: false,
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _TrendingPeopleCard(),
                        if (!onSearchTab) ...[
                          const SizedBox(height: 16),
                          const _TrendingHashtagsCard(),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TrendingPeopleCard extends StatelessWidget {
  const _TrendingPeopleCard();

  @override
  Widget build(BuildContext context) {
    final section = context.select((TrendsCubit cubit) => cubit.state.people);
    final me = context.select((AppUserCubit cubit) => cubit.user?.userId);
    final relations = context.watch<UserRelationsCubit>().state;
    // The server leaves these out too, but the list may predate a block.
    final people = [
      for (final user in section.items)
        if (user.userId != me && !relations.isBlocked(user.userId)) user,
    ];
    if (section.status == TrendsStatus.success && people.isEmpty) {
      return const SizedBox.shrink();
    }
    final Widget body;
    if (people.isNotEmpty) {
      body = Column(
        children: [for (final user in people) UserTile(user: user)],
      );
    } else if (section.status == TrendsStatus.failure) {
      body = _PanelError(
        message: section.error ?? '',
        onRetry: context.read<TrendsCubit>().retryPeople,
      );
    } else {
      body = const _PanelProgress();
    }
    return _PanelCard(title: 'Trending people', child: body);
  }
}

class _TrendingHashtagsCard extends StatelessWidget {
  const _TrendingHashtagsCard();

  /// Hashtags listed here; the search tab lists all of them.
  static const _shown = 6;

  @override
  Widget build(BuildContext context) {
    final section = context.select((TrendsCubit cubit) => cubit.state.hashtags);
    final hashtags = section.items;
    final Widget body;
    if (section.status == TrendsStatus.success && hashtags.isEmpty) {
      body = Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: Text(
          'No hashtags yet. Tags like #memes in public posts show up here.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      );
    } else if (hashtags.isNotEmpty) {
      body = Column(
        children: [
          for (final hashtag in hashtags.take(_shown))
            TrendingHashtagTile(hashtag: hashtag),
        ],
      );
    } else if (section.status == TrendsStatus.failure) {
      body = _PanelError(
        message: section.error ?? '',
        onRetry: context.read<TrendsCubit>().retryHashtags,
      );
    } else {
      body = const _PanelProgress();
    }
    return _PanelCard(
      title: 'Trending hashtags',
      footer: hashtags.length > _shown
          ? _ShowMore(onTap: () => context.go(Routes.search))
          : null,
      child: body,
    );
  }
}

/// A rounded, outlined box with a title, like the cards in X's sidebar.
class _PanelCard extends StatelessWidget {
  const _PanelCard({required this.title, required this.child, this.footer});

  final String title;
  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            child,
            ?footer,
          ],
        ),
      ),
    );
  }
}

class _ShowMore extends StatelessWidget {
  const _ShowMore({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Text('Show more', style: TextStyle(color: colors.primary)),
      ),
    );
  }
}

class _PanelProgress extends StatelessWidget {
  const _PanelProgress();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: Center(
        child: SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }
}

class _PanelError extends StatelessWidget {
  const _PanelError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(message, style: Theme.of(context).textTheme.bodySmall),
          ),
          TextButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
