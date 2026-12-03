import 'package:snabit_task/core/errors/exceptions.dart';

Future<T> runCacheOperation<T>(Future<T> Function() operation) async {
  try {
    return await operation();
  } on CacheException {
    rethrow;
  } on Exception {
    throw const CacheException('Unable to read or write local data.');
  }
}
