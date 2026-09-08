import 'package:enefty_icons/enefty_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/notice_type.dart';
import '../bloc/notification_bloc.dart';
import '../widgets/notification_follow_widget.dart';
import '../widgets/notification_like_widget.dart';
import '../widgets/notification_mention_widget.dart';
import '../widgets/notification_reply_widget.dart';

import '../../../../core/shared/widgets/app_drawer_profile.dart';
import '../widgets/notification_repost.widget.dart';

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
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchNotifications();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _fetchNotifications() {
    context.read<NotificationBloc>().add(NotificationFetchEvent());
  }

  Future<void> _onRefresh() async {
    _fetchNotifications();
    await Future.delayed(const Duration(milliseconds: 800));
  }

  Widget _buildTabBar() {
    return Container(
      height: 42.0,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Theme.of(
              context,
            ).dividerColor.withAlpha((255 / 0.2).toInt()),
            width: 1,
          ),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        labelStyle: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        unselectedLabelStyle: Theme.of(context).textTheme.labelLarge,
        indicatorColor: Theme.of(context).primaryColor,
        indicatorSize: TabBarIndicatorSize.label,
        labelColor: Theme.of(context).primaryColor,
        unselectedLabelColor: Theme.of(context).hintColor,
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
    );
  }

  Widget _buildNotificationItem(dynamic notification) {
    switch (notification.type) {
      case NoticeType.like:
        return NotificationLikeWidget(model: notification);
      case NoticeType.mention:
        return NotificationMentionWidget(model: notification);
      case NoticeType.reply:
        return NotificationReplyWidget(model: notification);
      case NoticeType.repost:
        return NotificationRepostWidget(model: notification);
      case NoticeType.follow:
        return NotificationFollowWidget(model: notification);
      default:
        return const SizedBox.shrink();
    }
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
        leading: const AppDrawerProfile(),
      ),
      body: SafeArea(
        child: BlocBuilder<NotificationBloc, NotificationState>(
          builder: (context, state) {
            if (state is NotificationSuccessState) {
              final notifications = state.notifications;
              final mentionNotifications = notifications
                  .where((item) => item.type == NoticeType.mention)
                  .toList();

              return Column(
                children: [
                  _buildTabBar(),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        // Tab 1: All Notifications
                        RefreshIndicator(
                          onRefresh: _onRefresh,
                          child: notifications.isEmpty
                              ? _buildEmptyState("No notifications yet")
                              : ListView.builder(
                                  itemCount: notifications.length,
                                  itemBuilder: (context, index) {
                                    return _buildNotificationItem(
                                      notifications[index],
                                    );
                                  },
                                ),
                        ),

                        // Tab 2: Mention Notifications
                        RefreshIndicator(
                          onRefresh: _onRefresh,
                          child: mentionNotifications.isEmpty
                              ? _buildEmptyState("No mentions yet")
                              : ListView.builder(
                                  itemCount: mentionNotifications.length,
                                  itemBuilder: (context, index) {
                                    return _buildNotificationItem(
                                      mentionNotifications[index],
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }

            if (state is NotificationFailureState) {
              return RefreshIndicator(
                onRefresh: _onRefresh,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Container(
                    height: MediaQuery.of(context).size.height * 0.7,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ),
              );
            }

            // Default Loading State
            return Column(
              children: [
                _buildTabBar(),
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.6,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              EneftyIcons.notification_circle_outline,
              size: 48,
              color: Theme.of(context).hintColor.withAlpha((255 / 0.5).toInt()),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).hintColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
