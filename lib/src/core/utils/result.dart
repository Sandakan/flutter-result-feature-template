/// A sealed class representing the result of an operation that can either
/// succeed with a value of type [T] or fail with an exception of type [E].
///
/// By using a sealed class, Dart's pattern matching can enforce that both
/// [Success] and [Failure] cases are handled by the caller, eliminating
/// unhandled runtime exceptions.
sealed class Result<T, E extends Exception> {
  const Result();
}

/// Represents a successful operation containing the returned [data] of type [T].
class Success<T, E extends Exception> extends Result<T, E> {
  final T data;
  const Success(this.data);
}

/// Represents a failed operation containing the associated [exception] of type [E].
class Failure<T, E extends Exception> extends Result<T, E> {
  final E exception;
  const Failure(this.exception);
}
