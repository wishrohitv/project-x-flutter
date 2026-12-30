import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../widgets/state_views.dart';
import 'paged_cubit.dart';

/// A scrolling list backed by a [PagedCubit].
///
/// Shows loading, error and empty states, supports pull-to-refresh (also
/// with a mouse on web), and loads the next page when the end of the list
/// comes into view.
class PagedListView<T> extends StatelessWidget {
  const PagedListView({
    super.key,
    required this.cubit,
    required this.itemBuilder,
    this.emptyMessage = 'Nothing here yet',
    this.emptyIcon,
    this.filter,
    this.header,
    this.padding = const EdgeInsets.only(bottom: 96),
    this.separator,
    this.physics,
    this.shrinkWrap = false,
    this.enableRefresh = true,
  });

  final PagedCubit<T> cubit;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyMessage;
  final IconData? emptyIcon;

  /// Hides items without removing them from the cubit.
  final bool Function(T item)? filter;

  /// Shown above the items, and above the empty or error message.
  final Widget? header;
  final EdgeInsetsGeometry padding;
  final Widget? separator;
  final ScrollPhysics? physics;
  final bool shrinkWrap;
  final bool enableRefresh;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PagedCubit<T>, PagedState<T>>(
      bloc: cubit,
      builder: (context, state) {
        final items = filter == null
            ? state.items
            : state.items.where(filter!).toList();
        final list = _buildList(context, state, items);
        if (!enableRefresh) return list;
        return RefreshIndicator(onRefresh: cubit.refresh, child: list);
      },
    );
  }

  Widget _buildList(BuildContext context, PagedState<T> state, List<T> items) {
    final hasHeader = header != null;
    final Widget? placeholder;
    if (items.isEmpty) {
      if (!state.loaded || (state.isLoading && state.error == null)) {
        placeholder = const LoadingView();
      } else if (state.error != null) {
        placeholder = ErrorView(message: state.error!, onRetry: cubit.refresh);
      } else if (state.hasMore && state.loadMoreError == null) {
        // Everything on the loaded pages was filtered out: keep loading.
        WidgetsBinding.instance.addPostFrameCallback((_) => cubit.loadMore());
        placeholder = const LoadingView();
      } else {
        placeholder = MessageView(message: emptyMessage, icon: emptyIcon);
      }
    } else {
      placeholder = null;
    }

    final leading = hasHeader ? 1 : 0;
    final itemCount = leading + (placeholder != null ? 1 : items.length + 1);

    return ListView.builder(
      physics: physics ?? const AlwaysScrollableScrollPhysics(),
      shrinkWrap: shrinkWrap,
      padding: padding,
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (hasHeader && index == 0) return header!;
        final position = index - leading;
        if (placeholder != null) return placeholder;
        if (position == items.length) return _footer(context, state);
        final child = itemBuilder(context, items[position]);
        if (separator == null || position == items.length - 1) return child;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [child, separator!],
        );
      },
    );
  }

  Widget _footer(BuildContext context, PagedState<T> state) {
    // A failed "load more", or a failed refresh while older items are still
    // shown. Either way, say why nothing more loads instead of spinning.
    final error = state.loadMoreError ?? (state.isLoading ? null : state.error);
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              error,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            TextButton(
              onPressed: state.loadMoreError != null
                  ? cubit.retryLoadMore
                  : cubit.refresh,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }
    if (state.hasMore) {
      // The footer is only built when it's close to the viewport.
      WidgetsBinding.instance.addPostFrameCallback((_) => cubit.loadMore());
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return const SizedBox(height: 24);
  }
}
