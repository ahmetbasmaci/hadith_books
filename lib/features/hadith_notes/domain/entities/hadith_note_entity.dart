import 'package:equatable/equatable.dart';

class HadithNoteEntity extends Equatable {
  final int bookId;
  final int hadithId;
  final String noteText;
  final int updatedAt;

  const HadithNoteEntity({
    required this.bookId,
    required this.hadithId,
    required this.noteText,
    required this.updatedAt,
  });

  String get key => '${bookId}_$hadithId';

  @override
  List<Object?> get props => [bookId, hadithId, noteText, updatedAt];
}
