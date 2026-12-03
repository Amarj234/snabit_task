import 'package:snabit_task/core/errors/failures.dart';

sealed class Result<T> {
  const Result();

  R fold<R>({
    required R Function(T value) onSuccess,
    required R Function(Failure failure) onFailure,
  }) => switch (this) {
    Success(:final value) => onSuccess(value),
    ResultError(:final failure) => onFailure(failure),
  };

  bool get isSuccess => this is Success<T>;
  bool get isError => this is ResultError<T>;

  T? get valueOrNull => switch (this) {
    Success(:final value) => value,
    _ => null,
  };

  Failure? get failureOrNull => switch (this) {
    ResultError(:final failure) => failure,
    _ => null,
  };
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;

  @override
  String toString() => 'Success($value)';
}

final class ResultError<T> extends Result<T> {
  const ResultError(this.failure);

  final Failure failure;

  @override
  String toString() => 'ResultError($failure)';
}
