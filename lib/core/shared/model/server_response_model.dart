/// The backend's JSON envelope.
///
/// Success: `{"data": ..., "message": "...", "code": 200}`.
/// Error: `{"error": "BadRequestError", "description": "...", "code": 400}`.
class ServerResponseModel {
  const ServerResponseModel({
    required this.code,
    this.description = '',
    this.error = '',
    this.message = '',
    this.data,
  });

  final int code;
  final String description;
  final String error;
  final String message;
  final dynamic data;

  factory ServerResponseModel.fromMap(Map<String, dynamic> map) {
    return ServerResponseModel(
      code: _asInt(map['code']) ?? 0,
      description: _asString(map['description']),
      error: _asString(map['error']),
      message: _asString(map['message']),
      data: map['data'],
    );
  }

  /// Builds the envelope from an HTTP response. The HTTP status is the source
  /// of truth because some backend errors are HTML pages without a body code.
  factory ServerResponseModel.fromHttp(
    int statusCode,
    Map<String, dynamic>? json,
  ) {
    return ServerResponseModel(
      code: statusCode,
      description: _asString(json?['description']),
      error: _asString(json?['error']),
      message: _asString(json?['message']),
      data: json?['data'],
    );
  }

  bool get isSuccess => code >= 200 && code < 300;

  static int? _asInt(Object? value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  static String _asString(Object? value) {
    if (value == null) return '';
    if (value is String) return value;
    return value.toString();
  }
}
