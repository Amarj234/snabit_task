abstract class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class CacheException extends AppException {
  const CacheException(super.message);
}
