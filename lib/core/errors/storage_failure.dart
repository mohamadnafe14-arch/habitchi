import 'package:habitchi/core/errors/failure.dart';

/// A local persistence operation failed.
class StorageFailure extends Failure {
  const StorageFailure(super.message, {this.operation, super.cause});

  final String? operation;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is StorageFailure &&
            other.message == message &&
            other.operation == operation);
  }

  @override
  int get hashCode => Object.hash(runtimeType, message, operation);
}
