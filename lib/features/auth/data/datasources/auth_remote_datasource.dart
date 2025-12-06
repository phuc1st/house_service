import 'package:dio/dio.dart';
import '../../../../shared/network/dio_client.dart';
import '../models/auth_models.dart';

class AuthRemoteDataSource {
  final Dio _dio = DioClient.instance;

  /// Register new user
  Future<UserModel> register(RegisterRequestModel request) async {
    try {
      final response = await _dio.post(
        '/auth/register',
        data: request.toJson(),
      );
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Login user
  Future<LoginResponseModel> login(LoginRequestModel request) async {
    try {
      final response = await _dio.post(
        '/auth/login',
        data: request.toJson(),
      );
      return LoginResponseModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get user by ID
  Future<UserModel> getUserById(String id) async {
    try {
      final response = await _dio.get('/auth/users/$id');
      return UserModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Handle Dio errors
  Exception _handleError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('Kết nối timeout. Vui lòng kiểm tra internet.');
      
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = e.response?.data['message'] ?? 
                       e.response?.data['error'] ?? 
                       'Lỗi không xác định';
        return Exception('Error $statusCode: $message');
      
      case DioExceptionType.cancel:
        return Exception('Request bị hủy');
      
      case DioExceptionType.connectionError:
        return Exception('Không có kết nối internet');
      
      default:
        return Exception('Lỗi mạng: ${e.message}');
    }
  }
}



