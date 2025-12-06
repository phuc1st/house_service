import '../datasources/house_profile_remote_datasource.dart';
import '../models/house_profile_model.dart';

class HouseProfileRepository {
  final HouseProfileRemoteDataSource _remoteDataSource;

  HouseProfileRepository(this._remoteDataSource);

  Future<HouseProfileModel> createHouseProfile({
    required String userId,
    required String address,
    required String houseType,
    String? area,
    String? specialNotes,
    required List<RoomRequestModel> rooms,
  }) async {
    final request = HouseProfileRequestModel(
      userId: userId,
      address: address,
      houseType: houseType,
      area: area,
      specialNotes: specialNotes,
      rooms: rooms,
    );
    return await _remoteDataSource.createHouseProfile(request);
  }

  Future<HouseProfileModel> getHouseProfileById(String id) async {
    return await _remoteDataSource.getHouseProfileById(id);
  }

  Future<HouseProfileModel> getHouseProfileByUserId(String userId) async {
    return await _remoteDataSource.getHouseProfileByUserId(userId);
  }

  Future<List<HouseProfileModel>> getAllHouseProfilesByUserId(
      String userId) async {
    return await _remoteDataSource.getAllHouseProfilesByUserId(userId);
  }

  Future<HouseProfileModel> updateHouseProfile({
    required String id,
    required String userId,
    required String address,
    required String houseType,
    String? area,
    String? specialNotes,
    required List<RoomRequestModel> rooms,
  }) async {
    final request = HouseProfileRequestModel(
      userId: userId,
      address: address,
      houseType: houseType,
      area: area,
      specialNotes: specialNotes,
      rooms: rooms,
    );
    return await _remoteDataSource.updateHouseProfile(id, request);
  }

  Future<void> deleteHouseProfile(String id) async {
    return await _remoteDataSource.deleteHouseProfile(id);
  }

  Future<List<RoomModel>> getRoomsByHouseProfileId(String houseProfileId) async {
    return await _remoteDataSource.getRoomsByHouseProfileId(houseProfileId);
  }
}


