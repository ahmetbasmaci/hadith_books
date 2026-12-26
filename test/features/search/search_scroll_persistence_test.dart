import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadith_books/core/core.dart';
import 'package:hadith_books/features/features.dart';

class _FakeSearchRepository implements ISearchRepository {
  int searchCalls = 0;

  @override
  Future<Either<Failure, SearchPageResult>> search(SearchParams params) async {
    searchCalls++;
    final items = List.generate(
      params.limit,
      (i) => SearchHadithInfoModel(
        bookId: HadithBooksEnum.bukhari.bookId,
        chapterId: 1,
        hadithId: params.offset + i + 1,
        bookName: 'bukhari',
      ),
    );
    return Right(
      SearchPageResult(
        items: items,
        totalCount: 100,
        bookResultCounts: {
          HadithBooksEnum.bukhari.bookId: 60,
          HadithBooksEnum.muslim.bookId: 40,
        },
        highlightTerms: [params.sentence.trim()],
        hasMore: params.offset + items.length < 100,
      ),
    );
  }

  @override
  Future<Either<Failure, Unit>> warmUp() async => const Right(unit);
}

void main() {
  late _FakeSearchRepository fakeRepo;
  late SearchCubit cubit;

  setUp(() {
    fakeRepo = _FakeSearchRepository();
    cubit = SearchCubit(SearchUseCase(fakeRepo), WarmUpSearchUseCase(fakeRepo));
  });

  tearDown(() async {
    await cubit.close();
  });

  test('preserves loaded items and scroll offset when same search is checked again', () async {
    await cubit.search(
      hadithBookEnums: [HadithBooksEnum.bukhari, HadithBooksEnum.muslim],
      query: 'الصبر',
      langCode: 'ar',
    );
    await cubit.loadMore();
    cubit.saveScrollOffset(1450.5);

    expect(fakeRepo.searchCalls, 2);
    expect((cubit.state as SearchLoadedState).items.length, 40);

    // Different List instance with identical elements should still match
    final matches = cubit.hasLoadedSearchFor(
      hadithBookEnums: [HadithBooksEnum.bukhari, HadithBooksEnum.muslim],
      query: 'الصبر',
      langCode: 'ar',
    );
    expect(matches, isTrue);

    // Calling search again with identical params must NOT reload or reset scroll offset
    await cubit.search(
      hadithBookEnums: [HadithBooksEnum.bukhari, HadithBooksEnum.muslim],
      query: 'الصبر',
      langCode: 'ar',
    );
    expect(fakeRepo.searchCalls, 2);
    expect(cubit.savedScrollOffset, 1450.5);
    expect((cubit.state as SearchLoadedState).items.length, 40);
  });

  test('distinguishes trailing-space locked query and resets scroll offset', () async {
    await cubit.search(
      hadithBookEnums: [HadithBooksEnum.bukhari],
      query: 'الهم',
      langCode: 'ar',
    );
    cubit.saveScrollOffset(820.0);

    expect(
      cubit.hasLoadedSearchFor(
        hadithBookEnums: [HadithBooksEnum.bukhari],
        query: 'الهم ',
        langCode: 'ar',
      ),
      isFalse,
    );

    await cubit.search(
      hadithBookEnums: [HadithBooksEnum.bukhari],
      query: 'الهم ',
      langCode: 'ar',
    );
    expect(fakeRepo.searchCalls, 2);
    expect(cubit.savedScrollOffset, 0.0);
  });

  test('resets scroll offset when applying book filter or clearing search', () async {
    await cubit.search(
      hadithBookEnums: [HadithBooksEnum.bukhari, HadithBooksEnum.muslim],
      query: 'الرحمة',
      langCode: 'ar',
    );
    cubit.saveScrollOffset(950.0);

    await cubit.applyBookFilter({HadithBooksEnum.bukhari.bookId});
    expect(cubit.savedScrollOffset, 0.0);

    cubit.saveScrollOffset(400.0);
    cubit.clearSearch();
    expect(cubit.savedScrollOffset, 0.0);
  });
}
