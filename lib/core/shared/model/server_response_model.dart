class ServerResponseModel {
  final int code;
  final String description;
  final String error;
  final dynamic data;

  const ServerResponseModel({
    required this.code,
    required this.description,
    required this.error,
    this.data,
  });

  factory ServerResponseModel.fromMap(Map<String, dynamic> map) {
    return ServerResponseModel(
      code: map['code'] as int? ?? 0,
      description: map['description'] as String? ?? '',
      error: map['error'] as String? ?? '',
      data: map['data'],
    );
  }

  bool get isSuccess => code >= 200 && code < 300;
}
