import '../datasources/booking_remote_datasource.dart';
import '../models/booking_model.dart';

class BookingRepository {
  final BookingRemoteDataSource _remoteDataSource;

  BookingRepository(this._remoteDataSource);

  Future<BookingModel> createBooking({
    required String customerId,
    required String staffId,
    String? houseProfileId,
    required String serviceName,
    required String selectedDate,
    required String startTime,
    required int duration,
    required String address,
    String? addressDetail,
    String? notes,
    required double servicePricePerHour,
    required double serviceFeePercent,
    required int quantity,
  }) async {
    final request = CreateBookingRequest(
      customerId: customerId,
      staffId: staffId,
      houseProfileId: houseProfileId,
      serviceName: serviceName,
      selectedDate: selectedDate,
      startTime: startTime,
      duration: duration,
      address: address,
      addressDetail: addressDetail,
      notes: notes,
      servicePricePerHour: servicePricePerHour,
      serviceFeePercent: serviceFeePercent,
      quantity: quantity,
    );
    return await _remoteDataSource.createBooking(request);
  }

  Future<BookingModel> getBookingById(String id) async {
    return await _remoteDataSource.getBookingById(id);
  }

  Future<List<BookingModel>> getBookingsByCustomerId(String customerId) async {
    return await _remoteDataSource.getBookingsByCustomerId(customerId);
  }

  Future<List<BookingModel>> getBookingsByStaffId(String staffId) async {
    return await _remoteDataSource.getBookingsByStaffId(staffId);
  }

  Future<BookingModel?> getNextJobByStaffId(String staffId) async {
    return await _remoteDataSource.getNextJobByStaffId(staffId);
  }

  Future<List<BookingModel>> getBookingsByStaffIdAndStatus(String staffId, String status) async {
    return await _remoteDataSource.getBookingsByStaffIdAndStatus(staffId, status);
  }

  Future<BookingModel> updateBookingStatus(String id, String status) async {
    return await _remoteDataSource.updateBookingStatus(id, status);
  }

  Future<BookingModel> updateBooking({
    required String id,
    required String selectedDate,
    required String startTime,
    required int duration,
  }) async {
    return await _remoteDataSource.updateBooking(
      id: id,
      selectedDate: selectedDate,
      startTime: startTime,
      duration: duration,
    );
  }

  Future<void> deleteBooking(String id) async {
    return await _remoteDataSource.deleteBooking(id);
  }
}


