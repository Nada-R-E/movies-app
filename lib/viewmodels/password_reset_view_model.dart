import 'package:flutter_bloc/flutter_bloc.dart';

import '../domin/repositories/auth_repository.dart';
import '../domin/use_cases/send_password_reset_email_use_case.dart';
import 'password_reset_state.dart';

class PasswordResetViewModel extends Cubit<PasswordResetState> {
  final SendPasswordResetEmailUseCase sendResetEmail;

  PasswordResetViewModel(this.sendResetEmail)
    : super(const PasswordResetInitial());

  Future<bool> send(String email) async {
    emit(const PasswordResetSending());
    try {
      await sendResetEmail(email.trim());
      emit(const PasswordResetSent());
      return true;
    } on AuthFailure catch (error) {
      emit(PasswordResetFailed(error.message));
      return false;
    }
  }
}
