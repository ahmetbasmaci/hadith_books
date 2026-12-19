import 'package:dartz/dartz.dart';

import '../../../../core/core.dart';
import '../../../features.dart';

class SearchUseCase implements IUseCaseAsync<SearchPageResult, SearchParams> {
  final ISearchRepository _searchRepository;

  SearchUseCase(this._searchRepository);

  @override
  Future<Either<Failure, SearchPageResult>> call(SearchParams params) async {
    return _searchRepository.search(params);
  }
}
