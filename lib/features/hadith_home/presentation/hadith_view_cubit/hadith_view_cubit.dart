import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/core/core.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../../../src/injection_manager.dart';
import '../../../features.dart';

part 'hadith_view_state.dart';

class HadithViewCubit extends Cubit<HadithViewState> {
  final ILocalStorage _localStorage;
  final SearchCubit _searchCubit;
  final HadithHomeCubit _hadithHomeCubit;
  HadithViewCubit(this._localStorage, this._searchCubit, this._hadithHomeCubit) : super(HadithViewInitial());

  final ItemScrollController hadithItemScrollController = ItemScrollController();
  final ItemScrollController chapterItemScrollController = ItemScrollController();
  final ItemPositionsListener chapterItemPositionsListener = ItemPositionsListener.create();
  final PageController hadithPageViewController = PageController();
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController hadithPageTexyEditCtr = TextEditingController();

  Timer? _saveDebounceTimer;
  int _lastSavedPageIndex = -1;
  HadithBooksEnum? _activeBookEnum;

  Future<void> init(HadithBooksEnum hadithBooksEnum) async {
    _activeBookEnum = hadithBooksEnum;
    emit(HadithViewLoading());

    _setListeners(hadithBooksEnum);
    unawaited(_searchCubit.warmUp());
    unawaited(_saveLastReadedHadithBook(hadithBooksEnum));
    unawaited(InjectionManager.instance.readingGoalCubit.setLastOpenedBook(hadithBooksEnum));

    await updateBookEntityToUi(hadithBooksEnum);
    _updateHadithScrollCtrToSavedIndex(hadithBooksEnum);
  }

  void _setListeners(HadithBooksEnum hadithBooksEnum) {
    chapterItemPositionsListener.itemPositions.addListener(() {
      final visibleItems = chapterItemPositionsListener.itemPositions.value;
      if (visibleItems.isEmpty) return;
      final firstIndex = visibleItems.first.index;
      if (firstIndex != _lastSavedPageIndex) {
        _lastSavedPageIndex = firstIndex;
        _scheduleSaveScrollInfo(hadithBooksEnum, firstIndex);
      }
    });
  }

  /// Called once per page snap from `PageView.builder(onPageChanged: ...)`.
  void onPageChanged(int index, HadithBookEntity hadithBookEntity) {
    if (isClosed) return;
    final current = state;
    if (current is! HadithViewLoaded) return;

    final bookEnum = _activeBookEnum ??
        HadithBooksEnum.values.firstWhere((x) => x.bookId == hadithBookEntity.id);

    hadithPageTexyEditCtr.text = '${index + 1}';

    final hadith = hadithBookEntity.hadiths[index];
    final nextChapterId = hadith.chapterId;
    final chapterChanged = nextChapterId != current.selectedChapterId;

    if (chapterChanged) {
      unawaited(_saveLastReadedHadithChapter(bookEnum, nextChapterId));
    }

    if (index != _lastSavedPageIndex) {
      _lastSavedPageIndex = index;
      _scheduleSaveScrollInfo(bookEnum, index);
    }

    unawaited(InjectionManager.instance.readingGoalCubit.recordHadithRead(hadith.bookId, hadith.id));

    if (current.pageIndex != index || chapterChanged) {
      emit(current.copyWith(pageIndex: index, selectedChapterId: nextChapterId));
    }
  }

  void _scheduleSaveScrollInfo(HadithBooksEnum hadithBooksEnum, int index) {
    _saveDebounceTimer?.cancel();
    _saveDebounceTimer = Timer(const Duration(milliseconds: 350), () {
      _saveHadithScrollInfo(hadithBooksEnum, index);
    });
  }

  void updateHadithPage(int page) {
    if (!hadithPageViewController.hasClients) return;
    hadithPageViewController.jumpToPage(page);
  }

