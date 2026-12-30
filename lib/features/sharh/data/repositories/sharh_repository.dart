import 'package:dartz/dartz.dart';

import '../../../../core/core.dart';
import '../../domain/entities/sharh_entities.dart';
import '../../domain/repositories/i_sharh_repository.dart';
import '../datasources/sharh_data_source.dart';

class SharhRepository implements ISharhRepository {
  final ISharhDataSource _dataSource;

  SharhRepository(this._dataSource);

  @override
  Future<Either<Failure, Map<int, DownloadedSharhPackage>>> getDownloadedPackages() async {
    try {
      final result = await _dataSource.getDownloadedPackages();
      return Right(result);
    } catch (e) {
      PrinterHelper.printError(e.toString());
      return Left(SqliteFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, HadithSharhResult?>> getHadithSharh(int bookId, int hadithId) async {
    try {
      final result = await _dataSource.getHadithSharh(bookId, hadithId);
      return Right(result);
    } catch (e) {
      PrinterHelper.printError(e.toString());
      return Left(SqliteFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, DownloadedSharhPackage>> downloadAndInstallSharh(
    SharhBookConfig config, {
    SharhDownloadProgressCallback? onProgress,
  }) async {
    try {
      final pkg = await _dataSource.downloadAndInstallSharh(config, onProgress: onProgress);
      return Right(pkg);
    } catch (e) {
      PrinterHelper.printError(e.toString());
      return Left(SqliteFailure(e.toString()));
    }
  }

  @override
  void cancelDownload(int bookId) => _dataSource.cancelDownload(bookId);

  @override
  Future<Either<Failure, Unit>> deleteSharh(int bookId) async {
    try {
      await _dataSource.deleteSharh(bookId);
      return const Right(unit);
    } catch (e) {
      PrinterHelper.printError(e.toString());
      return Left(SqliteFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteAllSharhs() async {
    try {
      await _dataSource.deleteAllSharhs();
      return const Right(unit);
    } catch (e) {
      PrinterHelper.printError(e.toString());
      return Left(SqliteFailure(e.toString()));
    }
  }
}
