import 'package:habitchi/core/errors/failure.dart';

/// An unanticipated error caught at an application boundary.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message, {super.cause});
}
