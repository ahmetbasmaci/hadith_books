import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../core/core.dart';

part 'change_hadith_view_type_state.dart';

/// Page-by-page reading view is the sole active reading mode across the app.
class ChangeHadithViewTypeCubit extends Cubit<ChangeHadithViewTypeState> {
  ChangeHadithViewTypeCubit(this.localStorage)
      : super(const ChangeHadithViewTypeState(HadithViewTypeEnum.listView));

  final ILocalStorage localStorage;

  void getSavedHadithViewType() {
    emit(const ChangeHadithViewTypeState(HadithViewTypeEnum.listView));
  }

  void updateHadithViewType(HadithViewTypeEnum newData) {
    localStorage.write(AppStorageKeys.hadithViewType, HadithViewTypeEnum.listView.name);
    emit(const ChangeHadithViewTypeState(HadithViewTypeEnum.listView));
  }
}
