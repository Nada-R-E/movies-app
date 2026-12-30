sealed class ProfileEditState {
  const ProfileEditState();
}

class ProfileEditInitial extends ProfileEditState {
  const ProfileEditInitial();
}

class ProfileEditSaving extends ProfileEditState {
  const ProfileEditSaving();
}

class ProfileEditSaved extends ProfileEditState {
  const ProfileEditSaved();
}

class ProfileEditFailed extends ProfileEditState {
  final String message;
  const ProfileEditFailed(this.message);
}
