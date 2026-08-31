class AppErrors<T> extends Error {
  final String error;
  final T? data;

  AppErrors(this.error, [this.data]) : super();

  @override
  String toString() => '$runtimeType: $error';
}

class InternetConnectionError extends AppErrors<void> {
  InternetConnectionError() : super('No internet connection found');
}

class BadRequestError extends AppErrors<Map<String, dynamic>> {
  BadRequestError(Map<String, dynamic> message)
    : super('Bad request error', message);
}

class UnAuthorizedError extends AppErrors<void> {
  UnAuthorizedError() : super('Unauthorized error');
}

class ForbiddenError extends AppErrors<Map<String, dynamic>> {
  ForbiddenError(Map<String, dynamic> message)
    : super('Access revoked', message);
}

class ResourceNotFoundError extends AppErrors<void> {
  ResourceNotFoundError() : super('Resource not found');
}

class RateLimitError extends AppErrors<void> {
  RateLimitError() : super('Limit exceeded');
}

class InternalServerError extends AppErrors<void> {
  InternalServerError() : super('Server error');
}

class UnhandledError extends AppErrors<void> {
  UnhandledError() : super('Unhandled error');
}
