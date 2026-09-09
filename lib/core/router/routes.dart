class Routes {
  Routes._();

  static const String tabHome = "/home";
  static const String tabSearch = "/search";
  static const String tabNotification = "/notification";
  static const String tabCollection = "/collection";
  static const String profileTemplate = "/profile/:username";

  /// Build a navigable profile path: /profile/someuser
  static String profile(String username) => "/profile/$username";

  static const String post = "/post";
  static const String mediaPreview = "/media/preview";
  static const String uploadPost = "/post/upload";
  static const String bookmarks = "/bookmarks";
  static const String likedPosts = "/liked-posts";
  static const String login = "/login";
  static const String signup = "/signup";
  static const String otp = "/otp";
  static const String searchResult = "/search/result";
  static const String editProfile = "/profile/edit";
}
