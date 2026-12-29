import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enums/hadith_books_enum.dart';
import '../../../../core/packages/local_storage/local_storage.dart';
import '../../../../core/utils/resources/app_storage_keys.dart';

class ReadingGoalState extends Equatable {
  final HadithBooksEnum? lastOpenedBook;
  final int todayReadCount;
  final int dailyTarget;
  final int streakDays;
  final bool completedToday;

  const ReadingGoalState({
    this.lastOpenedBook,
    this.todayReadCount = 0,
    this.dailyTarget = 5,
    this.streakDays = 0,
    this.completedToday = false,
  });

  double get progress => dailyTarget <= 0 ? 0.0 : (todayReadCount / dailyTarget).clamp(0.0, 1.0);

  ReadingGoalState copyWith({
    HadithBooksEnum? lastOpenedBook,
    int? todayReadCount,
    int? dailyTarget,
    int? streakDays,
    bool? completedToday,
  }) {
    return ReadingGoalState(
      lastOpenedBook: lastOpenedBook ?? this.lastOpenedBook,
      todayReadCount: todayReadCount ?? this.todayReadCount,
      dailyTarget: dailyTarget ?? this.dailyTarget,
      streakDays: streakDays ?? this.streakDays,
      completedToday: completedToday ?? this.completedToday,
    );
  }

  @override
  List<Object?> get props => [
        lastOpenedBook,
        todayReadCount,
        dailyTarget,
        streakDays,
        completedToday,
      ];
}

class ReadingGoalCubit extends Cubit<ReadingGoalState> {
  final ILocalStorage _storage;
  final DateTime Function() _now;

  static const List<int> targetOptions = [3, 5, 10, 20];

  ReadingGoalCubit(this._storage, {DateTime Function()? now})
      : _now = now ?? DateTime.now,
        super(const ReadingGoalState());

  String _dateKey(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  void load() {
    final now = _now();
    final todayKey = _dateKey(now);
    final yesterdayKey = _dateKey(now.subtract(const Duration(days: 1)));

    final lastBookName = _storage.read<String>(AppStorageKeys.lastOpenedBookName);
    HadithBooksEnum? lastBook;
    if (lastBookName != null) {
      for (final b in HadithBooksEnum.values) {
        if (b.name == lastBookName) {
          lastBook = b;
          break;
        }
      }
    }

    final target = _storage.read<int>(AppStorageKeys.dailyGoalTarget) ?? 5;
    final savedDate = _storage.read<String>(AppStorageKeys.dailyReadDate);
    final savedKeys = savedDate == todayKey
        ? ((_storage.read<List<dynamic>>(AppStorageKeys.dailyReadKeys) ?? const [])
            .map((e) => e.toString())
            .toList())
        : <String>[];

    final lastCompleted = _storage.read<String>(AppStorageKeys.readingStreakLastCompletedDate);
    int streak = _storage.read<int>(AppStorageKeys.readingStreakCount) ?? 0;
    if (lastCompleted != todayKey && lastCompleted != yesterdayKey) {
      streak = 0;
    }

    emit(
      ReadingGoalState(
        lastOpenedBook: lastBook,
        todayReadCount: savedKeys.length,
        dailyTarget: target,
        streakDays: streak,
        completedToday: lastCompleted == todayKey || savedKeys.length >= target,
      ),
    );
  }

  Future<void> setLastOpenedBook(HadithBooksEnum book) async {
    emit(state.copyWith(lastOpenedBook: book));
    await _storage.write(AppStorageKeys.lastOpenedBookName, book.name);
  }

  Future<void> setDailyTarget(int target) async {
    final completed = state.todayReadCount >= target;
    emit(state.copyWith(dailyTarget: target, completedToday: completed));
    await _storage.write(AppStorageKeys.dailyGoalTarget, target);
  }

  Future<void> recordHadithRead(int bookId, int hadithId) async {
    final now = _now();
    final todayKey = _dateKey(now);
    final yesterdayKey = _dateKey(now.subtract(const Duration(days: 1)));

    final savedDate = _storage.read<String>(AppStorageKeys.dailyReadDate);
    final keys = savedDate == todayKey
        ? ((_storage.read<List<dynamic>>(AppStorageKeys.dailyReadKeys) ?? const [])
            .map((e) => e.toString())
            .toSet())
        : <String>{};

    final key = '${bookId}_$hadithId';
    if (keys.contains(key)) return;
    keys.add(key);

    await _storage.write(AppStorageKeys.dailyReadDate, todayKey);
    await _storage.write(AppStorageKeys.dailyReadKeys, keys.toList());

    final lastCompleted = _storage.read<String>(AppStorageKeys.readingStreakLastCompletedDate);
    int streak = _storage.read<int>(AppStorageKeys.readingStreakCount) ?? 0;
    if (lastCompleted != todayKey && lastCompleted != yesterdayKey) {
      streak = 0;
    }

    bool completedToday = lastCompleted == todayKey;
    if (!completedToday && keys.length >= state.dailyTarget) {
      streak = streak + 1;
      completedToday = true;
      await _storage.write(AppStorageKeys.readingStreakCount, streak);
      await _storage.write(AppStorageKeys.readingStreakLastCompletedDate, todayKey);
    }

    if (isClosed) return;
    emit(
      state.copyWith(
        todayReadCount: keys.length,
        streakDays: streak,
        completedToday: completedToday,
      ),
    );
  }
}
