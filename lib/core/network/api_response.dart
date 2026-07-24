/// Generic response envelope wrapping API responses.
class ApiResponse<T> {
  final bool success;
  final int statusCode;
  final String message;
  final T? data;

  ApiResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    this.data,
  });

  factory ApiResponse.fromMap(Map<String, dynamic> json, T Function(dynamic)? transform) {
    final status = json['status'] ?? json['code'] ?? 200;
    final isSuccess = json['success'] == true || status == 200 || status == 201;
    final rawData = json['data'];

    return ApiResponse<T>(
      success: isSuccess,
      statusCode: status is int ? status : int.tryParse(status.toString()) ?? 200,
      message: json['message']?.toString() ?? '',
      data: (rawData != null && transform != null) ? transform(rawData) : rawData as T?,
    );
  }
}
