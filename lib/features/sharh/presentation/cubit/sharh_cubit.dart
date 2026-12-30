import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/sharh_config.dart';
import '../../domain/entities/sharh_entities.dart';
import '../../domain/repositories/i_sharh_repository.dart';

part 'sharh_state.dart';

class SharhCubit extends Cubit<SharhState> {
  final ISharhRepository _repository;
  final Map<String, HadithSharhResult?> _entryCache = {};

  SharhCubit(this._repository) : super(const SharhState());

  String _cacheKey(int bookId, int hadithId) => '${bookId}_$hadithId';

  HadithSharhResult? getCachedHadithSharh(int bookId, int hadithId) {
    return _entryCache[_cacheKey(bookId, hadithId)];
  }

  Future<void> loadDownloadedPackages() async {
    emit(state.copyWith(isLoading: true, clearError: true));
    final result = await _repository.getDownloadedPackages();
    if (isClosed) return;

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.message)),
      (packages) => emit(state.copyWith(isLoading: false, downloadedPackages: packages)),
    );
  }

  Future<HadithSharhResult?> getHadithSharh(int bookId, int hadithId) async {
    final key = _cacheKey(bookId, hadithId);
    if (_entryCache.containsKey(key)) {
      return _entryCache[key];
    }

    final result = await _repository.getHadithSharh(bookId, hadithId);
    return result.fold((_) => null, (value) {
      if (_entryCache.length > 400) {
        _entryCache.clear();
      }
      _entryCache[key] = value;
      return value;
    });
  }

  void _invalidateBookCache(int bookId) {
    final prefix = '${bookId}_';
    _entryCache.removeWhere((key, _) => key.startsWith(prefix));
  }

  Future<bool> downloadSharh(SharhBookConfig config) async {
    if (state.isDownloading(config.bookId)) return false;

    final updatedActive = Map<int, SharhDownloadStatus>.from(state.activeDownloads)
      ..[config.bookId] = const SharhDownloadStatus(progress: 0.0);
    emit(state.copyWith(activeDownloads: updatedActive, clearError: true));

    DateTime lastEmit = DateTime.fromMillisecondsSinceEpoch(0);

    final result = await _repository.downloadAndInstallSharh(
      config,
      onProgress: (progress, isIndexing) {
        if (isClosed) return;
        final now = DateTime.now();
        if (!isIndexing && progress < 0.99 && now.difference(lastEmit).inMilliseconds < 120) {
          return;
        }
        lastEmit = now;
        final nextActive = Map<int, SharhDownloadStatus>.from(state.activeDownloads)
          ..[config.bookId] = SharhDownloadStatus(progress: progress, isIndexing: isIndexing);
        emit(state.copyWith(activeDownloads: nextActive));
      },
    );

    if (isClosed) return false;

    final cleanedActive = Map<int, SharhDownloadStatus>.from(state.activeDownloads)..remove(config.bookId);

    return result.fold(
      (failure) {
        emit(state.copyWith(activeDownloads: cleanedActive, errorMessage: failure.message));
        return false;
      },
      (pkg) {
        _invalidateBookCache(config.bookId);
        final nextDownloaded = Map<int, DownloadedSharhPackage>.from(state.downloadedPackages)
          ..[config.bookId] = pkg;
        emit(state.copyWith(activeDownloads: cleanedActive, downloadedPackages: nextDownloaded));
        return true;
      },
    );
  }

  void cancelDownload(int bookId) {
    _repository.cancelDownload(bookId);
    final cleanedActive = Map<int, SharhDownloadStatus>.from(state.activeDownloads)..remove(bookId);
    emit(state.copyWith(activeDownloads: cleanedActive, clearError: true));
  }

  Future<bool> deleteSharh(int bookId) async {
    if (state.isDeleting(bookId) || state.isDownloading(bookId)) return false;

    final nextDeleting = Set<int>.from(state.deletingBookIds)..add(bookId);
    emit(state.copyWith(deletingBookIds: nextDeleting, clearError: true));

    final result = await _repository.deleteSharh(bookId);
    if (isClosed) return false;

    final cleanedDeleting = Set<int>.from(state.deletingBookIds)..remove(bookId);

    return result.fold(
      (failure) {
        emit(state.copyWith(deletingBookIds: cleanedDeleting, errorMessage: failure.message));
        return false;
      },
      (_) {
        _invalidateBookCache(bookId);
        final nextDownloaded = Map<int, DownloadedSharhPackage>.from(state.downloadedPackages)..remove(bookId);
        emit(state.copyWith(deletingBookIds: cleanedDeleting, downloadedPackages: nextDownloaded));
        return true;
      },
    );
  }

  Future<bool> deleteAllSharhs() async {
    if (state.activeDownloads.isNotEmpty) return false;

    emit(state.copyWith(isLoading: true, clearError: true));
    final result = await _repository.deleteAllSharhs();
    if (isClosed) return false;

    return result.fold(
      (failure) {
        emit(state.copyWith(isLoading: false, errorMessage: failure.message));
        return false;
      },
      (_) {
        _entryCache.clear();
        emit(state.copyWith(isLoading: false, downloadedPackages: const {}));
        return true;
      },
    );
  }
}
