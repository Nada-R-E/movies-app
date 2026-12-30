import 'package:flutter_bloc/flutter_bloc.dart';

import '../domin/repositories/auth_repository.dart';
import '../domin/use_cases/sign_in_use_case.dart';
import 'login_state.dart';

class LoginViewModel extends Cubit<LoginState> {
  final SignInUseCase signIn;

  LoginViewModel(this.signIn) : super(const LoginInitial());

  Future<bool> login({required String email, required String password}) async {
    emit(const LoginLoading());
    try {
      await signIn(email: email, password: password);
      emit(const LoginSuccess());
      return true;
    } on AuthFailure catch (error) {
      emit(LoginFailure(error.message));
      return false;
    }
  }
}
