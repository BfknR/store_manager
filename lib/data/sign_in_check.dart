/// Firebase Auth error codes that mean "try again later" rather than "this
/// sign-in is gone": no connection, or too many attempts for now.
const _temporaryAuthErrors = {"network-request-failed", "too-many-requests"};

/// Whether a failed token refresh means the saved sign-in no longer works
/// (the guest account was deleted or disabled, or its token was revoked).
/// Firebase doesn't report all of these with a specific code (on iOS a
/// rejected guest sign-in came back as an internal error), so anything
/// that isn't a temporary error counts. Signing out a guest only costs
/// typing the store code again; staying signed in leaves the app stuck on
/// the splash screen.
bool isRejectedSignIn(String code) => !_temporaryAuthErrors.contains(code);
