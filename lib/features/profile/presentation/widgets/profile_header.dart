import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/shared/model/user_model.dart';
import '../../../../core/shared/utils/format_date.dart';
import '../../../../core/shared/widgets/app_back_button.dart';
import '../../../../core/shared/widgets/c_icon_button.dart';
import '../../../../core/shared/widgets/dialogs/auth_bottom_sheet.dart';
import '../../../../core/shared/widgets/user/follow_button.dart';
import '../../../../core/shared/widgets/user_avatar.dart';
import '../../../domains/user/cubit/user_relations_cubit.dart';

/// Widest the profile text and lists get on large windows.
const double profileMaxContentWidth = 640;

/// Horizontal padding that keeps content of at most [profileMaxContentWidth]
/// centered in a window of [width], with at least [minimum] on each side.
double profileSidePadding(double width, {double minimum = 16}) {
  return math.max(minimum, (width - profileMaxContentWidth) / 2 + minimum);
}

/// The banner colors, shared by the banner and the toolbar on top of it so
/// they line up.
LinearGradient profileBannerGradient(ColorScheme colors) {
  return LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [colors.primary, Color.lerp(colors.primary, colors.tertiary, 0.6)!],
  );
}

/// Banner, avatar, main action and details of a profile.
///
/// The top [toolbarHeight] of the banner sits under the [ProfileToolbar].
class ProfileHeaderContent extends StatelessWidget {
  const ProfileHeaderContent({
    super.key,
    required this.user,
    required this.isOwnProfile,
    required this.isBlocked,
    required this.toolbarHeight,
    required this.onEditProfile,
  });

  final UserModel user;
  final bool isOwnProfile;
  final bool isBlocked;
  final double toolbarHeight;
  final VoidCallback onEditProfile;

  static const _bannerExtraHeight = 64.0;
  static const _avatarRadius = 44.0;
  static const _avatarRing = 4.0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bannerHeight = toolbarHeight + _bannerExtraHeight;
    const avatarSize = (_avatarRadius + _avatarRing) * 2;
    final imageUrl = user.profileImgUrl;

    final Widget action;
    if (isOwnProfile) {
      action = OutlinedButton(
        onPressed: onEditProfile,
        child: const Text('Edit profile'),
      );
    } else if (isBlocked) {
      action = const SizedBox.shrink();
    } else {
      action = FollowButton(
        userId: user.userId,
        username: user.username,
        initialIsFollowing: user.isFollowing,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final side = profileSidePadding(constraints.maxWidth);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: bannerHeight + avatarSize / 2,
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: bannerHeight,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: profileBannerGradient(colors),
                      ),
                    ),
                  ),
                  Positioned(
                    left: side,
                    bottom: 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.surface,
                        shape: BoxShape.circle,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(_avatarRing),
                        child: UserAvatar(
                          url: imageUrl,
                          name: user.displayName,
                          radius: _avatarRadius,
                          onTap: imageUrl.isEmpty
                              ? null
                              : () => context.push(Routes.media(imageUrl)),
                        ),
                      ),
                    ),
                  ),
                  Positioned(right: side, bottom: 0, child: action),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(side, 12, side, 16),
              child: _ProfileDetails(user: user),
            ),
          ],
        );
      },
    );
  }
}

class _ProfileDetails extends StatelessWidget {
  const _ProfileDetails({required this.user});

  final UserModel user;

  void _openConnections(BuildContext context, {required bool following}) {
    final message = following
        ? 'Log in to see who @${user.username} follows.'
        : 'Log in to see who follows @${user.username}.';
    if (!ensureLoggedIn(context, message: message)) return;
    context.push(
      Routes.connections(
        user.username,
        userId: user.userId,
        following: following,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final followers = context.select(
      (UserRelationsCubit relations) =>
          relations.state.followerCount(user.userId, user.followerCount),
    );
    final bio = user.bio?.trim() ?? '';
    final country = user.country?.trim() ?? '';
    final joined = user.joinDate.millisecondsSinceEpoch > 0
        ? DateFormat('MMM yyyy').format(user.joinDate)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(user.displayName, style: textTheme.headlineMedium),
        const SizedBox(height: 2),
        Text(
          '@${user.username}',
          style: textTheme.bodyMedium?.copyWith(color: theme.hintColor),
        ),
        if (bio.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(bio, style: textTheme.bodyMedium),
        ],
        if (country.isNotEmpty || joined != null) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              if (country.isNotEmpty)
                _IconLabel(icon: LucideIcons.mapPin, label: country),
              if (joined != null)
                _IconLabel(
                  icon: LucideIcons.calendarDays,
                  label: 'Joined $joined',
                ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _Count(value: user.postCount, singular: 'post', plural: 'posts'),
            _Count(
              value: followers,
              singular: 'follower',
              plural: 'followers',
              onTap: () => _openConnections(context, following: false),
            ),
            _Count(
              value: user.followingCount,
              singular: 'following',
              plural: 'following',
              onTap: () => _openConnections(context, following: true),
            ),
          ],
        ),
      ],
    );
  }
}

