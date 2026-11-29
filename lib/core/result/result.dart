import 'package:fpdart/fpdart.dart';
import 'package:habitchi/core/errors/failure.dart';

/// Shared functional result used by repositories and their callers.
typedef Result<T> = Either<Failure, T>;
