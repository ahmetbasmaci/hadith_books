import 'package:flutter_test/flutter_test.dart';
import 'package:hadith_books/core/enums/hadith_books_enum.dart';
import 'package:hadith_books/core/packages/local_storage/local_storage.dart';
import 'package:hadith_books/features/reading_goal/presentation/cubit/reading_goal_cubit.dart';

class _InMemoryStorage implements ILocalStorage {
  final Map<String, dynamic> _data = {};

  @override
  bool hasData(String key) => _data.containsKey(key);

  @override
  T? read<T>(String key) => _data[key] as T?;

  @override
  Future<void> write(String key, dynamic value) async => _data[key] = value;
}

void main() {
  test('deduplicates same hadith within day and increments streak once goal is met', () async {
    final storage = _InMemoryStorage();
    DateTime fakeNow = DateTime(2026, 12, 29, 10, 0);
    final cubit = ReadingGoalCubit(storage, now: () => fakeNow);

    cubit.load();
    await cubit.setDailyTarget(3);
    await cubit.setLastOpenedBook(HadithBooksEnum.bukhari);

    expect(cubit.state.lastOpenedBook, HadithBooksEnum.bukhari);
    expect(cubit.state.todayReadCount, 0);

    await cubit.recordHadithRead(1, 1);
    await cubit.recordHadithRead(1, 1); // duplicate ignored
    expect(cubit.state.todayReadCount, 1);
    expect(cubit.state.streakDays, 0);

    await cubit.recordHadithRead(1, 2);
    await cubit.recordHadithRead(1, 3);
    expect(cubit.state.todayReadCount, 3);
    expect(cubit.state.completedToday, isTrue);
    expect(cubit.state.streakDays, 1);

    // Next hadith same day does not double-increment streak
    await cubit.recordHadithRead(1, 4);
    expect(cubit.state.todayReadCount, 4);
    expect(cubit.state.streakDays, 1);

    // Next day preserves streak and continues to 2 upon reaching target
    fakeNow = DateTime(2026, 12, 30, 10, 0);
    cubit.load();
    expect(cubit.state.todayReadCount, 0);
    expect(cubit.state.streakDays, 1);

    await cubit.recordHadithRead(2, 1);
    await cubit.recordHadithRead(2, 2);
    await cubit.recordHadithRead(2, 3);
    expect(cubit.state.streakDays, 2);

    await cubit.close();
  });
}
