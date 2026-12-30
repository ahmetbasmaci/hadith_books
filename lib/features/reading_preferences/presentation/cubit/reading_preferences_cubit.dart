import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/packages/local_storage/local_storage.dart';
import '../../../../core/utils/resources/app_storage_keys.dart';

class ReadingPreferencesState extends Equatable {
  final bool hideSanad;
  final bool colorizeHadithText;
  final bool showGharibHighlights;

  const ReadingPreferencesState({
    this.hideSanad = false,
    this.colorizeHadithText = true,
    this.showGharibHighlights = true,
  });

  ReadingPreferencesState copyWith({
    bool? hideSanad,
    bool? colorizeHadithText,
    bool? showGharibHighlights,
  }) {
    return ReadingPreferencesState(
      hideSanad: hideSanad ?? this.hideSanad,
      colorizeHadithText: colorizeHadithText ?? this.colorizeHadithText,
      showGharibHighlights: showGharibHighlights ?? this.showGharibHighlights,
    );
  }

  @override
  List<Object?> get props => [hideSanad, colorizeHadithText, showGharibHighlights];
}

class ReadingPreferencesCubit extends Cubit<ReadingPreferencesState> {
  final ILocalStorage _localStorage;

  ReadingPreferencesCubit(this._localStorage) : super(const ReadingPreferencesState());

  void loadPreferences() {
    final hideSanad = _localStorage.read<bool>(AppStorageKeys.hideSanad) ?? false;
    final colorize = _localStorage.read<bool>(AppStorageKeys.colorizeHadithText) ?? true;
    final gharib = _localStorage.read<bool>(AppStorageKeys.showGharibHighlights) ?? true;
    emit(
      ReadingPreferencesState(
        hideSanad: hideSanad,
        colorizeHadithText: colorize,
        showGharibHighlights: gharib,
      ),
    );
  }

  Future<void> toggleHideSanad() => setHideSanad(!state.hideSanad);

  Future<void> setHideSanad(bool value) async {
    emit(state.copyWith(hideSanad: value));
    await _localStorage.write(AppStorageKeys.hideSanad, value);
  }

  Future<void> toggleColorizeHadithText() => setColorizeHadithText(!state.colorizeHadithText);

  Future<void> setColorizeHadithText(bool value) async {
    emit(state.copyWith(colorizeHadithText: value));
    await _localStorage.write(AppStorageKeys.colorizeHadithText, value);
  }

  Future<void> setShowGharibHighlights(bool value) async {
    emit(state.copyWith(showGharibHighlights: value));
    await _localStorage.write(AppStorageKeys.showGharibHighlights, value);
  }
}
