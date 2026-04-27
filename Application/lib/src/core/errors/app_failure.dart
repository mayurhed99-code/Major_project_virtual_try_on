class AppFailure implements Exception {
  const AppFailure({
    required this.message,
    this.code = 'unknown',
    this.isRetryable = false,
  });

  final String message;
  final String code;
  final bool isRetryable;

  @override
  String toString() => message;
}
