import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/notification_bloc.dart';
import '../../data/models/domain/like_model.dart';
import '../widgets/notification_like_widget.dart';
import '../widgets/notification_mention_widget.dart';
import '../widgets/notification_reply_widget.dart';

import '../../../../core/shared/widgets/app_drawer_profile.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    _tabController = TabController(length: 2, vsync: this);
    context.read<NotificationBloc>().add(NotificationFetchEvent());
    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "Notifications",
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        automaticallyImplyLeading: false,
        leading: AppDrawerProfile(),
      ),
      body: SafeArea(
        child: BlocBuilder<NotificationBloc, NotificationState>(
          builder: (context, state) {
            if (state is NotificationSuccessState) {
              final notifications = state.notifications;
              return Column(
                children: [
                  SizedBox(
                    height: 30.0,
                    child: TabBar(
                      labelStyle: Theme.of(context).textTheme.labelLarge,
                      indicatorColor: Theme.of(context).primaryColor,
                      labelColor: Theme.of(context).primaryColor,
                      unselectedLabelColor: Theme.of(context).hintColor,
                      controller: _tabController,
                      tabs: const [
                        Tab(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(EneftyIcons.element_4_outline, size: 18),
                              SizedBox(width: 6),
                              Text("All"),
                            ],
                          ),
                        ),
                        Tab(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(EneftyIcons.user_outline, size: 18),
                              SizedBox(width: 6),
                              Text("Mention"),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        // All tab - show all notifications
                        ListView.builder(
                          itemCount: notifications.length,
                          itemBuilder: (context, index) {
                            final notification = notifications[index];
                            if (notification is LikeModel) {
                              return NotificationLikeWidget(
                                likeModel: notification,
                              );
                            }
                            return NotificationReplyWidget(isRead: true);
                          },
                        ),
                        // Mention tab - filtered notifications
                        ListView(
                          children: [
                            NotificationMentionWidget(isRead: false),
                            NotificationMentionWidget(isRead: true),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }
            if (state is NotificationFailureState) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: () {
                context.read<NotificationBloc>().add(NotificationFetchEvent());
                return Future.delayed(Duration(seconds: 2));
              },
              child: Column(
                children: [
                  SizedBox(
                    height: 30.0,
                    child: TabBar(
                      labelStyle: Theme.of(context).textTheme.labelLarge,
                      indicatorColor: Theme.of(context).primaryColor,
                      labelColor: Theme.of(context).primaryColor,
                      controller: _tabController,
                      tabs: [
                        Tab(text: "All"),
                        Tab(text: "Mention"),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        // All tab - placeholder
                        Center(child: Text("Loading notifications...")),
                        // Mention tab - placeholder
                        Center(child: Text("No mentions yet")),
                      ],
                    ),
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
