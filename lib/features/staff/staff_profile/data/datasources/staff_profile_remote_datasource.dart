import 'package:dio/dio.dart';
import 'package:project/shared/network/dio_client.dart';
import '../models/staff_profile.dart';

class StaffProfileRemoteDataSource {
  final Dio _dio = DioClient().dio;

  Future<List<StaffProfileModel>> getAllStaffProfiles() async {
    try {
      final response = await _dio.get('/staff-profiles');
      return (response.data as List)
          .map((json) => StaffProfileModel.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<StaffProfileModel>> searchStaffProfiles(String? keyword) async {
    try {
      final response = await _dio.get(
        '/staff-profiles/search',
        queryParameters: keyword != null && keyword.isNotEmpty
            ? {'keyword': keyword}
            : null,
      );
      return (response.data as List)
          .map((json) => StaffProfileModel.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<StaffProfileModel> getStaffProfileById(String staffId) async {
    try {
      final response = await _dio.get('/staff-profiles/$staffId');
      return StaffProfileModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<StaffProfileModel> getMyProfile(String userId) async {
    try {
      final response = await _dio.get(
        '/staff-profiles/me',
        options: Options(
          headers: {'X-User-Id': userId},
        ),
      );
      return StaffProfileModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<StaffProfileModel> updateMyProfile(
    String userId,
    UpdateStaffProfileRequest request,
  ) async {
    try {
      final response = await _dio.put(
        '/staff-profiles/me',
        data: request.toJson(),
        options: Options(
          headers: {'X-User-Id': userId},
        ),
      );
      return StaffProfileModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Exception _handleError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception('Timeout error: ${e.message}');
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = e.response?.data['message'] ?? 'Unknown error';
        return Exception('Error $statusCode: $message');
      default:
        return Exception('Network error: ${e.message}');
    }
  }
}

