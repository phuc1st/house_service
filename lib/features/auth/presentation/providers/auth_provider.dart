import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/models/auth_models.dart';

// ==================== Dependency Injection Providers ====================

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSource();
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dataSource = ref.watch(authRemoteDataSourceProvider);
  return AuthRepository(dataSource);
});

// ==================== Data Fetch Providers ====================

final userByIdProvider = FutureProvider.family<UserModel, String>(
  (ref, id) async {
    final repository = ref.watch(authRepositoryProvider);
    return await repository.getUserById(id);
  },
);

// ==================== Register State & Notifier ====================

class RegisterState {
  final bool isLoading;
  final UserModel? data;
  final String? error;

  const RegisterState({
    this.isLoading = false,
    this.data,
    this.error,
  });

  RegisterState copyWith({
    bool? isLoading,
    UserModel? data,
    String? error,
  }) {
    return RegisterState(
      isLoading: isLoading ?? this.isLoading,
      data: data ?? this.data,
      error: error ?? this.error,
    );
  }
}

class RegisterNotifier extends StateNotifier<RegisterState> {
  final AuthRepository _repository;

  RegisterNotifier(this._repository) : super(const RegisterState());

  Future<void> submit({
    required String name,
    required String email,
    required String phone,
    String? gender,
    required String password,
    required String role,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _repository.register(
        name: name,
        email: email,
        phone: phone,
        gender: gender,
        password: password,
        role: role,
      );
      
      state = RegisterState(isLoading: false, data: result);
    } catch (e) {
      state = RegisterState(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = const RegisterState();
  }
}

final registerUserProvider = StateNotifierProvider<RegisterNotifier, RegisterState>(
  (ref) {
    final repository = ref.watch(authRepositoryProvider);
    return RegisterNotifier(repository);
  },
);

// ==================== Login State & Notifier ====================

class LoginState {
  final bool isLoading;
  final LoginResponseModel? data;
  final String? error;

  const LoginState({
    this.isLoading = false,
    this.data,
    this.error,
  });

  LoginState copyWith({
    bool? isLoading,
    LoginResponseModel? data,
    String? error,
  }) {
    return LoginState(
      isLoading: isLoading ?? this.isLoading,
      data: data ?? this.data,
      error: error ?? this.error,
    );
  }
}

class LoginNotifier extends StateNotifier<LoginState> {
  final AuthRepository _repository;

  LoginNotifier(this._repository) : super(const LoginState());

  Future<void> submit({
    required String phone,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await _repository.login(
        phone: phone,
        password: password,
      );
      
      state = LoginState(isLoading: false, data: result);
    } catch (e) {
      state = LoginState(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = const LoginState();
  }
}

final loginUserProvider = StateNotifierProvider<LoginNotifier, LoginState>(
  (ref) {
    final repository = ref.watch(authRepositoryProvider);
    return LoginNotifier(repository);
  },
);

// ==================== Current User State Provider ====================

class CurrentUserNotifier extends StateNotifier<LoginResponseModel?> {
  CurrentUserNotifier() : super(null);

  void setUser(LoginResponseModel user) {
    state = user;
  }

  void logout() {
    state = null;
  }
}

final currentUserProvider = StateNotifierProvider<CurrentUserNotifier, LoginResponseModel?>(
  (ref) => CurrentUserNotifier(),
);

