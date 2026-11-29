/// Base type for expected, user-facing application failures.
abstract class Failure {
  const Failure(this.message, {this.cause});

  final String message;

  /// Original error, retained for diagnostics but never shown directly.
  final Object? cause;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Failure &&
            other.message == message);
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  @override
  String toString() => '$runtimeType($message)';
}
