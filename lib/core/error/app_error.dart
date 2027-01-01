class AppError implements Exception {
  static const String offlineCode = 'offline';
  static const String timeoutCode = 'timeout';

  final String message;
  final String? code;
  final bool requiresAuthentication;

  const AppError(
    this.message, {
    this.code,
    this.requiresAuthentication = false,
  });

  @override
  String toString() => message;
}
