import '../../../../../core/data/auth_provider/core_auth_provider.dart';
import '../../../../../core/shared/middlewares/refresh_token_request.dart';
import '../../../../../core/shared/utils/match_status_code.dart';
import '../../../../../core/shared/model/server_response_model.dart';
import '../providers/damain_user_provider.dart';

class DomainUserRepository {
  final DamainUserProvider _damainUserProvider;
  DomainUserRepository(this._damainUserProvider);

  Future<bool> blockUser(int userId) async {
    return withTokenRefresh(() async {
      final data = await _damainUserProvider.blockUser(userId);
      checkServerResponse(ServerResponseModel.fromMap(data));
      return data["data"]["is_blocked"] as bool;
    }, refreshTokenApiCall: () async => await CoreAuthProvider.refreshToken());
  }

  Future<bool> unblockUser(int userId) async {
    return withTokenRefresh(() async {
      final data = await _damainUserProvider.unbockUser(userId);
      checkServerResponse(ServerResponseModel.fromMap(data));
      return data["data"]["is_blocked"] as bool;
    }, refreshTokenApiCall: () async => await CoreAuthProvider.refreshToken());
  }

  Future<bool> followUser(int userId) async {
    return withTokenRefresh(() async {
      final data = await _damainUserProvider.followUser(userId);
      checkServerResponse(ServerResponseModel.fromMap(data));
      return data["data"]["is_blocked"] as bool;
    }, refreshTokenApiCall: () async => await CoreAuthProvider.refreshToken());
  }

  Future<bool> unfollowUser(int userId) async {
    return withTokenRefresh(() async {
      final data = await _damainUserProvider.unfollowUser(userId);
      checkServerResponse(ServerResponseModel.fromMap(data));
      return data["data"]["is_blocked"] as bool;
    }, refreshTokenApiCall: () async => await CoreAuthProvider.refreshToken());
  }
}
