import 'package:dartz/dartz.dart';

import '../../../../core/core.dart';
import '../../../features.dart';

class WarmUpSearchUseCase implements IUseCaseAsync<Unit, NoParams> {
  final ISearchRepository _searchRepository;

  WarmUpSearchUseCase(this._searchRepository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    return _searchRepository.warmUp();
  }
}
