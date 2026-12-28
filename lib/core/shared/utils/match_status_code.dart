import 'app_errors.dart';
import '../model/server_response_model.dart';

typedef Param<T> = T;

void checkServerResponse(ServerResponseModel response) {
  if (response.isSuccess) return;
  final code = response.code;
  switch (code) {
    case 400:
      throw BadRequestError(response);
    case 401:
      throw UnAuthorizedError(response);
    case 403:
      throw ForbiddenError(response);
    case 404:
      throw ResourceNotFoundError(response);
    case 429:
      throw RateLimitError(response);
    case 500:
      throw InternalServerError(response);
    default:
      throw UnhandledError(response);
  }
}
