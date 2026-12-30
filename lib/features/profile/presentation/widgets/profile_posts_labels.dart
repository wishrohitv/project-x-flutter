import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../data/models/profile_posts_type.dart';

/// Titles, tab labels and empty-state copy for each list of posts.
extension ProfilePostsLabels on ProfilePostsType {
  /// Tab label on a profile.
  String get tabLabel => switch (this) {
    ProfilePostsType.posts => 'Posts',
    ProfilePostsType.replies => 'Replies',
    ProfilePostsType.liked => 'Liked',
    ProfilePostsType.bookmarked => 'Bookmarks',
    ProfilePostsType.templates => 'Templates',
  };

  /// Empty message for a profile tab.
  String get profileEmptyMessage => switch (this) {
    ProfilePostsType.posts => 'No posts yet',
    ProfilePostsType.replies => 'No replies yet',
    ProfilePostsType.liked => 'No liked posts yet',
    ProfilePostsType.bookmarked => 'No bookmarks yet',
    ProfilePostsType.templates => 'No templates yet',
  };

  /// Title of the signed-in user's own list of these posts.
  String get ownListTitle => switch (this) {
    ProfilePostsType.bookmarked => 'Bookmarks',
    ProfilePostsType.liked => 'Liked posts',
    ProfilePostsType.templates => 'Your templates',
    ProfilePostsType.posts => 'Your posts',
    ProfilePostsType.replies => 'Your replies',
  };

  /// Empty message for the signed-in user's own list.
  String get ownListEmptyMessage => switch (this) {
    ProfilePostsType.bookmarked => 'Posts you bookmark show up here',
    ProfilePostsType.liked => 'Posts you like show up here',
    ProfilePostsType.templates => 'Posts you save as templates show up here',
    ProfilePostsType.posts => "You haven't posted anything yet",
    ProfilePostsType.replies => "You haven't replied to anything yet",
  };

  /// Shown instead of the signed-in user's own list to guests.
  String get ownListLoginMessage => switch (this) {
    ProfilePostsType.bookmarked => 'Log in to see your bookmarks',
    ProfilePostsType.liked => 'Log in to see the posts you liked',
    ProfilePostsType.templates => 'Log in to see your templates',
    ProfilePostsType.posts => 'Log in to see your posts',
    ProfilePostsType.replies => 'Log in to see your replies',
  };

  IconData get icon => switch (this) {
    ProfilePostsType.posts => LucideIcons.messageSquare,
    ProfilePostsType.replies => LucideIcons.messageCircle,
    ProfilePostsType.liked => LucideIcons.heart,
    ProfilePostsType.bookmarked => LucideIcons.bookmark,
    ProfilePostsType.templates => LucideIcons.layoutTemplate,
  };
}
