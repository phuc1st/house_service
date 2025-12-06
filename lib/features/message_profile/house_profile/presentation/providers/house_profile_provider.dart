import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/house_profile_remote_datasource.dart';
import '../../data/repositories/house_profile_repository.dart';
import '../../data/models/house_profile_model.dart';

// ==================== Dependency Injection ====================

final dioProvider = Provider<Dio>((ref) {
  return Dio(
    BaseOptions(
      baseUrl: 'http://localhost:8080/api',
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 3),
      headers: {
        'Content-Type': 'application/json',
      },
    ),
  );
});

final houseProfileRemoteDataSourceProvider =
    Provider<HouseProfileRemoteDataSource>((ref) {
  final dio = ref.watch(dioProvider);
  return HouseProfileRemoteDataSource(dio);
});

final houseProfileRepositoryProvider = Provider<HouseProfileRepository>((ref) {
  final dataSource = ref.watch(houseProfileRemoteDataSourceProvider);
  return HouseProfileRepository(dataSource);
});

// ==================== Data Fetch Providers ====================

final houseProfileByUserIdProvider =
    FutureProvider.family<HouseProfileModel, String>(
  (ref, userId) async {
    final repository = ref.watch(houseProfileRepositoryProvider);
    return await repository.getHouseProfileByUserId(userId);
  },
);

final houseProfileByIdProvider =
    FutureProvider.family<HouseProfileModel, String>(
  (ref, id) async {
    final repository = ref.watch(houseProfileRepositoryProvider);
    return await repository.getHouseProfileById(id);
  },
);

final allHouseProfilesByUserIdProvider =
    FutureProvider.family<List<HouseProfileModel>, String>(
  (ref, userId) async {
    final repository = ref.watch(houseProfileRepositoryProvider);
    return await repository.getAllHouseProfilesByUserId(userId);
  },
);

final roomsByHouseProfileIdProvider =
    FutureProvider.family<List<RoomModel>, String>(
  (ref, houseProfileId) async {
    final repository = ref.watch(houseProfileRepositoryProvider);
    return await repository.getRoomsByHouseProfileId(houseProfileId);
  },
);

// ==================== State Management ====================

class HouseProfileState {
  final bool isLoading;
  final HouseProfileModel? data;
  final String? error;

  const HouseProfileState({
    this.isLoading = false,
    this.data,
    this.error,
  });

  HouseProfileState copyWith({
    bool? isLoading,
    HouseProfileModel? data,
    String? error,
  }) {
    return HouseProfileState(
      isLoading: isLoading ?? this.isLoading,
      data: data ?? this.data,
      error: error ?? this.error,
    );
  }
}

class HouseProfileNotifier extends StateNotifier<HouseProfileState> {
  final HouseProfileRepository _repository;

  HouseProfileNotifier(this._repository) : super(const HouseProfileState());

  Future<void> createHouseProfile({
    required String userId,
    required String address,
    required String houseType,
    String? area,
    String? specialNotes,
    required List<RoomRequestModel> rooms,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _repository.createHouseProfile(
        userId: userId,
        address: address,
        houseType: houseType,
        area: area,
        specialNotes: specialNotes,
        rooms: rooms,
      );

      state = HouseProfileState(isLoading: false, data: result);
    } catch (e) {
      state = HouseProfileState(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateHouseProfile({
    required String id,
    required String userId,
    required String address,
    required String houseType,
    String? area,
    String? specialNotes,
    required List<RoomRequestModel> rooms,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _repository.updateHouseProfile(
        id: id,
        userId: userId,
        address: address,
        houseType: houseType,
        area: area,
        specialNotes: specialNotes,
        rooms: rooms,
      );

      state = HouseProfileState(isLoading: false, data: result);
    } catch (e) {
      state = HouseProfileState(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteHouseProfile(String id) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await _repository.deleteHouseProfile(id);
      state = const HouseProfileState(isLoading: false);
    } catch (e) {
      state = HouseProfileState(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = const HouseProfileState();
  }
}

final houseProfileProvider =
    StateNotifierProvider<HouseProfileNotifier, HouseProfileState>(
  (ref) {
    final repository = ref.watch(houseProfileRepositoryProvider);
    return HouseProfileNotifier(repository);
  },
);


