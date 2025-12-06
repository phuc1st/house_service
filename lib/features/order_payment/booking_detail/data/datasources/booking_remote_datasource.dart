import 'package:dio/dio.dart';
import '../../../../../shared/network/dio_client.dart';
import '../models/booking_model.dart';

class BookingRemoteDataSource {
  final Dio _dio = DioClient().dio;

  Future<BookingModel> createBooking(CreateBookingRequest request) async {
    try {
      final response = await _dio.post('/bookings', data: request.toJson());
      return BookingModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<BookingModel> getBookingById(String id) async {
    try {
      final response = await _dio.get('/bookings/$id');
      return BookingModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<BookingModel>> getBookingsByCustomerId(String customerId) async {
    try {
      final response = await _dio.get('/bookings/customer/$customerId');
      return (response.data as List)
          .map((json) => BookingModel.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<BookingModel>> getBookingsByStaffId(String staffId) async {
    try {
      final response = await _dio.get('/bookings/staff/$staffId');
      return (response.data as List)
          .map((json) => BookingModel.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<BookingModel?> getNextJobByStaffId(String staffId) async {
    try {
      final response = await _dio.get('/bookings/staff/$staffId/next-job');
      if (response.statusCode == 204) {
        return null; // No content - no next job
      }
      return BookingModel.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 204) {
        return null; // No content
      }
      throw _handleError(e);
    }
  }

  Future<List<BookingModel>> getBookingsByStaffIdAndStatus(String staffId, String status) async {
    try {
      final response = await _dio.get('/bookings/staff/$staffId/status/$status');
      return (response.data as List)
          .map((json) => BookingModel.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<BookingModel> updateBookingStatus(String id, String status) async {
    try {
      final response = await _dio.patch(
        '/bookings/$id/status',
        queryParameters: {'status': status},
      );
      return BookingModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<BookingModel> updateBooking({
    required String id,
    required String selectedDate,
    required String startTime,
    required int duration,
  }) async {
    try {
      final response = await _dio.patch(
        '/bookings/$id',
        data: {
          'selectedDate': selectedDate,
          'startTime': startTime,
          'duration': duration,
        },
      );
      return BookingModel.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteBooking(String id) async {
    try {
      await _dio.delete('/bookings/$id');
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


