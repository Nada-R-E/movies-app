import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../api/services/route_movies_api.dart';
import '../../domin/repositories/auth_repository.dart';
import '../movie_library_store.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth firebaseAuth;

  AuthRepositoryImpl(this.firebaseAuth);

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (error) {
      final message = switch (error.code) {
        'user-not-found' => 'No account was found for this email.',
        'wrong-password' ||
        'invalid-credential' => 'Email or password is incorrect.',
        'invalid-email' => 'Enter a valid email address.',
        _ => error.message ?? 'Could not sign in. Please try again.',
      };
      throw AuthFailure(message);
    }
  }

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
    required String phone,
    required int avatarId,
  }) async {
    try {
      final credential = await firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await credential.user?.updateDisplayName(name.trim());
      final token = await RouteMoviesApi.register(
        name: name,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
        phone: phone,
        avatarId: avatarId,
      );
      await MovieLibraryStore.saveApiToken(token);
    } on FirebaseAuthException catch (error) {
      final message = switch (error.code) {
        'weak-password' => 'The password provided is too weak.',
        'email-already-in-use' => 'The account already exists for that email.',
        _ => error.message ?? 'Could not create the account.',
      };
      throw AuthFailure(message);
    } on DioException catch (error) {
      final data = error.response?.data;
      final message = data is Map
          ? (data['message'] as String? ??
                'Could not create the movie API account.')
          : 'Could not create the movie API account. Check your connection and try again.';
      throw AuthFailure(message);
    } catch (error) {
      throw AuthFailure(error.toString());
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(error.message ?? 'Could not send reset email.');
    }
  }
}
