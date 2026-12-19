import 'package:dartz/dartz.dart';

import '../../../../core/core.dart';
import '../../../features.dart';

abstract class ISearchRepository {
  Future<Either<Failure, Unit>> warmUp();
  Future<Either<Failure, SearchPageResult>> search(SearchParams params);
}
