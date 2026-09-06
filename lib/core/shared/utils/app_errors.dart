import '../model/server_response_model.dart';

class AppErrors<T> extends Error {
  final String error;
  final T? data;

  AppErrors(this.error, [this.data]) : super();

  @override
  String toString() => '$runtimeType: $error';
}

String errorMessage(Object error) {
  if (error is AppErrors) return error.error;
  return error.toString();
}

String _description(ServerResponseModel? response, String fallback) {
  return response?.description.trim().isNotEmpty == true
      ? response!.description
      : fallback;
}

class InternetConnectionError extends AppErrors<void> {
  InternetConnectionError() : super('No internet connection found');
}

class BadRequestError extends AppErrors<ServerResponseModel> {
  BadRequestError(ServerResponseModel message)
    : super(_description(message, 'Bad request error'), message);
}

class UnAuthorizedError extends AppErrors<ServerResponseModel> {
  UnAuthorizedError([ServerResponseModel? message])
    : super(_description(message, 'Unauthorized error'), message);
}

class ForbiddenError extends AppErrors<ServerResponseModel> {
  ForbiddenError(ServerResponseModel message)
    : super(_description(message, 'Access revoked'), message);
}

class ResourceNotFoundError extends AppErrors<ServerResponseModel> {
  ResourceNotFoundError([ServerResponseModel? message])
    : super(_description(message, 'Resource not found'), message);
}

class RateLimitError extends AppErrors<ServerResponseModel> {
  RateLimitError([ServerResponseModel? message])
    : super(_description(message, 'Limit exceeded'), message);
}

class InternalServerError extends AppErrors<ServerResponseModel> {
  InternalServerError([ServerResponseModel? message])
    : super(_description(message, 'Server error'), message);
}

class UnhandledError extends AppErrors<ServerResponseModel> {
  UnhandledError([ServerResponseModel? message])
    : super(_description(message, 'Unhandled error'), message);
}
