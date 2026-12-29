import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/database/tables/favorite_folder_table.dart';
import '../../data/datasources/favorite_folders_data_source.dart';
import '../../domain/entities/favorite_folder_entity.dart';

/// Filter values for `selectedFolderId`:
/// - `null`: All favorites
/// - `-1`: My Notes tab (all hadiths with personal notes)
/// - `>= 1`: Specific favorite folder ID
class FavoriteFoldersState extends Equatable {
  static const int myNotesFilterId = -1;

  final List<FavoriteFolderEntity> folders;
  final Map<String, int> hadithFolderMap;
  final int? selectedFolderId;
  final bool isLoading;

  const FavoriteFoldersState({
    this.folders = const [],
    this.hadithFolderMap = const {},
    this.selectedFolderId,
    this.isLoading = false,
  });

  FavoriteFolderEntity? folderById(int id) {
    for (final f in folders) {
      if (f.id == id) return f;
    }
    return null;
  }

  int folderIdFor(int bookId, int hadithId) =>
      hadithFolderMap[FavoriteFoldersDataSource.keyOf(bookId, hadithId)] ?? FavoriteFolderTable.defaultFolderId;

  FavoriteFoldersState copyWith({
    List<FavoriteFolderEntity>? folders,
    Map<String, int>? hadithFolderMap,
    int? selectedFolderId,
    bool clearSelectedFolder = false,
    bool? isLoading,
  }) {
    return FavoriteFoldersState(
      folders: folders ?? this.folders,
      hadithFolderMap: hadithFolderMap ?? this.hadithFolderMap,
      selectedFolderId: clearSelectedFolder ? null : (selectedFolderId ?? this.selectedFolderId),
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [folders, hadithFolderMap, selectedFolderId, isLoading];
}

class FavoriteFoldersCubit extends Cubit<FavoriteFoldersState> {
  final IFavoriteFoldersDataSource _dataSource;

  FavoriteFoldersCubit(this._dataSource) : super(const FavoriteFoldersState());

  Future<void> loadFolders() async {
    emit(state.copyWith(isLoading: true));
    final folders = await _dataSource.getFolders();
    final map = await _dataSource.getHadithFolderMap();
    if (isClosed) return;
    emit(state.copyWith(folders: folders, hadithFolderMap: map, isLoading: false));
  }

  void selectFilter(int? folderId) {
    if (folderId == null) {
      emit(state.copyWith(clearSelectedFolder: true));
    } else {
      emit(state.copyWith(selectedFolderId: folderId));
    }
  }

  Future<int?> createFolder(String name, {String colorHex = '#4C6B32'}) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;
    final id = await _dataSource.createFolder(trimmed, colorHex);
    await loadFolders();
    return id;
  }

  Future<void> renameFolder(int id, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    await _dataSource.renameFolder(id, trimmed);
    await loadFolders();
  }

  Future<void> deleteFolder(int id) async {
    if (id == FavoriteFolderTable.defaultFolderId) return;
    await _dataSource.deleteFolder(id);
    if (state.selectedFolderId == id) {
      emit(state.copyWith(clearSelectedFolder: true));
    }
    await loadFolders();
  }

  Future<void> assignHadithToFolder(int bookId, int hadithId, int folderId) async {
    await _dataSource.assignHadithToFolder(bookId, hadithId, folderId);
    final updatedMap = Map<String, int>.from(state.hadithFolderMap)
      ..[FavoriteFoldersDataSource.keyOf(bookId, hadithId)] = folderId;
    emit(state.copyWith(hadithFolderMap: updatedMap));
    await loadFolders();
  }
}
