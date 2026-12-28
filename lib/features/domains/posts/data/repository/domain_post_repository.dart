import '../../../../../core/data/auth_provider/core_auth_provider.dart';
import '../../../../../core/shared/middlewares/refresh_token_request.dart';
import '../../../../../core/shared/utils/match_status_code.dart';
import '../providers/domain_post_provider.dart';
import '../../../../../core/shared/model/server_response_model.dart';

class DomainPostRepository {
  final DomainPostProvider _domainPostProvider;
  DomainPostRepository(this._domainPostProvider);

  Future<bool> likePost(int postId) async {
    return withTokenRefresh(() async {
      final data = await _domainPostProvider.likePost(postId);
      checkServerResponse(ServerResponseModel.fromMap(data));
      return data["data"]["is_liked"] as bool;
    }, refreshTokenApiCall: () async => await CoreAuthProvider.refreshToken());
  }

  Future<bool> bookmarkPost(int postId) async {
    return withTokenRefresh(() async {
      final data = await _domainPostProvider.bookmarkPost(postId);
      checkServerResponse(ServerResponseModel.fromMap(data));
      return data["data"]["is_bookmarked"] as bool;
    }, refreshTokenApiCall: () async => await CoreAuthProvider.refreshToken());
  }

  Future<bool> repostPost(int postId) async {
    return withTokenRefresh(() async {
      final data = await _domainPostProvider.repostPost(postId);
      checkServerResponse(ServerResponseModel.fromMap(data));
      return data["data"]["is_reposted"] as bool;
    }, refreshTokenApiCall: () async => await CoreAuthProvider.refreshToken());
  }
}
