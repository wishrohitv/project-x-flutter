import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/notification_bloc.dart';
import '../../data/models/domain/like_model.dart';
import '../widgets/notification_follow_widget.dart';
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
            print(state);
            if (state is NotificationSuccessState) {
              final notic = state.notifications;
              return NotificationLikeWidget(
                likeModel: notic.first as LikeModel,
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
                    child: ListView(
                      children: [
                        NotificationReplyWidget(isRead: true),
                        NotificationMentionWidget(isRead: false),
                        // NotificationLikeWidget(isRead: false),
                        // NotificationLikeWidget(isRead: true),
                        // NotificationLikeWidget(isRead: true),
                        NotificationFollowWidget(isRead: true),
                        NotificationFollowWidget(isRead: false),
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
