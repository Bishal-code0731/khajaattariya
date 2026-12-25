/// Sign-up worked, but the backend wants the email confirmed before the first login.
class EmailConfirmationRequiredException implements Exception {
  const EmailConfirmationRequiredException(this.email);
  final String email;

  @override
  String toString() => 'EmailConfirmationRequiredException';
}

/// The profile exists but an admin has disabled it (`is_active = false`).
class AccountDisabledException implements Exception {
  const AccountDisabledException();

  @override
  String toString() => 'AccountDisabledException';
}

enum AccountDeletionBlock { activeOrders, cashInHand, adminAccount }

class AccountDeletionBlockedException implements Exception {
  const AccountDeletionBlockedException(this.reason);
  final AccountDeletionBlock reason;

  @override
  String toString() => 'AccountDeletionBlockedException(${reason.name})';
}

/// The server no longer trusts this phone's device key (removed, replaced or
/// the fingerprints on the phone changed). Biometric login must be set up again.
class DeviceNotTrustedException implements Exception {
  const DeviceNotTrustedException();

  @override
  String toString() => 'DeviceNotTrustedException';
}

/// Login with an email that was never verified.
class EmailNotVerifiedException implements Exception {
  const EmailNotVerifiedException(this.email);
  final String email;

  @override
  String toString() => 'EmailNotVerifiedException';
}
