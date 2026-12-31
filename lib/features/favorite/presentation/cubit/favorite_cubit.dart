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
  final FavoriteButtonAddItemUseCase _addItemUseCase;
  final FavoriteButtonRemoveItemUseCase _removeItemUseCase;

  /// Instant O(1) in-memory favorite lookup (`'${bookId}_$hadithId'`) shared across all cards.
  final ValueNotifier<Set<String>> favoriteKeysNotifier = ValueNotifier<Set<String>>(const {});

  bool _hasLoadedKeys = false;
  bool _hasLoadedFullList = false;
  bool _isDirty = true;

  FavoriteCubit(
    this._favoriteGetAllUseCase,
    this._favoriteSaveSelectedBooksUseCase,
    this._favoriteGetSavedSelectedBooksUseCase,
    this._hadithHomeCubit,
    this._searchCubit,
    this._addItemUseCase,
    this._removeItemUseCase,
  ) : super(const FavoriteInitState());

  static String keyOf(int bookId, int hadithId) => '${bookId}_$hadithId';

  bool isFavorite(int bookId, int hadithId) =>
      favoriteKeysNotifier.value.contains(keyOf(bookId, hadithId));

  /// Lightweight startup warm-up so every FavoriteButton renders instantaneously without SQLite flicker.
  Future<void> loadFavoriteKeys() async {
    if (_hasLoadedKeys) return;
    final allSaved = await getFavoriteHadiths();
    if (isClosed) return;
    favoriteKeysNotifier.value = {for (final h in allSaved) keyOf(h.bookId, h.id)};
    _hasLoadedKeys = true;
  }

  /// Called once by FavoriteBodyWithLoading.initState (never inside build()).
  Future<void> ensureLoaded() async {
    if (!_hasLoadedFullList || _isDirty) {
      await updateSavedData(silent: _hasLoadedFullList);
    }
  }

  /// Silently refreshes the Favorites tab when switching back to it after toggling a heart elsewhere.
  Future<void> refreshIfDirty() async {
    if (_isDirty && _hasLoadedFullList) {
      await updateSavedData(silent: true);
    }
  }

  /// Optimistic O(1) toggle: updates heart icon immediately, persists to SQLite, reverts on failure.
  Future<bool> toggleFavorite(HadithEntity item) async {
    final key = keyOf(item.bookId, item.id);
    final wasFav = favoriteKeysNotifier.value.contains(key);
    final nextSet = Set<String>.from(favoriteKeysNotifier.value);

    if (wasFav) {
      nextSet.remove(key);
    } else {
      nextSet.add(key);
    }
    favoriteKeysNotifier.value = nextSet;
    _hasLoadedKeys = true;
    _isDirty = true;

    final result = wasFav
        ? await _removeItemUseCase(FavoriteParams(item: item))
        : await _addItemUseCase(FavoriteParams(item: item));

    if (isClosed) return !wasFav;

    return result.fold(
      (failure) {
        // Revert optimistic update on persistence failure
        final reverted = Set<String>.from(favoriteKeysNotifier.value);
        if (wasFav) {
          reverted.add(key);
        } else {
          reverted.remove(key);
        }
        favoriteKeysNotifier.value = reverted;
        ToatsHelper.error(failure.message);
        return wasFav;
      },
      (_) {
        if (wasFav && state is FavoriteLoadedState) {
          removeItemFromList(item);
        }
        return !wasFav;
      },
    );
  }

  Future<void> updateSavedData({bool silent = false}) async {
    if (!silent) {
      emit(const FavoriteLoadingState());
    }
    final selectedHadithBookEnums = await getSelectedFavoriteHadithsEnums();
    final hadithBookEntities = await getHadithBooks(selectedHadithBookEnums);

    if (isClosed) return;

    _hasLoadedFullList = true;
    _isDirty = false;
    emit(
      FavoriteLoadedState(
        selectedHadithBookEntitys: hadithBookEntities,
        selectedHadithBookEnums: selectedHadithBookEnums,
      ),
    );
  }

  Future<List<HadithEntity>> getFavoriteHadiths() async {
    List<HadithEntity> hadiths = [];
    final result = await _favoriteGetAllUseCase.call(NoParams());

    result.fold(
      (l) {},
      (r) {
        if (r.isNotEmpty) hadiths = r;
      },
    );
    return hadiths;
  }

  Future<List<HadithBooksEnum>> getSelectedFavoriteHadithsEnums() async {
    List<HadithBooksEnum> selectedHadithEnums = HadithBooksEnum.values;
    final result = await _favoriteGetSavedSelectedBooksUseCase.call(NoParams());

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
    final result = await _favoriteSaveSelectedBooksUseCase.call(SaveSelectedBooksParams(hadithBooksEnums));
    result.fold(
      (l) => emit(FavoriteErrorState(message: l.message, selectedHadithBookEnums: state.selectedHadithBookEnums)),
      (r) async {
        final allHadithBookEntitys = await getHadithBooks(hadithBooksEnums);
        if (isClosed) return;
        _hasLoadedFullList = true;
        _isDirty = false;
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
    favoriteKeysNotifier.value = {for (final h in allSavedHadiths) keyOf(h.bookId, h.id)};
    _hasLoadedKeys = true;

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
      ].where((b) => b.hadiths.isNotEmpty).toList();

      if (isClosed) return;
      emit(current.copyWith(selectedHadithBookEntitys: updatedBooks));
    }
  }

  void searchInFavorite() {
    if (state is! FavoriteLoadedState) return;

    _searchCubit.showSearchPageFavorite((state as FavoriteLoadedState).selectedHadithBookEntitys);
  }

  @override
  Future<void> close() {
    favoriteKeysNotifier.dispose();
    return super.close();
  }
}
