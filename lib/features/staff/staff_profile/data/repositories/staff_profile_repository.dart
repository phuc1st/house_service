import '../datasources/staff_profile_remote_datasource.dart';
import '../models/staff_profile.dart';

class StaffProfileRepository {
  final StaffProfileRemoteDataSource _remoteDataSource;

  StaffProfileRepository(this._remoteDataSource);

  Future<List<StaffProfileModel>> getAllStaffProfiles() async {
    return await _remoteDataSource.getAllStaffProfiles();
  }

  Future<List<StaffProfileModel>> searchStaffProfiles(String? keyword) async {
    return await _remoteDataSource.searchStaffProfiles(keyword);
  }

  Future<StaffProfileModel> getStaffProfileById(String staffId) async {
    return await _remoteDataSource.getStaffProfileById(staffId);
  }

  Future<StaffProfileModel> getMyProfile(String userId) async {
    return await _remoteDataSource.getMyProfile(userId);
  }

  Future<StaffProfileModel> updateMyProfile(
    String userId,
    UpdateStaffProfileRequest request,
  ) async {
    return await _remoteDataSource.updateMyProfile(userId, request);
  }
}

