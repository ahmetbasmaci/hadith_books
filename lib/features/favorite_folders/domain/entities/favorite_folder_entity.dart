import 'package:equatable/equatable.dart';

class FavoriteFolderEntity extends Equatable {
  final int id;
  final String name;
  final String colorHex;
  final int count;

  const FavoriteFolderEntity({
    required this.id,
    required this.name,
    required this.colorHex,
    this.count = 0,
  });

  bool get isDefault => id == 1;

  FavoriteFolderEntity copyWith({
    int? id,
    String? name,
    String? colorHex,
    int? count,
  }) {
    return FavoriteFolderEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      count: count ?? this.count,
    );
  }

  @override
  List<Object?> get props => [id, name, colorHex, count];
}
