import 'dart:developer';
import '../models/user_model.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/api_response_handler.dart';
import '../../../../core/services/dio_http_client.dart';
import '../../../../core/services/http_client_interface.dart';

class GoogleSheetsService {
  final HttpClientInterface _httpClient;
  static const String _baseUrl = AppConstants.googleScriptUrl;

  GoogleSheetsService({HttpClientInterface? httpClient})
      : _httpClient = httpClient ?? DioHttpClient();

  Future<List<UserModel>> getAllUsers() async {
    try {
      final response = await _httpClient.get(_baseUrl);

      if (!ApiResponseHandler.isSuccessResponse(response.statusCode)) {
        throw ApiException(
            'Failed to fetch users: Status ${response.statusCode}');
      }

      return _parseUsersFromResponse(response.data);
    } catch (e) {
      log('Error fetching users: $e');
      if (e is ApiException || e is HttpException) rethrow;
      throw ApiException('Unexpected error while fetching users: $e');
    }
  }

  Future<bool> addUser(UserModel user) async {
    try {
      final response = await _httpClient.post(
        _baseUrl,
        data: {'action': 'create', ...user.toJson()},
      );

      ApiResponseHandler.logResponse('Add User', response.data);

      if (!ApiResponseHandler.isSuccessResponse(response.statusCode)) {
        throw ApiException('Failed to add user: Status ${response.statusCode}');
      }

      ApiResponseHandler.validateResponse(response.data, 'add user');
      return true;
    } catch (e) {
      log('Error adding user: $e');
      if (e is ApiException || e is HttpException) rethrow;
      throw ApiException('Unexpected error while adding user: $e');
    }
  }

  Future<bool> updateUser(UserModel user) async {
    try {
      final response = await _httpClient.post(
        _baseUrl,
        data: {'action': 'update', ...user.toJson()},
      );

      ApiResponseHandler.logResponse('Update User', response.data);

      if (!ApiResponseHandler.isSuccessResponse(response.statusCode)) {
        throw ApiException(
            'Failed to update user: Status ${response.statusCode}');
      }

      ApiResponseHandler.validateResponse(response.data, 'update user');
      return true;
    } catch (e) {
      log('Error updating user: $e');
      if (e is ApiException || e is HttpException) rethrow;
      throw ApiException('Unexpected error while updating user: $e');
    }
  }

  Future<bool> deleteUser(String id) async {
    if (id.isEmpty) {
      throw ApiException('User ID cannot be empty');
    }

    try {
      final response = await _httpClient.post(
        _baseUrl,
        data: {'action': 'delete', 'id': id},
      );

      ApiResponseHandler.logResponse('Delete User', response.data);

      if (!ApiResponseHandler.isSuccessResponse(response.statusCode)) {
        throw ApiException(
            'Failed to delete user: Status ${response.statusCode}');
      }

      return true;
    } catch (e) {
      log('Error deleting user: $e');
      if (e is ApiException || e is HttpException) rethrow;
      throw ApiException('Unexpected error while deleting user: $e');
    }
  }

  List<UserModel> _parseUsersFromResponse(dynamic data) {
    if (data is! List) {
      throw ApiException(
          'Invalid response format: Expected list, got ${data.runtimeType}');
    }

    try {
      return data.map<UserModel>((json) => UserModel.fromJson(json)).toList();
    } catch (e) {
      throw ApiException('Failed to parse users data: $e');
    }
  }
}
