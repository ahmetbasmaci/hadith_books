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
  int _lastSavedHadithId = -1;
  HadithBooksEnum? _activeBookEnum;
  bool _positionsListenerAttached = false;

  Future<void> init(HadithBooksEnum hadithBooksEnum, {int? initialHadithId}) async {
    _activeBookEnum = hadithBooksEnum;
    emit(HadithViewLoading());

    _attachPositionsListener(hadithBooksEnum);
    unawaited(_searchCubit.warmUp());
    unawaited(_saveLastReadedHadithBook(hadithBooksEnum));
    unawaited(InjectionManager.instance.readingGoalCubit.setLastOpenedBook(hadithBooksEnum));

    await updateBookEntityToUi(hadithBooksEnum, initialHadithId: initialHadithId);
  }

  /// Returns all hadiths belonging to the given chapterId (used by Cards Mode).
  List<HadithEntity> chapterHadithsOf(HadithBookEntity book, int chapterId) {
    return book.hadiths.where((e) => e.chapterId == chapterId).toList(growable: false);
  }

  void _attachPositionsListener(HadithBooksEnum hadithBooksEnum) {
    if (_positionsListenerAttached) return;
    _positionsListenerAttached = true;

    chapterItemPositionsListener.itemPositions.addListener(() {
      if (isClosed) return;
      final current = state;
      if (current is! HadithViewLoaded) return;
      final visibleItems = chapterItemPositionsListener.itemPositions.value;
      if (visibleItems.isEmpty) return;

      // Sort ascending and pick the top-most meaningfully visible item (fixes C1 unordered Iterable bug!).
      final sorted = visibleItems.where((pos) => pos.itemTrailingEdge > 0.12).toList()
        ..sort((a, b) => a.index.compareTo(b.index));
      final topLocalIndex = sorted.isNotEmpty ? sorted.first.index : visibleItems.first.index;

      final chapterList = chapterHadithsOf(
        current.hadithBookFullModel.hadithBook,
        current.selectedChapterId,
      );
      if (topLocalIndex < 0 || topLocalIndex >= chapterList.length) return;

      final visibleHadith = chapterList[topLocalIndex];
      if (visibleHadith.id != _lastSavedHadithId) {
        _lastSavedHadithId = visibleHadith.id;
        final globalIdx = current.hadithBookFullModel.hadithBook.hadiths
            .indexWhere((h) => h.id == visibleHadith.id);
        _scheduleSaveHadithProgress(
          hadithBooksEnum,
          hadithId: visibleHadith.id,
          chapterId: visibleHadith.chapterId,
          globalIndex: globalIdx >= 0 ? globalIdx : 0,
        );
      }
    });
  }

  /// Called once per page snap from `PageView.builder(onPageChanged: ...)`.
  void onPageChanged(int index, HadithBookEntity hadithBookEntity) {
    if (isClosed) return;
    final current = state;
    if (current is! HadithViewLoaded) return;
    if (index < 0 || index >= hadithBookEntity.hadiths.length) return;

    final bookEnum = _activeBookEnum ??
        HadithBooksEnum.values.firstWhere((x) => x.bookId == hadithBookEntity.id);

    hadithPageTexyEditCtr.text = '${index + 1}';

    final hadith = hadithBookEntity.hadiths[index];
    final nextChapterId = hadith.chapterId;
    final chapterChanged = nextChapterId != current.selectedChapterId;

    if (hadith.id != _lastSavedHadithId || chapterChanged) {
      _lastSavedHadithId = hadith.id;
      _scheduleSaveHadithProgress(
        bookEnum,
        hadithId: hadith.id,
        chapterId: nextChapterId,
        globalIndex: index,
      );
    }

    if (current.pageIndex != index || chapterChanged) {
      emit(current.copyWith(pageIndex: index, selectedChapterId: nextChapterId));
    }
  }

  void _scheduleSaveHadithProgress(
    HadithBooksEnum hadithBooksEnum, {
    required int hadithId,
    required int chapterId,
    required int globalIndex,
  }) {
    _saveDebounceTimer?.cancel();
    _saveDebounceTimer = Timer(const Duration(milliseconds: 300), () async {
      await Future.wait([
        _localStorage.write(AppStorageKeys.lastReadedHadithItemId(hadithBooksEnum), hadithId),
        _localStorage.write(AppStorageKeys.lastReadedHadithItemIndex(hadithBooksEnum), globalIndex),
        _localStorage.write(AppStorageKeys.lastReadedHadithChapterIndex(hadithBooksEnum), chapterId),
      ]);
      unawaited(
        InjectionManager.instance.readingGoalCubit.recordHadithRead(
          hadithBooksEnum.bookId,
          hadithId,
        ),
      );
    });
  }

  void updateHadithPage(int page) {
    if (!hadithPageViewController.hasClients) return;
    hadithPageViewController.jumpToPage(page);
  }

  /// Jumps directly to a hadith number in BOTH Cards Mode and PageView Mode!
  /// Returns `true` if the hadith ID was found (or closest match jumped to).
  bool jumpToHadithNumber(int hadithId) {
    final current = state;
    if (current is! HadithViewLoaded) return false;
    final book = current.hadithBookFullModel.hadithBook;
    if (book.hadiths.isEmpty) return false;

    final bookEnum = _activeBookEnum ??
        HadithBooksEnum.values.firstWhere((x) => x.bookId == book.id);

    var globalIndex = book.hadiths.indexWhere((h) => h.id == hadithId);
    final foundExact = globalIndex >= 0;
    if (!foundExact) {
      globalIndex = book.hadiths.indexWhere((h) => h.id >= hadithId);
      if (globalIndex < 0) globalIndex = book.hadiths.length - 1;
    }

    final targetHadith = book.hadiths[globalIndex];
    final chapterList = chapterHadithsOf(book, targetHadith.chapterId);
    final localIndex = chapterList.indexWhere((h) => h.id == targetHadith.id);
    final safeLocalIndex = localIndex >= 0 ? localIndex : 0;

    _lastSavedHadithId = targetHadith.id;
    hadithPageTexyEditCtr.text = '${globalIndex + 1}';

    emit(
      current.copyWith(
        selectedChapterId: targetHadith.chapterId,
        pageIndex: globalIndex,
      ),
    );
    _scheduleSaveHadithProgress(
      bookEnum,
      hadithId: targetHadith.id,
      chapterId: targetHadith.chapterId,
      globalIndex: globalIndex,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (isClosed) return;
      if (hadithItemScrollController.isAttached) {
        hadithItemScrollController.jumpTo(index: safeLocalIndex);
      }
      if (hadithPageViewController.hasClients) {
        hadithPageViewController.jumpToPage(globalIndex);
      }
    });

    return foundExact;
  }

  void scrollChapterControlerToSavedIndex(HadithBookEntity hadithBookEntity, int selectedChapterId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!chapterItemScrollController.isAttached) return;
      final index = hadithBookEntity.chapters.indexWhere((chapter) => chapter.id == selectedChapterId);
      if (index >= 0) {
        chapterItemScrollController.jumpTo(index: index);
      }
    });
  }

  Future<void> updateSelectedChapter(int chapterId, bool isClickedFromDrawer) async {
    final current = state;
    if (current is! HadithViewLoaded) return;
    final book = current.hadithBookFullModel.hadithBook;
    final bookEnum = _activeBookEnum ??
        HadithBooksEnum.values.firstWhere((x) => x.bookId == book.id);

    final firstGlobalIdx = book.hadiths.indexWhere((x) => x.chapterId == chapterId);
    final safeGlobalIdx = firstGlobalIdx >= 0 ? firstGlobalIdx : 0;
    final firstHadith = book.hadiths.isNotEmpty ? book.hadiths[safeGlobalIdx] : null;

    if (firstHadith != null) {
      _lastSavedHadithId = firstHadith.id;
      hadithPageTexyEditCtr.text = '${safeGlobalIdx + 1}';
      _scheduleSaveHadithProgress(
        bookEnum,
        hadithId: firstHadith.id,
        chapterId: chapterId,
        globalIndex: safeGlobalIdx,
      );
    }

    emit(
      current.copyWith(
        selectedChapterId: chapterId,
        pageIndex: safeGlobalIdx,
      ),
    );

    if (isClickedFromDrawer) {
      NavigatorHelper.pop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (isClosed) return;
        // Cards Mode uses chapter-local index (0 = top of the selected chapter!)
        if (hadithItemScrollController.isAttached) {
          hadithItemScrollController.jumpTo(index: 0);
        }
        // PageView Mode uses global book index
        if (hadithPageViewController.hasClients) {
          hadithPageViewController.jumpToPage(safeGlobalIdx);
        }
      });
    }
  }

  Future<void> updateBookEntityToUi(
    HadithBooksEnum hadithBooksEnum, {
    int? initialHadithId,
  }) async {
    try {
      final hadithBookFullModel = await _hadithHomeCubit.getHadithBookFullModel(hadithBooksEnum);
      if (isClosed) return;

      final book = hadithBookFullModel.hadithBook;
      if (book.hadiths.isEmpty) {
        emit(const HadithViewError('No hadiths found in book'));
        return;
      }

      // Resolve by actual hadith.id (never stale chapter-local index!)
      final targetHadithId = initialHadithId ??
          _localStorage.read<int>(AppStorageKeys.lastReadedHadithItemId(hadithBooksEnum));

      int globalIndex = 0;
      if (targetHadithId != null && targetHadithId > 0) {
        final found = book.hadiths.indexWhere((h) => h.id == targetHadithId);
        if (found >= 0) {
          globalIndex = found;
        }
      }

      final targetHadith = book.hadiths[globalIndex];
      final targetChapterId = targetHadith.chapterId;
      final chapterList = chapterHadithsOf(book, targetChapterId);
      final localIdx = chapterList.indexWhere((h) => h.id == targetHadith.id);
      final safeLocalIdx = localIdx >= 0 ? localIdx : 0;

      _lastSavedHadithId = targetHadith.id;
      hadithPageTexyEditCtr.text = '${globalIndex + 1}';

      emit(
        HadithViewLoaded(
          hadithBookFullModel,
          targetChapterId,
          globalIndex,
        ),
      );

      if (initialHadithId != null && initialHadithId > 0) {
        _scheduleSaveHadithProgress(
          hadithBooksEnum,
          hadithId: targetHadith.id,
          chapterId: targetChapterId,
          globalIndex: globalIndex,
        );
      }

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (isClosed) return;
        if (hadithItemScrollController.isAttached && safeLocalIdx > 0) {
          hadithItemScrollController.jumpTo(index: safeLocalIdx);
        }
        if (hadithPageViewController.hasClients && globalIndex > 0) {
          hadithPageViewController.jumpToPage(globalIndex);
        }
      });
    } catch (e) {
      PrinterHelper.printError('Failed to load book: $e');
      if (!isClosed) emit(HadithViewError(e.toString()));
    }
  }

  Future<void> _saveLastReadedHadithBook(HadithBooksEnum hadithBooksEnum) async {
    await _localStorage.write(AppStorageKeys.lastReadedHadithBook(hadithBooksEnum), hadithBooksEnum.name);
  }

  @override
  Future<void> close() {
    _saveDebounceTimer?.cancel();
    hadithPageViewController.dispose();
    hadithPageTexyEditCtr.dispose();
    return super.close();
  }
}