  void scrollChapterControlerToSavedIndex(HadithBookEntity hadithBookEntity, int selectedChapterId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!chapterItemScrollController.isAttached) return;
      final index = hadithBookEntity.chapters.indexWhere((chapter) => chapter.id == selectedChapterId);
      if (index >= 0) {
        _scrollChapterCtr(index);
      }
    });
  }

  Future<void> updateSelectedChapter(int chapterId, bool isClickedFromDrawer) async {
    if (state is! HadithViewLoaded) return;
    final loaded = state as HadithViewLoaded;
    final hadithBookFullModel = loaded.hadithBookFullModel;
    final hadithBooksEnum =
        HadithBooksEnum.values.firstWhere((x) => x.bookId == hadithBookFullModel.hadithBook.id);

    unawaited(_saveLastReadedHadithChapter(hadithBooksEnum, chapterId));
    emit(loaded.copyWith(selectedChapterId: chapterId));

    if (isClickedFromDrawer) {
      final targetIndex =
          hadithBookFullModel.hadithBook.hadiths.indexWhere((x) => x.chapterId == chapterId);
      if (targetIndex >= 0) {
        _scrollHadithCtr(targetIndex);
        _scheduleSaveScrollInfo(hadithBooksEnum, targetIndex);
      }
      NavigatorHelper.pop();
    }
  }

  void _scrollHadithCtr(int index) {
    if (hadithItemScrollController.isAttached) {
      hadithItemScrollController.jumpTo(index: index);
    }
    if (hadithPageViewController.hasClients) {
      hadithPageViewController.jumpToPage(index);
    }
  }

  void _scrollChapterCtr(int index) {
    chapterItemScrollController.jumpTo(index: index);
  }

  //! Read from local storage
  void _updateHadithScrollCtrToSavedIndex(HadithBooksEnum hadithBooksEnum) {
    final lastReadedHadithItemIndex =
        _localStorage.read<int>(AppStorageKeys.lastReadedHadithItemIndex(hadithBooksEnum)) ?? 0;
    _lastSavedPageIndex = lastReadedHadithItemIndex;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isClosed) return;
      if (state is HadithViewLoaded) {
        final maxIndex = (state as HadithViewLoaded).hadithBookFullModel.hadithBook.hadiths.length - 1;
        if (maxIndex >= 0) {
          final safeIndex = lastReadedHadithItemIndex.clamp(0, maxIndex);
          _scrollHadithCtr(safeIndex);
          hadithPageTexyEditCtr.text = '${safeIndex + 1}';
        }
      }
    });
  }

  Future<void> updateBookEntityToUi(HadithBooksEnum hadithBooksEnum) async {
    final hadithBookFullModel = await _hadithHomeCubit.getHadithBookFullModel(hadithBooksEnum);
    if (isClosed) return;

    final lastReadedChapterId =
        _localStorage.read<int>(AppStorageKeys.lastReadedHadithChapterIndex(hadithBooksEnum)) ??
            hadithBookFullModel.hadithBook.chapters.first.id;
    final lastReadedIndex =
        _localStorage.read<int>(AppStorageKeys.lastReadedHadithItemIndex(hadithBooksEnum)) ?? 0;
    final maxIndex = hadithBookFullModel.hadithBook.hadiths.length - 1;
    final safeIndex = maxIndex >= 0 ? lastReadedIndex.clamp(0, maxIndex) : 0;

    emit(
      HadithViewLoaded(
        hadithBookFullModel,
        lastReadedChapterId,
        safeIndex,
      ),
    );
  }

  //!Save to local storage
  Future<void> _saveHadithScrollInfo(HadithBooksEnum hadithBooksEnum, int index) async {
    await Future.wait([
      _saveLastReadedHadithId(hadithBooksEnum, index),
      _saveHadithScrollCurrentIndex(hadithBooksEnum, index),
    ]);
  }

  Future<void> _saveHadithScrollCurrentIndex(HadithBooksEnum hadithBooksEnum, int index) async {
    await _localStorage.write(AppStorageKeys.lastReadedHadithItemIndex(hadithBooksEnum), index);
  }

  Future<void> _saveLastReadedHadithId(HadithBooksEnum hadithBooksEnum, int index) async {
    if (state is! HadithViewLoaded) return;
    final hadiths = (state as HadithViewLoaded).hadithBookFullModel.hadithBook.hadiths;
    if (index < 0 || index >= hadiths.length) return;
    final hadith = hadiths[index];
    unawaited(InjectionManager.instance.readingGoalCubit.recordHadithRead(hadith.bookId, hadith.id));
    await _localStorage.write(AppStorageKeys.lastReadedHadithItemId(hadithBooksEnum), hadith.id);
  }

  Future<void> _saveLastReadedHadithBook(HadithBooksEnum hadithBooksEnum) async {
    await _localStorage.write(AppStorageKeys.lastReadedHadithBook(hadithBooksEnum), hadithBooksEnum.name);
  }

  Future<void> _saveLastReadedHadithChapter(HadithBooksEnum hadithBooksEnum, int chapterId) async {
    await _localStorage.write(AppStorageKeys.lastReadedHadithChapterIndex(hadithBooksEnum), chapterId);
  }

  @override
  Future<void> close() {
    _saveDebounceTimer?.cancel();
    hadithPageViewController.dispose();
    hadithPageTexyEditCtr.dispose();
    return super.close();
  }
}
