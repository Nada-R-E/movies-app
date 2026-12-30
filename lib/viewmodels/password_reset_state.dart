sealed class PasswordResetState {
  const PasswordResetState();
}

class PasswordResetInitial extends PasswordResetState {
  const PasswordResetInitial();
}

class PasswordResetSending extends PasswordResetState {
  const PasswordResetSending();
}

class PasswordResetSent extends PasswordResetState {
  const PasswordResetSent();
}

class PasswordResetFailed extends PasswordResetState {
  final String message;
  const PasswordResetFailed(this.message);
}
