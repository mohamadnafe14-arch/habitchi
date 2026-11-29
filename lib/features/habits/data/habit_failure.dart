import 'package:habitchi/core/errors/failure.dart';

/// A habit id did not match any stored record.
class HabitNotFoundFailure extends Failure {
  const HabitNotFoundFailure(this.id)
    : super('This habit no longer exists.', cause: id);

  final String id;
}
