import '../../../../core/data/auth_provider/core_auth_provider.dart';
import '../../../../core/shared/middlewares/refresh_token_request.dart';
import '../../../../core/shared/model/post_model.dart';
import '../../../../core/shared/model/server_response_model.dart';
import '../../../../core/shared/utils/match_status_code.dart';
import '../data_providers/home_provider.dart';
import '../models/home_feed_type.dart';

class HomeRepository {
  final HomeProvider _homeProvider;
  HomeRepository(this._homeProvider);

  Future<List<PostModel>> getHomeFeed({
    HomeFeedType type = HomeFeedType.forYou,
    int limit = 10,
    int offset = 0,
  }) async {
    return withTokenRefresh(
      () async {
        final data = await _homeProvider.getHomeFeed(
          type: type,
          limit: limit,
          offset: offset,
        );
        final response = ServerResponseModel.fromMap(data);
        checkServerResponse(response);
        if (response.data is! List) {
          throw StateError('Invalid home feed response data');
        }
        return (response.data as List)
            .map(
              (item) =>
                  PostModel.fromMap(Map<String, dynamic>.from(item as Map)),
            )
            .toList();
      },
      refreshTokenApiCall: () async {
        await CoreAuthProvider.refreshToken();
      },
    );
  }
}
