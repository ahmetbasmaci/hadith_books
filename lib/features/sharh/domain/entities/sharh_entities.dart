import 'package:equatable/equatable.dart';
import '../../../../core/config/sharh_config.dart';

class DownloadedSharhPackage extends Equatable {
  final int bookId;
  final String source;
  final int entriesCount;
  final int sizeBytes;
  final DateTime downloadedAt;

  const DownloadedSharhPackage({
    required this.bookId,
    required this.source,
    required this.entriesCount,
    required this.sizeBytes,
    required this.downloadedAt,
  });

  factory DownloadedSharhPackage.fromRow(Map<String, dynamic> row) {
    return DownloadedSharhPackage(
      bookId: (row['book_id'] as num?)?.toInt() ?? 0,
      source: (row['source'] as String?) ?? '',
      entriesCount: (row['entries_count'] as num?)?.toInt() ?? 0,
      sizeBytes: (row['size_bytes'] as num?)?.toInt() ?? 0,
      downloadedAt: DateTime.fromMillisecondsSinceEpoch(
        (row['downloaded_at'] as num?)?.toInt() ?? 0,
      ),
    );
  }

  double get sizeMb => sizeBytes / (1024 * 1024);

  @override
  List<Object?> get props => [bookId, source, entriesCount, sizeBytes, downloadedAt];
}

class HadithSharhResult extends Equatable {
  final SharhBookConfig config;
  final String source;
  final String? sharhText;
  final bool isPackageDownloaded;

  const HadithSharhResult({
    required this.config,
    required this.source,
    required this.sharhText,
    required this.isPackageDownloaded,
  });

  bool get hasSharhText => sharhText != null && sharhText!.trim().isNotEmpty;

  @override
  List<Object?> get props => [config.bookId, source, sharhText, isPackageDownloaded];
}
