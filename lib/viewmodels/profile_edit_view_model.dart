import 'package:flutter_bloc/flutter_bloc.dart';

import '../domin/repositories/profile_repository.dart';
import '../domin/use_cases/update_profile_name_use_case.dart';
import 'profile_edit_state.dart';

class ProfileEditViewModel extends Cubit<ProfileEditState> {
  final UpdateProfileNameUseCase updateProfileName;

  ProfileEditViewModel(this.updateProfileName)
    : super(const ProfileEditInitial());

  String get currentName => updateProfileName.currentName;
  String get currentPhone => updateProfileName.currentPhone;

  Future<bool> save(String name) async {
    if (name.trim().isEmpty) {
      emit(const ProfileEditFailed('Enter your name first.'));
      return false;
    }
    emit(const ProfileEditSaving());
    try {
      await updateProfileName(name.trim());
      emit(const ProfileEditSaved());
      return true;
    } on ProfileUpdateFailure catch (error) {
      emit(ProfileEditFailed(error.message));
      return false;
    } catch (error) {
      emit(ProfileEditFailed(error.toString()));
      return false;
    }
  }
}
