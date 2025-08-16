import 'dart:developer';

class ApiResponseHandler {
  static bool isSuccessResponse(int statusCode) {
    return statusCode == 200 || statusCode == 302;
  }

  static void validateResponse(dynamic data, String operation) {
    if (data is Map && data['success'] == false) {
      final message = data['message'] ?? 'Failed to $operation';
      throw ApiException(message);
    }
  }

  static void logResponse(String operation, dynamic data) {
    log('$operation Response: $data');
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => 'ApiException: $message';
}
