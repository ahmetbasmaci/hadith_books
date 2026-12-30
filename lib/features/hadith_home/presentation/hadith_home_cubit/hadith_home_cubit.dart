import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/core.dart';
import '../../../../src/injection_manager.dart';
import '../../../features.dart';
part 'hadith_home_state.dart';

class HadithHomeCubit extends Cubit<HadithHomeState> {
  final GetAllHadithBookUseCase _getAllHadithBookUseCase;
  final GetHadithBookUseCase _getHadithBookUseCase;
  final GetAllAuthersUseCase _getAllAuthersUseCase;
  final GetLastReadedHadithId _getLastReadedHadithId;
  final GetAutherByIdUseCase _getAutherByIdUseCase;
  final SearchCubit _searchCubit;
  final HadithSearchFilterCubit _hadithSearchFilterCubit;
  final IHadithBookDataSource _bookDataSource;

  final ScrollController scrollController = ScrollController();

  HadithHomeCubit(
    this._getAllHadithBookUseCase,
    this._getHadithBookUseCase,
    this._getAllAuthersUseCase,
    this._getLastReadedHadithId,
    this._searchCubit,
    this._getAutherByIdUseCase,
    this._hadithSearchFilterCubit,
    this._bookDataSource,
  ) : super(HadithHomeInitial());

  Future<void> init() async {
    // Non-blocking warm-up so home screen opens immediately
    unawaited(_searchCubit.warmUp());
    unawaited(InjectionManager.instance.gharibHadithService.ensureLoaded());
    await _initAllAuthers();
  }

  //! Hadiths Books
  Future<HadithBookEntity> getHadithBook(HadithBooksEnum hadithBookEnum) async {
    final params = GetHadithUseCaseParams(hadithBookEnum);
    final result = await _getHadithBookUseCase(params);
    return result.fold(
      (failure) => throw Exception(failure.message),
      (book) => book,
    );
  }

  Future<List<HadithBookEntity>> getHadithBooks(List<HadithBooksEnum> hadithBookEnums) async {
    final results = <HadithBookEntity>[];
    for (final bookEnum in hadithBookEnums) {
      results.add(await getHadithBook(bookEnum));
    }
    return results;
  }

  Future<void> getAllHadithBooksIfNeeded() async {
    final result = await _getAllHadithBookUseCase(NoParams());
    result.fold((l) => [], (r) => r);
  }

  //! Lightweight SQLite queries (no full-book load)
  Future<HadithBookFullModel> getBookOverview(HadithBooksEnum hadithBooksEnum) {
    return _bookDataSource.getBookOverview(hadithBooksEnum);
  }

  Future<HadithEntity?> getSingleHadith(int bookId, int hadithId) {
    return _bookDataSource.getSingleHadith(bookId, hadithId);
  }

  Future<Map<String, ({HadithBookEntity bookShell, HadithEntity hadith})>> getHadithsByKeys(
    List<(int bookId, int hadithId)> keys,
  ) {
    return _bookDataSource.getHadithsByKeys(keys);
  }

  //! Auther
  Future<void> _initAllAuthers() async {
    final result = await _getAllAuthersUseCase(NoParams());
    result.fold(
      (l) => [],
      (r) => r,
    );
  }

  Future<Auther> getAutherById(int autherId) async {
    final result = await _getAutherByIdUseCase(GetAutherByIdUseCaseParams(autherId));
    return result.fold(
      (l) => Auther.empty(),
      (r) => r,
    );
  }

  //! HadithBookFullModel
  Future<HadithBookFullModel> getHadithBookFullModel(HadithBooksEnum hadithBooksEnum) async {
    final results = await Future.wait([
      getHadithBook(hadithBooksEnum),
      _initAllAuthers(),
    ]);
    final hadithBook = results[0] as HadithBookEntity;
    final auther = await getAutherById(hadithBook.metadata.autherId);
    return HadithBookFullModel(
      auther: auther,
      hadithBook: hadithBook,
    );
  }

  //! Search (opens immediately across ALL available books dynamically)
  Future<void> searchBtnPressed() async {
    final allBooks = HadithBooksEnum.values.toList(growable: false);
    unawaited(_hadithSearchFilterCubit.updateAndSaveSelectededHadiths(allBooks));
    await searchInHoleBooks(allBooks);
  }

  Future<void> searchInHoleBooks(List<HadithBooksEnum> selectedHadithBookEnums) async {
    await _searchCubit.showSearchPageByBookEnums(selectedHadithBookEnums);
  }

  //! Read from storage (returns 0 if never opened)
  int getLastReadedHadithId(HadithBooksEnum hadithBooksEnum) {
    final result = _getLastReadedHadithId(GetHadithUseCaseParams(hadithBooksEnum));
    return result.fold(
      (l) => 0,
      (r) => r,
    );
  }

  @override
  Future<void> close() {
    scrollController.dispose();
    return super.close();
  }
}
