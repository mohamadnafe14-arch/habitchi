import 'package:habitchi/core/errors/failure.dart';

/// Stored or supplied data failed an application invariant.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.cause});
}
