import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasources/hadith_notes_data_source.dart';
import '../../domain/entities/hadith_note_entity.dart';

class HadithNotesState extends Equatable {
  final Map<String, HadithNoteEntity> notes;
  final bool loaded;

  const HadithNotesState({
    this.notes = const {},
    this.loaded = false,
  });

  HadithNoteEntity? noteFor(int bookId, int hadithId) => notes['${bookId}_$hadithId'];

  int get count => notes.length;

  @override
  List<Object?> get props => [notes, loaded];
}

class HadithNotesCubit extends Cubit<HadithNotesState> {
  final IHadithNotesDataSource _dataSource;

  HadithNotesCubit(this._dataSource) : super(const HadithNotesState());

  Future<void> loadNotes() async {
    final notes = await _dataSource.getAllNotes();
    if (isClosed) return;
    emit(HadithNotesState(notes: notes, loaded: true));
  }

  Future<void> saveNote(int bookId, int hadithId, String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      await deleteNote(bookId, hadithId);
      return;
    }
    final saved = await _dataSource.upsertNote(bookId, hadithId, trimmed);
    final updated = Map<String, HadithNoteEntity>.from(state.notes)..[saved.key] = saved;
    if (isClosed) return;
    emit(HadithNotesState(notes: updated, loaded: true));
  }

  Future<void> deleteNote(int bookId, int hadithId) async {
    await _dataSource.deleteNote(bookId, hadithId);
    final updated = Map<String, HadithNoteEntity>.from(state.notes)..remove('${bookId}_$hadithId');
    if (isClosed) return;
    emit(HadithNotesState(notes: updated, loaded: true));
  }
}
