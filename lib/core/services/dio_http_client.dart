import 'dart:developer';
import 'package:dio/dio.dart';
import 'http_client_interface.dart';

class DioHttpClient implements HttpClientInterface {
  final Dio _dio;

  DioHttpClient() : _dio = Dio() {
    _configureDio();
  }

  void _configureDio() {
    _dio.options
      ..connectTimeout = const Duration(seconds: 30)
      ..receiveTimeout = const Duration(seconds: 30)
      ..followRedirects = true
      ..maxRedirects = 5
      ..validateStatus = (status) =>
          status != null && (status >= 200 && status < 300) || status == 302;

    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => log(obj.toString()),
    ));
  }

  @override
  Future<HttpResponse> get(String url) async {
    try {
      final response = await _dio.get(url);
      return HttpResponse(
        statusCode: response.statusCode ?? 0,
        data: response.data,
      );
    } on DioException catch (e) {
      throw HttpException('GET request failed: ${e.message}');
    }
  }

  @override
  Future<HttpResponse> post(String url, {Map<String, dynamic>? data}) async {
    try {
      final response = await _dio.post(url, data: data);
      return HttpResponse(
        statusCode: response.statusCode ?? 0,
        data: response.data,
      );
    } on DioException catch (e) {
      throw HttpException('POST request failed: ${e.message}');
    }
  }
}

class HttpException implements Exception {
  final String message;
  HttpException(this.message);

  @override
  String toString() => 'HttpException: $message';
}
