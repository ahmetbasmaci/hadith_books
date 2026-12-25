import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:hadith_books/core/core.dart';

part 'hadith_search_filter_state.dart';

class HadithSearchFilterCubit extends Cubit<HadithSearchFilterState> {
  final ILocalStorage _localStorage;
  HadithSearchFilterCubit(this._localStorage) : super(const HadithSearchFilterInitial(selectedHadithsInSearch: []));

  Future<void> updateAndSaveSelectededHadiths(List<HadithBooksEnum> hadithBooksEnums) async {
    emit(HadithSearchFilterInitial(selectedHadithsInSearch: hadithBooksEnums));
    await saveSelectedHadithsInSearchList();
  }

  Future<void> saveSelectedHadithsInSearchList() async {
    await _localStorage.write(AppStorageKeys.selectedHadithsInSearch, state.selectedHadithsInSearch.toString());
  }

  void getSavedSelectedHadithsInSearchList() {
    if (state.selectedHadithsInSearch.isNotEmpty) return;

    final data = _localStorage.read<String>(AppStorageKeys.selectedHadithsInSearch);
    final List<HadithBooksEnum> savedItems = (data == null || data.isEmpty)
        ? HadithBooksEnum.values.toList()
        : HadithBookEnumConverterHelper.fromStringToList(data);

    if (isClosed) return;
    emit(HadithSearchFilterInitial(selectedHadithsInSearch: savedItems));
  }
}
