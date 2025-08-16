abstract class HttpClientInterface {
  Future<HttpResponse> get(String url);
  Future<HttpResponse> post(String url, {Map<String, dynamic>? data});
}

class HttpResponse {
  final int statusCode;
  final dynamic data;

  HttpResponse({required this.statusCode, required this.data});
}
