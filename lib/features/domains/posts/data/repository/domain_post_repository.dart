import '../../../../../core/data/auth_provider/core_auth_provider.dart';
import '../../../../../core/shared/middlewares/refresh_token_request.dart';
import '../providers/domain_post_provider.dart';

class DomainPostRepository {
  final DomainPostProvider _domainPostProvider;
  DomainPostRepository(this._domainPostProvider);

  Future<bool> likePost(int postId) async {
    return withTokenRefresh(
      () async {
        final data = await _domainPostProvider.likePost(postId);
        // if(data["code"]==
        return data["data"]["is_liked"] as bool;
      },
      refreshTokenApiCall: () async {
        await CoreAuthProvider.refreshToken();
      },
    );
  }
}
