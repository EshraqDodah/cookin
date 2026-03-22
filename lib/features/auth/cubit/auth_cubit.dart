import 'package:cookin/features/auth/cubit/auth_state.dart';
import 'package:cookin/features/auth/services/auth_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthService _authService = AuthService();

  AuthCubit() : super(AuthInitial());

  Future<void> login(String email, String password, String appRole) async {
    emit(AuthLoading());
    try {
      final user = await _authService.login(email, password, appRole);
      if (user != null) {
        emit(AuthSuccess(user));
      } else {
        emit(AuthError('Login failed'));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> register({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    emit(AuthLoading());
    try {
      final user = await _authService.register(
        email: email,
        password: password,
        name: name,
        createdAt: DateTime.now(),
        role: role,
      );
      if (user != null) {
        emit(AuthSuccess(user));
      } else {
        emit(AuthError('register failed'));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> logout() async {
    emit(AuthLoading());
    try {
      await _authService.logout();
      emit(AuthInitial());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> resetPassword(String email) async {
    emit(PasswordResetLoading());
    try {
      await _authService.resetPassword(email);
      emit(PasswordResetSuccess());
    } catch (e) {
      emit(PasswordResetError(e.toString()));
    }
  }

  //
  // // إنشاء حساب مع الاسم والدور
  // Future<void> register({
  //   required String email,
  //   required String password,
  //   required String name,
  //   required String role,
  // }) async {
  //   emit(AuthLoading());
  //   try {
  //     final userModel = await _authService.register(
  //       email: email,
  //       password: password,
  //       name: name,
  //       role: role,
  //     );
  //
  //     if (userModel != null) {
  //       emit(AuthSuccess(userModel));
  //     } else {
  //       emit(AuthError('Registration failed'));
  //     }
  //   } catch (e) {
  //     emit(AuthError(e.toString()));
  //   }
  // }
  //
  // // تسجيل خروج
  // Future<void> logout() async {
  //   emit(AuthLoading());
  //   try {
  //     await _authService.logout();
  //     emit(AuthInitial());
  //   } catch (e) {
  //     emit(AuthError(e.toString()));
  //   }
  // }
  //
  // // مسح حالة الخطأ
  // void clearError() {
  //   if (state is AuthError) {
  //     emit(AuthInitial());
  //   }
  // }
  //
}
