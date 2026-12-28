import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/shared/widgets/app_drawer_profile.dart';
import '../../data/models/domain/trending_hashtag_model.dart';
import '../widgets/autocomplete_search_field.dart';
import '../bloc/search_bloc.dart';
import '../../data/models/domain/suggetion_model.dart';
import '../widgets/trending_hashtag_widget.dart';
import '../../data/models/domain/news_story_model.dart';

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
    context.read<SearchBloc>().add(SearchNewsRequestedEvent());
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
                context.push(Routes.searchResult, extra: value);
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
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Discover",
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Find people, conversations, and ideas worth following.",
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Topics",
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children:
                        [
                              "Technology",
                              "Design",
                              "Memes",
                              "Gaming",
                              "Culture",
                              "Sports",
                            ]
                            .map(
                              (topic) => ActionChip(
                                label: Text(topic),
                                onPressed: () => context.push(
                                  Routes.searchResult,
                                  extra: topic,
                                ),
                              ),
                            )
                            .toList(),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Top news",
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      Text(
                        "Live",
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  BlocSelector<SearchBloc, SearchState, List<NewsStoryModel>>(
                    selector: (state) => state.topNews,
                    builder: (context, news) {
                      if (news.isEmpty) {
                        return Text(
                          "News is loading...",
                          style: Theme.of(context).textTheme.bodyMedium,
                        );
                      }
                      return Column(
                        children: news.asMap().entries.map((entry) {
                          return _NewsCard(
                            rank: entry.key + 1,
                            story: entry.value,
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Trending today",
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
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

class _NewsCard extends StatelessWidget {
  final int rank;
  final NewsStoryModel story;

  const _NewsCard({required this.rank, required this.story});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "0$rank",
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  story.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  "${story.score} points  •  ${story.comments} comments  •  ${story.by}",
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
