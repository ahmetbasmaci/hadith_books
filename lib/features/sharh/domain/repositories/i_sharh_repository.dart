import 'package:dartz/dartz.dart';

import '../../../../core/core.dart';
import '../../data/datasources/sharh_data_source.dart';
import '../entities/sharh_entities.dart';

abstract class ISharhRepository {
  Future<Either<Failure, Map<int, DownloadedSharhPackage>>> getDownloadedPackages();
  Future<Either<Failure, HadithSharhResult?>> getHadithSharh(int bookId, int hadithId);
  Future<Either<Failure, DownloadedSharhPackage>> downloadAndInstallSharh(
    SharhBookConfig config, {
    SharhDownloadProgressCallback? onProgress,
  });
  void cancelDownload(int bookId);
  Future<Either<Failure, Unit>> deleteSharh(int bookId);
  Future<Either<Failure, Unit>> deleteAllSharhs();
}
