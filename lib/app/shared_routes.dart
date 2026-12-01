/// Shared route names across both AVENOR Field and AVENOR Admin.
abstract final class SharedRoutes {
  static const splash = '/splash';
  static const signIn = '/sign-in';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const acceptInvitation = '/accept-invitation';
  static const organizations = '/organizations';
  static const wrongApp = '/wrong-app';
  static const forbidden = '/forbidden';
  static const profile = '/profile';
  static const verifyDocument = '/verify/:qrToken';
  static const verifyDocumentLookup = '/verify';
}
