import 'dart:async';

import 'package:cached_network_image_ce/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/search_bloc.dart';
import '../../data/models/domain/search_users_model.dart';
import '../../data/models/domain/suggetion_model.dart';
import '../widgets/autocomplete_search_field.dart';
import '../../../../core/router/routes.dart';
import 'package:go_router/go_router.dart';

class SearchResultScreen extends StatefulWidget {
  final String searchText;
  const SearchResultScreen({super.key, required this.searchText});

  @override
  State<SearchResultScreen> createState() => _SearchResultScreenState();
}

class _SearchResultScreenState extends State<SearchResultScreen>
    with SingleTickerProviderStateMixin {
  Timer? _debounce;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // Fetch data
    if (widget.searchText.isNotEmpty) {
      onSearchClick(widget.searchText);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void onSearchClick(String value) {
    if (value.trim().isEmpty) return;
    context.read<SearchBloc>().add(SearchRequestedEvent(value));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        title: BlocSelector<SearchBloc, SearchState, List<SuggetionModel>>(
          selector: (state) => state.suggetions,
          builder: (context, state) {
            final suggetions = state;
            return AutocompleteSearchField(
              initalText: widget.searchText,
              suggetions: suggetions,
              onSearchClick: onSearchClick,
              onChange: (value) {
                if (value.trim().isEmpty) return;
                if (_debounce != null && _debounce!.isActive) {
                  _debounce!.cancel();
                }
                _debounce = Timer(const Duration(milliseconds: 700), () {
                  context.read<SearchBloc>().add(
                    SearchInputSuggetionRequestedEvent(value),
                  );
                });
              },
            );
          },
        ),
        actions: [
          IconButton(onPressed: () {}, icon: Icon(Icons.filter_list_outlined)),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48.0,
            child: TabBar(
              controller: _tabController,
              tabs: [
                Tab(text: "Top"),
                Tab(text: "Latest"),
                Tab(text: "People"),
              ],
            ),
          ),
          BlocSelector<SearchBloc, SearchState, List<SearchUsersModel>>(
            selector: (state) => state.searchUsers,
            builder: (context, state) {
              List<SearchUsersModel> users = state;
              return Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    ListView.builder(
                      itemCount: users.length,
                      itemBuilder: (context, index) {
                        final user = users[index];
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          onTap: () =>
                              context.push(Routes.profile(user.username)),
                          leading: CircleAvatar(
                            backgroundImage: CachedNetworkImageProvider(
                              user.profile_img_url,
                            ),
                          ),
                          title: Text(
                            user.name ?? user.username,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          subtitle: Text(
                            "@${user.username}",
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          trailing: TextButton(
                            onPressed: () {},
                            child: Text(
                              user.is_following ? "Unfollow" : "Follow",
                            ),
                          ),
                        );
                      },
                    ),
                    Column(children: [Text("Latest")]),
                    Column(children: [Text("People")]),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
