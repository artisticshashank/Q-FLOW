import 'package:fpdart/fpdart.dart';
import 'package:q_flow/core/failure.dart';


typedef FutureEither<T> = Future<Either<Failure, T>>;

typedef FutureVoid = FutureEither<void>;
