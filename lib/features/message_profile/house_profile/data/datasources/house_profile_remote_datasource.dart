import 'package:dio/dio.dart';
import '../models/house_profile_model.dart';

class HouseProfileRemoteDataSource {
  final Dio _dio;

  HouseProfileRemoteDataSource(this._dio);

  Future<HouseProfileModel> createHouseProfile(
      HouseProfileRequestModel request) async {
    try {
      final response =
          await _dio.post('/house-profiles', data: request.toJson());
      return HouseProfileModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<HouseProfileModel> getHouseProfileById(String id) async {
    try {
      final response = await _dio.get('/house-profiles/$id');
      return HouseProfileModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<HouseProfileModel> getHouseProfileByUserId(String userId) async {
    try {
      final response = await _dio.get('/house-profiles/user/$userId');
      return HouseProfileModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<HouseProfileModel>> getAllHouseProfilesByUserId(
      String userId) async {
    try {
      final response = await _dio.get('/house-profiles/user/$userId/all');
      return (response.data as List)
          .map((json) => HouseProfileModel.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<HouseProfileModel> updateHouseProfile(
      String id, HouseProfileRequestModel request) async {
    try {
      final response =
          await _dio.put('/house-profiles/$id', data: request.toJson());
      return HouseProfileModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteHouseProfile(String id) async {
    try {
      await _dio.delete('/house-profiles/$id');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<RoomModel>> getRoomsByHouseProfileId(String houseProfileId) async {
    try {
      final response = await _dio.get('/rooms/house-profile/$houseProfileId');
      return (response.data as List)
          .map((json) => RoomModel.fromJson(json as Map<String, dynamic>))
          .toList();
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


