import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/booking_remote_datasource.dart';
import '../../data/repositories/booking_repository.dart';
import '../../data/models/booking_model.dart';

// ==================== Dependency Injection ====================

final bookingRemoteDataSourceProvider = Provider<BookingRemoteDataSource>((ref) {
  return BookingRemoteDataSource();
});

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  final dataSource = ref.watch(bookingRemoteDataSourceProvider);
  return BookingRepository(dataSource);
});

// ==================== Data Fetch Providers ====================

final bookingByIdProvider = FutureProvider.family<BookingModel, String>(
  (ref, id) async {
    final repository = ref.watch(bookingRepositoryProvider);
    return await repository.getBookingById(id);
  },
);

final bookingsByCustomerIdProvider =
    FutureProvider.family<List<BookingModel>, String>(
  (ref, customerId) async {
    final repository = ref.watch(bookingRepositoryProvider);
    return await repository.getBookingsByCustomerId(customerId);
  },
);

final bookingsByStaffIdProvider =
    FutureProvider.family<List<BookingModel>, String>(
  (ref, staffId) async {
    final repository = ref.watch(bookingRepositoryProvider);
    return await repository.getBookingsByStaffId(staffId);
  },
);

final nextJobByStaffIdProvider =
    FutureProvider.family<BookingModel?, String>(
  (ref, staffId) async {
    final repository = ref.watch(bookingRepositoryProvider);
    return await repository.getNextJobByStaffId(staffId);
  },
);

final bookingsByStaffIdAndStatusProvider =
    FutureProvider.family<List<BookingModel>, BookingStatusParams>(
  (ref, params) async {
    final repository = ref.watch(bookingRepositoryProvider);
    return await repository.getBookingsByStaffIdAndStatus(params.staffId, params.status);
  },
);

// Helper class for provider parameters
class BookingStatusParams {
  final String staffId;
  final String status;

  BookingStatusParams({required this.staffId, required this.status});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookingStatusParams &&
          runtimeType == other.runtimeType &&
          staffId == other.staffId &&
          status == other.status;

  @override
  int get hashCode => staffId.hashCode ^ status.hashCode;
}

// ==================== State Management ====================

// Create Booking State
class CreateBookingState {
  final bool isLoading;
  final BookingModel? data;
  final String? error;

  const CreateBookingState({
    this.isLoading = false,
    this.data,
    this.error,
  });

  CreateBookingState copyWith({
    bool? isLoading,
    BookingModel? data,
    String? error,
  }) {
    return CreateBookingState(
      isLoading: isLoading ?? this.isLoading,
      data: data ?? this.data,
      error: error ?? this.error,
    );
  }
}

// Create Booking Notifier
class CreateBookingNotifier extends StateNotifier<CreateBookingState> {
  final BookingRepository _repository;

  CreateBookingNotifier(this._repository) : super(const CreateBookingState());

  Future<void> submit({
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
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _repository.createBooking(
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

      state = CreateBookingState(isLoading: false, data: result);
    } catch (e) {
      state = CreateBookingState(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = const CreateBookingState();
  }
}

final createBookingProvider =
    StateNotifierProvider<CreateBookingNotifier, CreateBookingState>(
  (ref) {
    final repository = ref.watch(bookingRepositoryProvider);
    return CreateBookingNotifier(repository);
  },
);

// ==================== Update Booking Status State ====================

class UpdateBookingStatusState {
  final bool isLoading;
  final BookingModel? data;
  final String? error;

  const UpdateBookingStatusState({
    this.isLoading = false,
    this.data,
    this.error,
  });

  UpdateBookingStatusState copyWith({
    bool? isLoading,
    BookingModel? data,
    String? error,
  }) {
    return UpdateBookingStatusState(
      isLoading: isLoading ?? this.isLoading,
      data: data ?? this.data,
      error: error ?? this.error,
    );
  }
}

class UpdateBookingStatusNotifier extends StateNotifier<UpdateBookingStatusState> {
  final BookingRepository _repository;

  UpdateBookingStatusNotifier(this._repository) : super(const UpdateBookingStatusState());

  Future<void> updateStatus(String bookingId, String status) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _repository.updateBookingStatus(bookingId, status);
      state = UpdateBookingStatusState(isLoading: false, data: result);
    } catch (e) {
      state = UpdateBookingStatusState(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = const UpdateBookingStatusState();
  }
}

final updateBookingStatusProvider =
    StateNotifierProvider<UpdateBookingStatusNotifier, UpdateBookingStatusState>(
  (ref) {
    final repository = ref.watch(bookingRepositoryProvider);
    return UpdateBookingStatusNotifier(repository);
  },
);

// ==================== Update Booking State ====================

class UpdateBookingState {
  final bool isLoading;
  final BookingModel? data;
  final String? error;

  const UpdateBookingState({
    this.isLoading = false,
    this.data,
    this.error,
  });

  UpdateBookingState copyWith({
    bool? isLoading,
    BookingModel? data,
    String? error,
  }) {
    return UpdateBookingState(
      isLoading: isLoading ?? this.isLoading,
      data: data ?? this.data,
      error: error ?? this.error,
    );
  }
}

class UpdateBookingNotifier extends StateNotifier<UpdateBookingState> {
  final BookingRepository _repository;

  UpdateBookingNotifier(this._repository) : super(const UpdateBookingState());

  Future<void> updateBooking({
    required String bookingId,
    required String selectedDate,
    required String startTime,
    required int duration,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _repository.updateBooking(
        id: bookingId,
        selectedDate: selectedDate,
        startTime: startTime,
        duration: duration,
      );
      state = UpdateBookingState(isLoading: false, data: result);
    } catch (e) {
      state = UpdateBookingState(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = const UpdateBookingState();
  }
}

final updateBookingProvider =
    StateNotifierProvider<UpdateBookingNotifier, UpdateBookingState>(
  (ref) {
    final repository = ref.watch(bookingRepositoryProvider);
    return UpdateBookingNotifier(repository);
  },
);


