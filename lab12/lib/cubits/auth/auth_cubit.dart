import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_state.dart';
class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthInitial());
  Future<void> login(String email, String password) async {
    emit(AuthLoading());
    await Future.delayed(const Duration(seconds: 2));
    if (email == 'student@narxoz.kz' && password == '123456') {
      emit(
        const AuthSuccess(
          username: 'Narxoz Student',
          email: 'student@narxoz.kz',
        ),
      );
    } else {
      emit(
        const AuthError('Invalid email or password'),
      );
    }
  }
}
