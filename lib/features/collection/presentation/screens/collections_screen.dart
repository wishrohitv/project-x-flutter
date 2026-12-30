import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/cubits/app_user_cubit.dart';
import '../../../../core/shared/widgets/app_drawer_profile.dart';
import '../../../../core/shared/widgets/dialogs/auth_bottom_sheet.dart';
import '../../../../core/shared/widgets/state_views.dart';
import '../../data/models/collection_model.dart';
import '../cubit/collections_cubit.dart';
import '../widgets/collection_actions.dart';
import '../widgets/collection_card.dart';

/// The collections tab: the signed-in user's collections as cards.
///
/// Loads the list the first time the tab is shown, and again the first
/// time it's shown after another account signed in.
class CollectionsScreen extends StatefulWidget {
  const CollectionsScreen({super.key});

  @override
  State<CollectionsScreen> createState() => _CollectionsScreenState();
}

class _CollectionsScreenState extends State<CollectionsScreen> {
  bool _loadScheduled = false;

  /// Loads when the tab is visible and the list isn't loaded yet. Inactive
  /// tabs of the shell have tickers disabled, which is how this knows.
  void _loadIfNeeded(CollectionsState state, bool loggedIn) {
    final visible = TickerMode.valuesOf(context).enabled;
    if (!visible ||
        !loggedIn ||
        state.loaded ||
        state.isLoading ||
        _loadScheduled) {
      return;
    }
    _loadScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadScheduled = false;
      if (mounted) context.read<CollectionsCubit>().load();
    });
  }

  Future<void> _create() async {
    await createCollectionFlow(context);
  }

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.select((AppUserCubit cubit) => cubit.isLoggedIn);
    final state = context.watch<CollectionsCubit>().state;
    _loadIfNeeded(state, loggedIn);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: const AppDrawerProfile(),
        title: const Text('Collections'),
        actions: [
          if (loggedIn)
            IconButton(
              tooltip: 'New collection',
              onPressed: _create,
              icon: const Icon(LucideIcons.folderPlus),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: loggedIn
          ? _CollectionsBody(state: state, onCreate: _create)
          : MessageView(
              message: 'Log in to see your collections',
              icon: EneftyIcons.archive_book_outline,
              actionLabel: 'Log in',
              onAction: () => showAuthRequiredSheet(
                context,
                message: 'Log in to see your collections.',
              ),
            ),
    );
  }
}

class _CollectionsBody extends StatelessWidget {
  const _CollectionsBody({required this.state, required this.onCreate});

  final CollectionsState state;
  final VoidCallback onCreate;

  /// Cards get at least this much width before another column is added.
  static const _minCardWidth = 360.0;
  static const _maxColumns = 4;
  static const _padding = EdgeInsets.fromLTRB(12, 8, 12, 96);

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CollectionsCubit>();
    return RefreshIndicator(
      onRefresh: cubit.refresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (state.items.isEmpty) {
            return _scrollableMessage(constraints, _placeholder(cubit));
          }
          final columns = (constraints.maxWidth / _minCardWidth).floor().clamp(
            1,
            _maxColumns,
          );
          return columns == 1
              ? _list(state.items)
              : _grid(context, state.items, columns);
        },
      ),
    );
  }

  Widget _placeholder(CollectionsCubit cubit) {
    if (!state.loaded || state.isLoading) return const LoadingView();
    final error = state.error;
    if (error != null) return ErrorView(message: error, onRetry: cubit.refresh);
    return MessageView(
      message: 'No collections yet',
      icon: EneftyIcons.archive_book_outline,
      actionLabel: 'Create one',
      onAction: onCreate,
    );
  }

  /// Keeps pull-to-refresh working when there is nothing to scroll.
  Widget _scrollableMessage(BoxConstraints constraints, Widget child) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: Center(child: child),
      ),
    );
  }

  Widget _list(List<CollectionModel> items) {
    return ListView.separated(
      key: const PageStorageKey<String>('collections-list'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: _padding,
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) => CollectionCard(collection: items[index]),
    );
  }

  Widget _grid(BuildContext context, List<CollectionModel> items, int columns) {
    // Grid cells need a fixed height; leave room for larger text sizes.
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return GridView.builder(
      key: const PageStorageKey<String>('collections-grid'),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: _padding,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 100 + 56 * textScale,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) => CollectionCard(collection: items[index]),
    );
  }
}
