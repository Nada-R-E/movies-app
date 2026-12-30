abstract class ProfileRepository {
  String get currentName;
  String get currentEmail;
  String get currentPhone;
  Future<void> updateName(String name);
  Future<void> signOut();
}

class ProfileUpdateFailure implements Exception {
  final String message;
  const ProfileUpdateFailure(this.message);
}
