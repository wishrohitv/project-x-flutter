/// Route paths and builders. Screens navigate with these helpers only.
class Routes {
  Routes._();

  // Startup and auth
  static const splash = '/splash';
  static const login = '/login';
  static const signup = '/signup';
  static const otp = '/otp';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';

  // Bottom tabs
  static const home = '/home';
  static const search = '/search';
  static const notifications = '/notification';
  static const collections = '/collection';

  // Posts
  static const compose = '/compose';
  static const postTemplate = '/post/:postId';
  static const postEngagementTemplate = '/post/:postId/:kind';
  static const mediaPath = '/media';

  // People. Profiles live at the root (`/<username>`), like most social
  // sites. Usernames that clash with an app path use `/profile/<username>`.
  static const profileTemplate = '/:username';
  static const followersTemplate = '/:username/followers';
  static const followingTemplate = '/:username/following';
  static const prefixedProfileTemplate = '/profile/:username';
  static const prefixedFollowersTemplate = '/profile/:username/followers';
  static const prefixedFollowingTemplate = '/profile/:username/following';

  /// First path segments the app uses itself, so they can't be profile URLs.
  static const reservedNames = {
    'splash',
    'login',
    'signup',
    'otp',
    'forgot-password',
    'reset-password',
    'home',
    'search',
    'notification',
    'collection',
    'compose',
    'post',
    'media',
    'profile',
    'bookmarks',
    'liked-posts',
    'my-templates',
    'hashtag',
    'settings',
  };

  // Lists and settings
  static const bookmarks = '/bookmarks';
  static const likedPosts = '/liked-posts';
  static const myTemplates = '/my-templates';
  static const collectionTemplate = '/collection/:collectionId';
  static const searchResultsPath = '/search/results';
  static const hashtagTemplate = '/hashtag/:tag';
  static const settings = '/settings';
  static const editProfile = '/settings/profile';
  static const blockedAccounts = '/settings/blocked';

  /// Login screen. [from] is where to go after signing in.
  static String loginWith({String? from, String? username}) => Uri(
    path: login,
    queryParameters: {
      if (from != null && from.isNotEmpty) 'from': from,
      if (username != null && username.isNotEmpty) 'username': username,
    },
  ).toString();

  /// Email verification. [userId] comes from the signup or login response.
  static String otpFor({required int userId, String? username, String? from}) =>
      Uri(
        path: otp,
        queryParameters: {
          'userId': '$userId',
          if (username != null && username.isNotEmpty) 'username': username,
          if (from != null && from.isNotEmpty) 'from': from,
        },
      ).toString();

  static String resetPasswordFor(String usernameOrEmail) => Uri(
    path: resetPassword,
    queryParameters: {'user': usernameOrEmail},
  ).toString();

  /// Opens a post. Add `focusReply` to open the reply box right away.
  static String post(int postId, {bool focusReply = false}) =>
      focusReply ? '/post/$postId?reply=1' : '/post/$postId';

  /// Users who liked, reposted, bookmarked or quoted a post.
  /// [kind] is one of `likes`, `reposts`, `bookmarks`, `quotes`.
  static String postEngagement(int postId, String kind) =>
      '/post/$postId/$kind';

  /// New post composer. Pass one of [replyTo], [quote] or [edit] (post ids).
  static String composeWith({int? replyTo, int? quote, int? edit}) => Uri(
    path: compose,
    queryParameters: {
      if (replyTo != null) 'reply': '$replyTo',
      if (quote != null) 'quote': '$quote',
      if (edit != null) 'edit': '$edit',
    },
  ).toString();

  static String media(String url) =>
      Uri(path: mediaPath, queryParameters: {'url': url}).toString();

  /// Profile URL: `/<username>`, or `/profile/<username>` for usernames that
  /// clash with an app path.
  static String profile(String username) {
    final encoded = Uri.encodeComponent(username);
    return reservedNames.contains(username.toLowerCase())
        ? '/profile/$encoded'
        : '/$encoded';
  }

  /// Followers or following list for a user. [userId] saves a profile
  /// request; without it the screen looks the user up by name.
  static String connections(
    String username, {
    int? userId,
    bool following = false,
  }) => Uri(
    path: '${profile(username)}/${following ? 'following' : 'followers'}',
    queryParameters: userId == null ? null : {'id': '$userId'},
  ).toString();

  static String collection(int collectionId) => '/collection/$collectionId';

  static String searchResults(String query) =>
      Uri(path: searchResultsPath, queryParameters: {'q': query}).toString();

  static String hashtag(String tag) {
    final clean = tag.startsWith('#') ? tag.substring(1) : tag;
    return '/hashtag/${Uri.encodeComponent(clean)}';
  }

  static const _privatePaths = {
    notifications,
    collections,
    compose,
    bookmarks,
    likedPosts,
    myTemplates,
    editProfile,
    blockedAccounts,
    searchResultsPath,
  };

  static final _privatePatterns = [
    RegExp(r'^/collection/\d+$'),
    RegExp(r'^/post/\d+/(likes|reposts|bookmarks|quotes)$'),
    RegExp(r'^(/profile)?/[^/]+/(followers|following)$'),
  ];

  /// Whether [path] (without the query string) needs a signed-in user.
  static bool requiresLogin(String path) {
    if (_privatePaths.contains(path)) return true;
    return _privatePatterns.any((pattern) => pattern.hasMatch(path));
  }

  /// Screens that a signed-in user should not see.
  static bool isAuthScreen(String path) =>
      const {login, signup, otp, forgotPassword, resetPassword}.contains(path);
}
