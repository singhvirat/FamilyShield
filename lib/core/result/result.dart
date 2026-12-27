/// Immutable typed result wrapper returned by repositories and services.
sealed class Result<T> {
  const new();
}

/// Successful outcome wrapping [value].
final class Ok<T> extends Result<T> {
  const new(this.value);
  final T value;
}

/// Failed outcome wrapping a typed [failure].
final class Err<T> extends Result<T> {
  const new(this.failure);
  final Failure failure;
}

/// Typed application failures — never exposes raw stack traces to users.
sealed class Failure {
  const new(this.messageKey);
  final String messageKey;
}

final class NetworkFailure extends Failure {
  const new() : super('network');
}

final class TimeoutFailure extends Failure {
  const new() : super('timeout');
}

final class UnauthorizedFailure extends Failure {
  const new() : super('unauthorized');
}

final class ValidationFailure extends Failure {
  const new([super.messageKey = 'validation']);
}

final class RateLimitedFailure extends Failure {
  const new() : super('rate_limited');
}

final class ServerFailure extends Failure {
  const new() : super('server');
}

final class UnknownFailure extends Failure {
  const new() : super('unknown');
}
