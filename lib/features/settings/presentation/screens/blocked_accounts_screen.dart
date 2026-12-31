import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/cubits/app_user_cubit.dart';
import '../../../../core/shared/widgets/app_back_button.dart';
import '../../../../core/shared/model/user_summary.dart';
import '../../../../core/shared/pagination/paged_cubit.dart';
import '../../../../core/shared/pagination/paged_list_view.dart';
import '../../../../core/shared/widgets/state_views.dart';
import '../../../../core/shared/widgets/user/user_tile.dart';
import '../../../domains/user/cubit/user_relations_cubit.dart';
import '../../../domains/user/data/user_repository.dart';

/// Accounts the signed-in user blocked, each with an Unblock button.
class BlockedAccountsScreen extends StatelessWidget {
  const BlockedAccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final myUserId = context.select(
      (AppUserCubit appUser) => appUser.user?.userId,
    );
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Blocked accounts'),
      ),
      body: myUserId == null
          ? const MessageView(
              message: 'Log in to see the accounts you blocked',
              icon: LucideIcons.ban,
            )
          : _BlockedList(key: ValueKey(myUserId), myUserId: myUserId),
    );
  }
}

class _BlockedList extends StatefulWidget {
  const _BlockedList({super.key, required this.myUserId});

  final int myUserId;

  @override
  State<_BlockedList> createState() => _BlockedListState();
}

class _BlockedListState extends State<_BlockedList> {
  static const _maxContentWidth = 640.0;

  late final PagedCubit<UserSummary> _blocked;

  @override
  void initState() {
    super.initState();
    final repository = context.read<UserRepository>();
    final relations = context.read<UserRelationsCubit>();
    _blocked = PagedCubit<UserSummary>(
      loader: (offset, limit) =>
          repository.getBlocked(widget.myUserId, limit: limit, offset: offset),
      idOf: (user) => user.username,
      pageSize: 20,
      onPage: (page) =>
          relations.seedBlocked(page.map((user) => user.userId).nonNulls),
    )..load();
  }

  @override
  void dispose() {
    _blocked.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.max(
          0.0,
          (constraints.maxWidth - _maxContentWidth) / 2,
        );
        return PagedListView<UserSummary>(
          cubit: _blocked,
          emptyMessage: "You haven't blocked anyone",
          emptyIcon: LucideIcons.shieldBan,
          padding: EdgeInsets.fromLTRB(side, 8, side, 24 + bottomInset),
          itemBuilder: (context, user) => UserTile(
            user: user,
            trailing: _UnblockButton(
              user: user,
              onUnblocked: () => _blocked.removeWhere(
                (item) => item.username == user.username,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _UnblockButton extends StatefulWidget {
  const _UnblockButton({required this.user, required this.onUnblocked});

  final UserSummary user;
  final VoidCallback onUnblocked;

  @override
  State<_UnblockButton> createState() => _UnblockButtonState();
}

class _UnblockButtonState extends State<_UnblockButton> {
  bool _busy = false;

  Future<void> _unblock() async {
    final userId = widget.user.userId;
    if (_busy || userId == null) return;
    setState(() => _busy = true);
    final unblocked = await context.read<UserRelationsCubit>().unblock(
      userId,
      username: widget.user.username,
    );
    if (!mounted) return;
    if (unblocked) {
      widget.onUnblocked();
    } else {
      // The relations cubit already reported the error.
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: _busy || widget.user.userId == null ? null : _unblock,
      style: const ButtonStyle(
        visualDensity: VisualDensity.compact,
        minimumSize: WidgetStatePropertyAll(Size(0, 34)),
        padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 14)),
      ),
      child: const Text('Unblock'),
    );
  }
}
