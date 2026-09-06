import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/shared/widgets/post_card/main_post_widget.dart';
import '../../../navigation/presentation/bloc/navigation_bloc.dart';
import '../bloc/home_bloc.dart';
import '../../data/models/home_feed_type.dart';
import '../widgets/sliver_app_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final GlobalKey<RefreshIndicatorState> _refreshIndicatorKey =
      GlobalKey<RefreshIndicatorState>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(_onTabChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeBloc>().add(
        HomeFetchEvent(completer: Completer<void>()),
      );
    });
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabController.indexIsChanging) return;
    final type = switch (_tabController.index) {
      1 => HomeFeedType.following,
      2 => HomeFeedType.templates,
      _ => HomeFeedType.forYou,
    };
    final currentState = context.read<HomeBloc>().state;
    if (currentState is HomeSuccessState && currentState.type != type) {
      context.read<HomeBloc>().add(
        HomeFetchEvent(completer: Completer<void>(), type: type),
      );
    }
  }

  bool _onFeedScroll(ScrollNotification notification) {
    if (notification.metrics.extentAfter > 300) return false;
    final currentState = context.read<HomeBloc>().state;
    if (currentState is HomeSuccessState &&
        !currentState.isLoadingMore &&
        currentState.hasMore) {
      context.read<HomeBloc>().add(
        HomeFetchEvent(
          completer: Completer<void>(),
          type: currentState.type,
          offset: currentState.posts.length,
          reset: false,
        ),
      );
    }
    return false;
  }

  Widget _buildFeed(HomeSuccessState state) {
    if (state.posts.isEmpty && state.isLoadingMore) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.posts.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(
            height: 300,
            child: Center(
              child: Text(
                state.error.isEmpty ? 'Nothing to show you' : state.error,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          ),
        ],
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: _onFeedScroll,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: state.posts.length + (state.isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == state.posts.length) {
            return const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return PostWidget(
            postModel: state.posts[index],
            onClick: (postModel) => context.push(Routes.post, extra: postModel),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return HomeSliverAppBar(
      tabController: _tabController,
      body: RefreshIndicator(
        key: _refreshIndicatorKey,
        onRefresh: () {
          final completer = Completer<void>();
          context.read<HomeBloc>().add(HomeFetchEvent(completer: completer));
          return completer.future;
        },
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification is UserScrollNotification) {
              if (notification.direction == ScrollDirection.reverse) {
                context.read<NavigationBloc>().add(NavigationBarHideEvent());
              } else if (notification.direction == ScrollDirection.forward) {
                context.read<NavigationBloc>().add(NavigationBarShowEvent());
              }
            }
            return false;
          },
          child: BlocConsumer<HomeBloc, HomeState>(
            listener: (context, state) {},
            builder: (context, state) {
              if (state is HomeLoadingState || state is HomeInitial) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is HomeSuccessState) {
                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildFeed(state),
                    _buildFeed(state),
                    _buildFeed(state),
                  ],
                );
              }

              final errorMessage = state is HomeFailureState
                  ? state.message
                  : "Something went wrong";
              return CustomScrollView(
                slivers: [
                  SliverFillRemaining(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          errorMessage,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        TextButton(
                          onPressed: () =>
                              _refreshIndicatorKey.currentState?.show(),
                          child: const Text("Retry"),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
