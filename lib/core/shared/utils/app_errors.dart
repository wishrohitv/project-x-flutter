import 'package:flutter/foundation.dart';

import '../model/server_response_model.dart';

/// Base class for expected failures. [error] is safe to show to users.
class AppErrors implements Exception {
  AppErrors(this.error, {this.response});

  final String error;
  final ServerResponseModel? response;

  int? get statusCode => response?.code;

  @override
  String toString() => error;
}

/// Returns a message that is safe to show to users.
String errorMessage(Object error) {
  if (error is AppErrors) return error.error;
  debugPrint('Unexpected error: $error');
  return 'Something went wrong. Please try again.';
}

String _pick(ServerResponseModel? response, String fallback) {
  final description = response?.description.trim() ?? '';
  return description.isNotEmpty ? description : fallback;
}

/// The device could not reach the server.
class InternetConnectionError extends AppErrors {
  InternetConnectionError([
    super.error = "Can't reach the server. Check your connection.",
  ]);
}

/// Input rejected on the device before any request was sent.
class ValidationError extends AppErrors {
  ValidationError(super.message);
}

class BadRequestError extends AppErrors {
  BadRequestError([ServerResponseModel? response])
    : super(_pick(response, 'The request was not valid.'), response: response);
}

class UnAuthorizedError extends AppErrors {
  UnAuthorizedError([ServerResponseModel? response])
    : super(_pick(response, 'Please log in to continue.'), response: response);
}

class ForbiddenError extends AppErrors {
  ForbiddenError([ServerResponseModel? response])
    : super(
        _pick(response, "You don't have access to this."),
        response: response,
      );
}

/// The account exists but its email address is not verified yet.
class AccountNotVerifiedError extends ForbiddenError {
  AccountNotVerifiedError([super.response]);
}

class ResourceNotFoundError extends AppErrors {
  ResourceNotFoundError([ServerResponseModel? response])
    : super(_pick(response, 'Not found.'), response: response);
}

class ConflictError extends AppErrors {
  ConflictError([ServerResponseModel? response])
    : super(_pick(response, 'That already happened.'), response: response);
}

class PayloadTooLargeError extends AppErrors {
  PayloadTooLargeError([ServerResponseModel? response])
    : super(
        'The file is too large to upload.',
        response: response,
      );
}

class RateLimitError extends AppErrors {
  RateLimitError([ServerResponseModel? response])
    : super(
        _pick(response, "You're going too fast. Try again in a minute."),
        response: response,
      );
}

class InternalServerError extends AppErrors {
  InternalServerError([ServerResponseModel? response])
    : super(
        _pick(response, 'The server ran into a problem. Please try again.'),
        response: response,
      );
}

class UnhandledError extends AppErrors {
  UnhandledError([ServerResponseModel? response])
    : super(
        _pick(response, 'Something went wrong. Please try again.'),
        response: response,
      );
}
