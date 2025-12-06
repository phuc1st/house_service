import '../datasources/auth_remote_datasource.dart';
import '../models/auth_models.dart';

class AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  AuthRepository(this._remoteDataSource);

  Future<UserModel> register({
    required String name,
    required String email,
    required String phone,
    String? gender,
    required String password,
    required String role,
  }) async {
    final request = RegisterRequestModel(
      name: name,
      email: email,
      phone: phone,
      gender: gender,
      password: password,
      role: role,
    );
    return await _remoteDataSource.register(request);
  }

  Future<LoginResponseModel> login({
    required String phone,
    required String password,
  }) async {
    final request = LoginRequestModel(
      phone: phone,
      password: password,
    );
    return await _remoteDataSource.login(request);
  }

  Future<UserModel> getUserById(String id) async {
    return await _remoteDataSource.getUserById(id);
  }
}



