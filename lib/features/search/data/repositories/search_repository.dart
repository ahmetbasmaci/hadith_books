import 'package:dartz/dartz.dart';

import '../../../../core/core.dart';
import '../../../features.dart';

class SearchRepository implements ISearchRepository {
  final ISearchDataSource _searchDataSource;

  SearchRepository(this._searchDataSource);

  @override
  Future<Either<Failure, Unit>> warmUp() async {
    try {
      await _searchDataSource.warmUp();
      return const Right(unit);
    } catch (e) {
      PrinterHelper.printError(e.toString());
      return Left(SearchFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, SearchPageResult>> search(SearchParams params) async {
    try {
      final result = await _searchDataSource.search(params);
      return Right(result);
    } catch (e) {
      PrinterHelper.printError(e.toString());
      return Left(SearchFailure(e.toString()));
    }
  }
}
