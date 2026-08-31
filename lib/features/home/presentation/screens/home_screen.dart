import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/shared/widgets/post_card/main_post_widget.dart';
import '../../../navigation/bloc/navigation_bloc.dart';
import '../../bloc/home_bloc.dart';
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
  final ScrollController _scrollController = ScrollController();
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Show the refresh indicator when the screen is first displayed
    // Insure that the widget tree is built before trying to show the indicator
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshIndicatorKey.currentState?.show();
    });

    // Add scroll listener
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    // Prevent crashes by ensuring the controller is attached to the view
    if (!_scrollController.hasClients) return;
    final direction = _scrollController.position.userScrollDirection;

    if (direction == ScrollDirection.reverse) {
      context.read<NavigationBloc>().add(NavigationBarHideEvent());
    }

    if (direction == ScrollDirection.forward) {
      context.read<NavigationBloc>().add(NavigationBarShowEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return HomeSliverAppBar(
      tabController: _tabController,
      scrollController: _scrollController,
      body: RefreshIndicator(
        key: _refreshIndicatorKey,
        onRefresh: () {
          // 1. Trigger the refresh event
          final completer = Completer<void>();
          context.read<HomeBloc>().add(HomeFetchEvent(completer: completer));

          // 2. The spinner will spin until this future completes
          return completer.future;
        },
        child: BlocConsumer<HomeBloc, HomeState>(
          listener: (context, state) {},
          builder: (context, state) {
            if (state is HomeSuccessState) {
              final posts = state.posts;
              if (posts.isEmpty) {
                return Column(
                  spacing: 8.0,
                  children: [
                    Icon(Icons.cruelty_free_outlined, size: 40.0),
                    Text(
                      "Nothing to show you",
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ],
                );
              }
              return ListView.builder(
                primary:
                    true, // Tells Flutter to inherit the parent's customScrollController
                itemCount: posts.length,
                itemBuilder: (context, index) {
                  final post = posts[index];
                  return PostWidget(
                    postModel: post,
                    onClick: (postModel) =>
                        context.goNamed(Routes.post, extra: postModel),
                  );
                },
              );
            }
            return Center(
              child: Column(
                children: [
                  Text(
                    "Something went wrong",
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  TextButton(
                    onPressed: () {
                      _refreshIndicatorKey.currentState?.show();
                    },
                    child: Text("Retry"),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
