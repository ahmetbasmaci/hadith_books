part of 'sharh_cubit.dart';

class SharhDownloadStatus extends Equatable {
  final double progress;
  final bool isIndexing;

  const SharhDownloadStatus({
    required this.progress,
    this.isIndexing = false,
  });

  @override
  List<Object?> get props => [progress, isIndexing];
}

class SharhState extends Equatable {
  final bool isLoading;
  final Map<int, DownloadedSharhPackage> downloadedPackages;
  final Map<int, SharhDownloadStatus> activeDownloads;
  final Set<int> deletingBookIds;
  final String? errorMessage;

  const SharhState({
    this.isLoading = false,
    this.downloadedPackages = const {},
    this.activeDownloads = const {},
    this.deletingBookIds = const {},
    this.errorMessage,
  });

  int get downloadedCount => downloadedPackages.length;

  int get totalDownloadedBytes {
    int sum = 0;
    for (final pkg in downloadedPackages.values) {
      sum += pkg.sizeBytes;
    }
    return sum;
  }

  double get totalDownloadedMb => totalDownloadedBytes / (1024 * 1024);

  bool isDownloaded(int bookId) => downloadedPackages.containsKey(bookId);

  bool isDownloading(int bookId) => activeDownloads.containsKey(bookId);

  bool isDeleting(int bookId) => deletingBookIds.contains(bookId);

  SharhDownloadStatus? downloadStatus(int bookId) => activeDownloads[bookId];

  SharhState copyWith({
    bool? isLoading,
    Map<int, DownloadedSharhPackage>? downloadedPackages,
    Map<int, SharhDownloadStatus>? activeDownloads,
    Set<int>? deletingBookIds,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SharhState(
      isLoading: isLoading ?? this.isLoading,
      downloadedPackages: downloadedPackages ?? this.downloadedPackages,
      activeDownloads: activeDownloads ?? this.activeDownloads,
      deletingBookIds: deletingBookIds ?? this.deletingBookIds,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        isLoading,
        downloadedPackages,
        activeDownloads,
        deletingBookIds,
        errorMessage,
      ];
}
