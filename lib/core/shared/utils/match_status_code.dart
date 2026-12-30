import '../model/server_response_model.dart';
import 'app_errors.dart';

/// Throws the matching [AppErrors] when [response] is not a success.
void checkServerResponse(ServerResponseModel response) {
  if (response.isSuccess) return;
  throw appErrorFor(response);
}

/// Maps an error envelope to a typed error.
AppErrors appErrorFor(ServerResponseModel response) {
  final code = response.code;
  if (code == 400 || code == 415 || code == 422) {
    return BadRequestError(response);
  }
  if (code == 401) return UnAuthorizedError(response);
  if (code == 403) {
    final notVerified =
        response.error == 'AccountNotVerifiedError' ||
        response.description.toLowerCase().contains('not verified');
    return notVerified
        ? AccountNotVerifiedError(response)
        : ForbiddenError(response);
  }
  if (code == 404) return ResourceNotFoundError(response);
  if (code == 409) return ConflictError(response);
  if (code == 413) return PayloadTooLargeError(response);
  if (code == 429) return RateLimitError(response);
  if (code >= 500) return InternalServerError(response);
  return UnhandledError(response);
}
