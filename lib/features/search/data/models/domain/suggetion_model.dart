class SuggetionModel {
  final String username;
  final String? name;
  final String profile_img_url;
  final bool is_following;

  SuggetionModel({
    required this.username,
    required this.name,
    required this.profile_img_url,
    this.is_following = false,
  });

  factory SuggetionModel.fromMap(Map<String, dynamic> map) {
    return SuggetionModel(
      username: map["username"],
      name: map["name"],
      profile_img_url: map["profile_img_url"],
      is_following: map["is_following"] ?? false,
    );
  }
}
