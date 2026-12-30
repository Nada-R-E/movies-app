import 'package:flutter_bloc/flutter_bloc.dart';

import '../domin/repositories/auth_repository.dart';
import '../domin/use_cases/register_user_use_case.dart';
import 'register_state.dart';

class RegisterViewModel extends Cubit<RegisterState> {
  final RegisterUserUseCase registerUser;

  RegisterViewModel(this.registerUser) : super(const RegisterInitial());

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
    required String phone,
    required int avatarId,
  }) async {
    emit(const RegisterLoading());
    try {
      await registerUser(
        name: name,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
        phone: phone,
        avatarId: avatarId,
      );
      emit(const RegisterSuccess());
      return true;
    } on AuthFailure catch (error) {
      emit(RegisterFailure(error.message));
      return false;
    } catch (error) {
      emit(RegisterFailure(error.toString()));
      return false;
    }
  }
}
