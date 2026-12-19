import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../config/local/l10n.dart';
import '../../../../core/core.dart';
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

  final ScrollController scrollController = ScrollController();

  HadithHomeCubit(
    this._getAllHadithBookUseCase,
    this._getHadithBookUseCase,
    this._getAllAuthersUseCase,
    this._getLastReadedHadithId,
    this._searchCubit,
    this._getAutherByIdUseCase,
    this._hadithSearchFilterCubit,
  ) : super(HadithHomeInitial());

  Future<void> init() async {
    await Future.wait([
      _initAllAuthers(),
      _searchCubit.warmUp(),
    ]);
  }

  //! Hadiths Books
  Future<HadithBookEntity> getHadithBook(HadithBooksEnum hadithBookEnum) async {
    final params = GetHadithUseCaseParams(hadithBookEnum);
    final result = await _getHadithBookUseCase(params);
    late final HadithBookEntity hadithBook;
    return result.fold(
      (l) => hadithBook,
      (r) => hadithBook = r,
    );
  }

  Future<List<HadithBookEntity>> getHadithBooks(List<HadithBooksEnum> hadithBookEnums) async {
    List<HadithBookEntity> allHadithBookEntitys = [];

    await Future.wait(
      hadithBookEnums.map(
        (e) async {
          final result = await getHadithBook(e);
          allHadithBookEntitys.add(result);
        },
      ),
    );
    return allHadithBookEntitys;
  }

  Future<void> getAllHadithBooksIfNeeded() async {
    final result = await _getAllHadithBookUseCase(NoParams());
    result.fold((l) => [], (r) => r);
  }

  //!Auther
  Future<void> _initAllAuthers() async {
    var result = await _getAllAuthersUseCase(NoParams());

    result.fold(
      (l) => [],
      (r) => r,
    );
  }

  Future<Auther> getAutherById(int autherId) async {
    var result = await _getAutherByIdUseCase(GetAutherByIdUseCaseParams(autherId));

    return result.fold(
      (l) => Auther.empty(),
      (r) => r,
    );
  }

  //! HadithBookFullModel
  Future<HadithBookFullModel> getHadithBookFullModel(HadithBooksEnum hadithBooksEnum) async {
    final hadithBook = await getHadithBook(hadithBooksEnum);
    final auther = await getAutherById(hadithBook.metadata.autherId);
    return HadithBookFullModel(
      auther: auther,
      hadithBook: hadithBook,
    );
  }

  //! Search
  Future<void> searchBtnPressed() async {
    _hadithSearchFilterCubit.getSavedSelectedHadithsInSearchList();

    final bottomSheet = MultiSelectibleHadithEnumBottomSheet(
      context: AppConstants.context,
      title: AppStrings.of(AppConstants.context).selectBooksToSearchIn,
      selectedItems: _hadithSearchFilterCubit.state.selectedHadithsInSearch,
    );

    final result = await bottomSheet.show();
    final isConfermSelected = result.$1;

    if (!isConfermSelected) return;

    final selectedItems = result.$2;
    await _hadithSearchFilterCubit.updateAndSaveSelectededHadiths(selectedItems);

    await searchInHoleBooks(selectedItems);
  }

  Future<void> searchInHoleBooks(List<HadithBooksEnum> selectedHadithBookEnums) async {
    final selectedBooks = await getHadithBooks(selectedHadithBookEnums);
    await _searchCubit.showSearchPageMultibleBooks(selectedBooks);
  }

  //! Read from storage
  int getLastReadedHadithId(HadithBooksEnum hadithBooksEnum) {
    var result = _getLastReadedHadithId(GetHadithUseCaseParams(hadithBooksEnum));
    return result.fold(
      (l) => 1,
      (r) => r,
    );
  }

  @override
  Future<void> close() {
    scrollController.dispose();
    return super.close();
  }
}
