// Re-export dartz Either as our Result type for consistency with the structure doc.
// Usage: Future<Result<T>> where Result<T> = Either<Failure, T>
export 'package:dartz/dartz.dart' show Either, Right, Left, Unit, right, left, unit;