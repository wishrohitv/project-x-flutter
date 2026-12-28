import '../../../../core/data/auth_provider/core_auth_provider.dart';
import '../../../../core/shared/middlewares/refresh_token_request.dart';
import '../../../../core/shared/model/user_model.dart';
import '../../../../core/shared/utils/match_status_code.dart';
import '../data_providers/auth_provider.dart';
import '../../../../core/shared/model/server_response_model.dart';

class AuthRepository {
  final AuthProvider _authProvider;
  AuthRepository(this._authProvider);

  Future<Map<String, dynamic>> login(String email, String password) async {
    final data = await _authProvider.login(email, password);
    checkServerResponse(ServerResponseModel.fromMap(data));
    return data;
  }

  Future<Map<String, dynamic>> signup({
    String? name,
    required String username,
    required String email,
    required String password1,
    required String password2,
  }) async {
    final data = await _authProvider.signup(
      name: name,
      username: username,
      email: email,
      password1: password1,
      password2: password2,
    );
    checkServerResponse(ServerResponseModel.fromMap(data));
    return data;
  }

  Future<UserModel?> getCurrentUser(String accessToken) async {
    return await withTokenRefresh(
      () async {
        final data = await _authProvider.getCurrentUser(accessToken);
        checkServerResponse(ServerResponseModel.fromMap(data));
        return UserModel.fromMap(data["data"]);
      },
      refreshTokenApiCall: () async {
        await CoreAuthProvider.refreshToken();
      },
    );
  }

  Future<Map<String, dynamic>> generateOtp(
    Map<String, dynamic> userIdOrUsername,
  ) async {
    final data = await _authProvider.generateOtp(userIdOrUsername);
    checkServerResponse(ServerResponseModel.fromMap(data));
    return data;
  }

  Future<Map<String, dynamic>> verifyOtp(Map<String, dynamic> userIdOrUsername, String otp) async {
    final data = await _authProvider.verifyOtp(userIdOrUsername, otp);
    checkServerResponse(ServerResponseModel.fromMap(data));
    return data;
  }

  Future<Map<String, dynamic>> logout(bool allDevices) async {
    final data = await _authProvider.logout(allDevices);
    checkServerResponse(ServerResponseModel.fromMap(data));
    return data;
  }
}
