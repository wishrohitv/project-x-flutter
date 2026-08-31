import '../../../../core/data/auth_provider/core_auth_provider.dart';
import '../../../../core/shared/middlewares/refresh_token_request.dart';
import '../../../../core/shared/model/user_model.dart';
import '../../../../core/shared/utils/match_status_code.dart';
import '../data_providers/auth_provider.dart';

class AuthRepository {
  final AuthProvider _authProvider;
  AuthRepository(this._authProvider);

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final data =
          await _authProvider.login(email, password) as Map<String, dynamic>;
      checkServerException(data);
      return data;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<dynamic, dynamic>> signup(
    String? name,
    String username,
    String email,
    String password1,
    String password2,
  ) async {
    try {
      final data =
          await _authProvider.signup(
                name,
                username,
                email,
                password1,
                password2,
              )
              as Map<String, dynamic>;
      checkServerException(data);
      return data;
    } catch (e) {
      rethrow;
    }
  }

  Future<UserModel?> getCurrentUser(String accessToken) async {
    try {
      return withTokenRefresh(
        () async {
          final data =
              await _authProvider.getCurrentUser(accessToken)
                  as Map<String, dynamic>;
          checkServerException(data);
          return UserModel.fromMap(data["data"]);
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
