import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/shared/widgets/app_drawer_profile.dart';
import '../../data/models/domain/trending_hashtag_model.dart';
import '../widgets/autocomplete_search_field.dart';
import '../../bloc/search_bloc.dart';
import '../../data/models/domain/suggetion_model.dart';
import '../widgets/trending_hashtag_widget.dart';
import 'search_result_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  Timer? _debounce;
  @override
  void initState() {
    super.initState();
    context.read<SearchBloc>().add(SearchTrendingRequestedEvent());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        leading: AppDrawerProfile(),

        title: BlocSelector<SearchBloc, SearchState, List<SuggetionModel>>(
          selector: (state) => state.suggetions,
          builder: (context, state) {
            final suggetions = state;
            return AutocompleteSearchField(
              suggetions: suggetions,
              onSearchClick: (value) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SearchResultScreen(searchText: value),
                  ),
                );
              },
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
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () {
            return Future.delayed(
              Duration(seconds: 2),
              () => context.read<SearchBloc>().add(
                SearchTrendingRequestedEvent(),
              ),
            );
          },
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Topics
                  Text("Topics", style: TextStyle(fontSize: 24.0)),
                  Text("Prime minister takes oath to PM"),
                  Text("Prime minister takes oath to PM"),
                  Text("Prime minister takes oath to PM"),
                  Text("Prime minister takes oath to PM"),
                  // Trendins
                  Text("Trending todays", style: TextStyle(fontSize: 24.0)),
                  BlocSelector<
                    SearchBloc,
                    SearchState,
                    List<TrendingHashtagModel>
                  >(
                    selector: (state) => state.trendingHashTags,
                    builder: (context, state) {
                      return Column(
                        children: [
                          ...state.map(
                            (tags) => TrendingHashtagWidget(model: tags),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
