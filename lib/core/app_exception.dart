/// One error type for the whole app.
///
/// Services catch low-level errors (FirebaseException, SocketException...)
/// and convert them into an AppException holding a translation key. The UI
/// then only needs to show context.tr(error.messageKey). This keeps raw
/// technical errors (which can leak internal details) away from the user.
class AppException implements Exception {
  final String messageKey;
  const AppException(this.messageKey);

  @override
  String toString() => 'AppException($messageKey)';
}
