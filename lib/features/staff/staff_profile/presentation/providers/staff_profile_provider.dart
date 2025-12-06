import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/staff_profile_remote_datasource.dart';
import '../../data/repositories/staff_profile_repository.dart';
import '../../data/models/staff_profile.dart';

// ==================== Dependency Injection ====================

final staffProfileRemoteDataSourceProvider =
    Provider<StaffProfileRemoteDataSource>((ref) {
  return StaffProfileRemoteDataSource();
});

final staffProfileRepositoryProvider = Provider<StaffProfileRepository>((ref) {
  final dataSource = ref.watch(staffProfileRemoteDataSourceProvider);
  return StaffProfileRepository(dataSource);
});

// ==================== Data Fetch Providers ====================

final allStaffProfilesProvider = FutureProvider<List<StaffProfileModel>>((ref) async {
  final repository = ref.watch(staffProfileRepositoryProvider);
  return await repository.getAllStaffProfiles();
});

// Search Staff Profiles Provider (FutureProvider.family for keyword parameter)
final searchStaffProfilesProvider = FutureProvider.family<List<StaffProfileModel>, String?>(
  (ref, keyword) async {
    final repository = ref.watch(staffProfileRepositoryProvider);
    return await repository.searchStaffProfiles(keyword);
  },
);

// Get Staff Profile By ID Provider
final staffProfileByIdProvider = FutureProvider.family<StaffProfileModel, String>(
  (ref, staffId) async {
    final repository = ref.watch(staffProfileRepositoryProvider);
    return await repository.getStaffProfileById(staffId);
  },
);

// ==================== Fetch Profile State ====================

class FetchProfileState {
  final bool isLoading;
  final StaffProfileModel? data;
  final String? error;

  const FetchProfileState({
    this.isLoading = false,
    this.data,
    this.error,
  });

  FetchProfileState copyWith({
    bool? isLoading,
    StaffProfileModel? data,
    String? error,
  }) {
    return FetchProfileState(
      isLoading: isLoading ?? this.isLoading,
      data: data ?? this.data,
      error: error ?? this.error,
    );
  }
}

class FetchProfileNotifier extends StateNotifier<FetchProfileState> {
  final StaffProfileRepository _repository;

  FetchProfileNotifier(this._repository) : super(const FetchProfileState());

  Future<void> loadProfile(String userId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _repository.getMyProfile(userId);
      state = FetchProfileState(isLoading: false, data: result);
    } catch (e) {
      state = FetchProfileState(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = const FetchProfileState();
  }
}

final fetchProfileProvider =
    StateNotifierProvider<FetchProfileNotifier, FetchProfileState>(
  (ref) {
    final repository = ref.watch(staffProfileRepositoryProvider);
    return FetchProfileNotifier(repository);
  },
);

// ==================== Update Profile State ====================

class UpdateProfileState {
  final bool isLoading;
  final StaffProfileModel? data;
  final String? error;

  const UpdateProfileState({
    this.isLoading = false,
    this.data,
    this.error,
  });

  UpdateProfileState copyWith({
    bool? isLoading,
    StaffProfileModel? data,
    String? error,
  }) {
    return UpdateProfileState(
      isLoading: isLoading ?? this.isLoading,
      data: data ?? this.data,
      error: error ?? this.error,
    );
  }
}

class UpdateProfileNotifier extends StateNotifier<UpdateProfileState> {
  final StaffProfileRepository _repository;

  UpdateProfileNotifier(this._repository) : super(const UpdateProfileState());

  Future<void> updateProfile(
    String userId,
    UpdateStaffProfileRequest request,
  ) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _repository.updateMyProfile(userId, request);
      state = UpdateProfileState(isLoading: false, data: result);
    } catch (e) {
      state = UpdateProfileState(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = const UpdateProfileState();
  }
}

final updateProfileProvider =
    StateNotifierProvider<UpdateProfileNotifier, UpdateProfileState>(
  (ref) {
    final repository = ref.watch(staffProfileRepositoryProvider);
    return UpdateProfileNotifier(repository);
  },
);

