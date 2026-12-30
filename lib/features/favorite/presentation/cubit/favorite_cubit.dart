import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:hadith_books/core/core.dart';
import '../../../features.dart';

part 'favorite_state.dart';

class FavoriteCubit extends Cubit<FavoriteState> {
  final GlobalKey<AnimatedListState> listKey = GlobalKey();
  final FavoriteGetAllUseCase _favoriteGetAllUseCase;
  final FavoriteSaveSelectedBooksUseCase _favoriteSaveSelectedBooksUseCase;
  final FavoriteGetSavedSelectedBooksUseCase _favoriteGetSavedSelectedBooksUseCase;
  final HadithHomeCubit _hadithHomeCubit;
  final SearchCubit _searchCubit;
  FavoriteCubit(
    this._favoriteGetAllUseCase,
    this._favoriteSaveSelectedBooksUseCase,
    this._favoriteGetSavedSelectedBooksUseCase,
    this._hadithHomeCubit,
    this._searchCubit,
  ) : super(const FavoriteInitState());

  Future<void> updateSavedData() async {
    emit(const FavoriteLoadingState());
    var selectedHadithBookEnums = await getSelectedFavoriteHadithsEnums();
    List<HadithBookEntity> hadithBookEntities = await getHadithBooks(selectedHadithBookEnums);

    if (isClosed) return;

    emit(
      FavoriteLoadedState(
        selectedHadithBookEntitys: hadithBookEntities,
        selectedHadithBookEnums: selectedHadithBookEnums,
      ),
    );
  }

  Future<List<HadithEntity>> getFavoriteHadiths() async {
    List<HadithEntity> hadiths = [];
    var result = await _favoriteGetAllUseCase.call(NoParams());

    result.fold(
      (l) {
        // emit(FavoriteErrorState(message: l.message, selectedHadithEnums: state.selectedHadithEnums));
      },
      (r) {
        if (r.isNotEmpty) hadiths = r;
      },
    );
    return hadiths;
  }

  Future<List<HadithBooksEnum>> getSelectedFavoriteHadithsEnums() async {
    List<HadithBooksEnum> selectedHadithEnums = HadithBooksEnum.values;
    var result = await _favoriteGetSavedSelectedBooksUseCase.call(NoParams());

    result.fold(
      (l) {
        emit(FavoriteErrorState(message: l.message, selectedHadithBookEnums: state.selectedHadithBookEnums));
      },
      (r) {
        if (r.isNotEmpty) selectedHadithEnums = r;
      },
    );
    return selectedHadithEnums;
  }

  Future<void> updateSelectededHadiths(List<HadithBooksEnum> hadithBooksEnums) async {
    var result = await _favoriteSaveSelectedBooksUseCase.call(SaveSelectedBooksParams(hadithBooksEnums));
    result.fold(
      (l) => emit(FavoriteErrorState(message: l.message, selectedHadithBookEnums: state.selectedHadithBookEnums)),
      (r) async {
        List<HadithBookEntity> allHadithBookEntitys = await getHadithBooks(hadithBooksEnums);
        emit(
          FavoriteLoadedState(
            selectedHadithBookEntitys: allHadithBookEntitys,
            selectedHadithBookEnums: hadithBooksEnums,
          ),
        );
      },
    );
  }

  Future<List<HadithBookEntity>> getHadithBooks(List<HadithBooksEnum> hadithBooksEnums) async {
    final allSavedHadiths = await getFavoriteHadiths();
    final allowedBookIds = hadithBooksEnums.map((e) => e.bookId).toSet();
    final selectedHadiths = allSavedHadiths.where((h) => allowedBookIds.contains(h.bookId)).toList();

    if (selectedHadiths.isEmpty) {
      return const [];
    }

    final enrichedMap = await _hadithHomeCubit.getHadithsByKeys(
      [for (final h in selectedHadiths) (h.bookId, h.id)],
    );

    final grouped = <int, List<HadithEntity>>{};
    for (final saved in selectedHadiths) {
      final enriched = enrichedMap['${saved.bookId}_${saved.id}']?.hadith ?? saved;
      grouped.putIfAbsent(saved.bookId, () => <HadithEntity>[]).add(enriched);
    }

    final result = <HadithBookEntity>[];
    for (final bookEnum in hadithBooksEnums) {
      final items = grouped[bookEnum.bookId];
      if (items == null || items.isEmpty) continue;
      final overview = await _hadithHomeCubit.getBookOverview(bookEnum);
      result.add(
        HadithBookEntity(
          id: overview.hadithBook.id,
          metadata: overview.hadithBook.metadata,
          chapters: overview.hadithBook.chapters,
          hadiths: List<HadithEntity>.from(items),
        ),
      );
    }

    return result;
  }

  void removeItemFromList(HadithEntity hadithEntity) {
    if (state is FavoriteLoadedState) {
      final current = state as FavoriteLoadedState;
      final updatedBooks = <HadithBookEntity>[
        for (final hadithBook in current.selectedHadithBookEntitys)
          if (hadithBook.id == hadithEntity.bookId)
            HadithBookEntity(
              id: hadithBook.id,
              metadata: hadithBook.metadata,
              chapters: hadithBook.chapters,
              hadiths: hadithBook.hadiths.where((element) => element.id != hadithEntity.id).toList(),
            )
          else
            hadithBook,
      ];

      if (isClosed) return;
      emit(current.copyWith(selectedHadithBookEntitys: updatedBooks));
    }
  }

  void searchInFavorite() {
    if (state is! FavoriteLoadedState) return;

    _searchCubit.showSearchPageFavorite((state as FavoriteLoadedState).selectedHadithBookEntitys);
  }
}
