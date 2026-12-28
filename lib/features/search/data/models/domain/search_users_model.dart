class SearchUsersModel {
  final String username;
  final String? name;
  final String profile_img_url;
  final bool is_following;

  SearchUsersModel({
    required this.username,
    required this.name,
    required this.profile_img_url,
    this.is_following = false,
  });

  factory SearchUsersModel.fromMap(Map<String, dynamic> map) {
    return SearchUsersModel(
      username: map["username"],
      name: map["name"],
      profile_img_url: map["profile_img_url"],
      is_following: map["is_following"] ?? false,
    );
  }
}