class _IconLabel extends StatelessWidget {
  const _IconLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: theme.hintColor),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
          ),
        ),
      ],
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({
    required this.value,
    required this.singular,
    required this.plural,
    this.onTap,
  });

  final int value;
  final String singular;
  final String plural;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = Text.rich(
      TextSpan(
        children: [
          TextSpan(text: formatCount(value), style: theme.textTheme.titleSmall),
          TextSpan(
            text: ' ${value == 1 ? singular : plural}',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
          ),
        ],
      ),
    );
    final padded = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: label,
    );
    if (onTap == null) return padded;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: padded,
    );
  }
}

/// The bar at the top of a profile: back, the name once the header has
/// collapsed, and [actions]. Its background matches the banner.
class ProfileToolbar extends StatelessWidget {
  const ProfileToolbar({
    super.key,
    required this.title,
    required this.titleOpacity,
    required this.actions,
  });

  final String title;

  /// 0 while the header is expanded, 1 once it has collapsed.
  final double titleOpacity;

  final List<Widget> actions;

  /// Height of the toolbar, including the status bar.
  static double heightOf(BuildContext context) =>
      MediaQuery.paddingOf(context).top + kToolbarHeight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final overlayStyle =
        ThemeData.estimateBrightnessForColor(colors.primary) == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: profileBannerGradient(colors)),
        child: Padding(
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top,
            left: 8,
            right: 8,
          ),
          child: SizedBox(
            height: kToolbarHeight,
            // Lines up with the content column on wide windows.
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: profileMaxContentWidth,
                ),
                child: Row(
                  children: [
                    CIconButton(
                      icon: LucideIcons.arrowLeft,
                      tooltip: 'Back',
                      onPressed: () => goBackOrHome(context),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ExcludeSemantics(
                        excluding: titleOpacity < 0.5,
                        child: Opacity(
                          opacity: titleOpacity,
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: colors.onPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    for (final action in actions) ...[
                      const SizedBox(width: 8),
                      action,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The child of the profile's resizing header.
///
/// [content] is bottom-aligned and clipped, so it slides under the toolbar
/// as the header shrinks; [bottom] (the tab bar) stays pinned below.
class ProfileCollapsingHeader extends StatelessWidget {
  const ProfileCollapsingHeader({
    super.key,
    required this.content,
    required this.collapsedHeight,
    required this.toolbarBuilder,
    this.bottom,
  });

  final Widget content;

  /// Toolbar plus [bottom]: the height when fully collapsed.
  final double collapsedHeight;

  /// Builds the toolbar. `collapse` goes from 0 (expanded) to 1 (collapsed).
  final Widget Function(BuildContext context, double collapse) toolbarBuilder;

  /// Fixed-height widget below the content, for example the tab bar.
  final Widget? bottom;

  /// How many pixels before full collapse the title starts to fade in.
  static const _titleFadeDistance = 48.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final collapse = clampDouble(
          1 - (constraints.maxHeight - collapsedHeight) / _titleFadeDistance,
          0,
          1,
        );
        return Material(
          color: Theme.of(context).colorScheme.surface,
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRect(
                      child: OverflowBox(
                        alignment: Alignment.bottomCenter,
                        minHeight: 0,
                        maxHeight: double.infinity,
                        child: content,
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: toolbarBuilder(context, collapse),
                    ),
                  ],
                ),
              ),
              ?bottom,
            ],
          ),
        );
      },
    );
  }
}
