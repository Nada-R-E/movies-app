abstract class AuthRepository {
  Future<void> signIn({required String email, required String password});
  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
    required String phone,
    required int avatarId,
  });
  Future<void> sendPasswordResetEmail(String email);
}

class AuthFailure implements Exception {
  final String message;
  const AuthFailure(this.message);
}
