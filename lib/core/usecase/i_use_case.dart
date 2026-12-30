import 'package:dartz/dartz.dart';

import '../errors/failures.dart';

abstract class IUseCaseAsync<TResult, Params> {
  Future<Either<Failure, TResult>> call(Params params);
}

abstract class IUseCase<TResult, Params> {
  Either<Failure, TResult> call(Params params);
}
