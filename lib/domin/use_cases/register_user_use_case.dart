import '../repositories/auth_repository.dart';

class RegisterUserUseCase {
  final AuthRepository repository;

  RegisterUserUseCase(this.repository);

  Future<void> call({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
    required String phone,
    required int avatarId,
  }) => repository.register(
    name: name,
    email: email,
    password: password,
    confirmPassword: confirmPassword,
    phone: phone,
    avatarId: avatarId,
  );
}
