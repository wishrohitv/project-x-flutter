import '../../../../core/data/auth_provider/core_auth_provider.dart';
import '../../../../core/shared/middlewares/refresh_token_request.dart';
import '../../../../core/shared/model/post_model.dart';
import '../data_providers/home_provider.dart';

class HomeRepository {
  final HomeProvider _homeProvider;
  HomeRepository(this._homeProvider);

  Future<List<PostModel>> getHomeFeed() async {
    try {
      return withTokenRefresh(
        () async {
          final data = await _homeProvider.getHomeFeed();
          print(data);
          return List<Map<String, dynamic>>.from(
            data["data"],
          ).map((feed) => PostModel.fromMap(feed)).toList();
        },
        refreshTokenApiCall: () async {
          await CoreAuthProvider.refreshToken();
        },
      );
    } catch (e) {
      rethrow;
    }
  }
}
