
import '../../../../core/shared/model/user_model.dart';
import '../../../../core/shared/utils/app_errors.dart';
import "../data_providers/profile_provider.dart";

class ProfileRepository {
  final ProfileProvider _profileProvider;
  ProfileRepository(this._profileProvider);

  Future<UserModel> getProfile(String username) async {
    try {
      final data =
          await _profileProvider.getProfile(username) as Map<String, dynamic>;
      switch (data["code"]) {
        case 200:
          return UserModel.fromMap(data["data"]);
        case 400:
          throw BadRequestError(data);
        case 401:
          throw UnAuthorizedError();
        case 403:
          throw ForbiddenError(data);
        case 404:
          throw ResourceNotFoundError();
        case 500:
          throw InternalServerError();
        default:
          throw UnhandledError();
      }
    } catch (e) {
      rethrow;
    }
  }
}
