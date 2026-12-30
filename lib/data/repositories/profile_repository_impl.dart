import 'package:firebase_auth/firebase_auth.dart';

import '../../domin/repositories/profile_repository.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final FirebaseAuth auth;

  ProfileRepositoryImpl(this.auth);

  @override
  String get currentName => auth.currentUser?.displayName ?? '';

  @override
  String get currentEmail => auth.currentUser?.email ?? '';

  @override
  String get currentPhone => auth.currentUser?.phoneNumber ?? '';

  @override
  Future<void> updateName(String name) async {
    try {
      await auth.currentUser?.updateDisplayName(name);
    } on FirebaseAuthException catch (error) {
      throw ProfileUpdateFailure(error.message ?? 'Could not update profile.');
    }
  }

  @override
  Future<void> signOut() => auth.signOut();
}
