import 'app_errors.dart';

typedef Param<T> = T;

void checkServerException(Map<String, dynamic> data) {
  switch (data["code"]) {
    case 200:
      return;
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
}
