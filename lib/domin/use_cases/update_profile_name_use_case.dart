import '../repositories/profile_repository.dart';

class UpdateProfileNameUseCase {
  final ProfileRepository repository;

  UpdateProfileNameUseCase(this.repository);

  String get currentName => repository.currentName;
  String get currentPhone => repository.currentPhone;

  Future<void> call(String name) => repository.updateName(name);
}
