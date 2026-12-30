import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/datasources/topics_data_source.dart';
import '../../domain/entities/topic_entity.dart';

class TopicsState extends Equatable {
  final bool isLoading;
  final List<TopicEntity> topics;
  final String? errorMessage;

  const TopicsState({
    this.isLoading = false,
    this.topics = const [],
    this.errorMessage,
  });

  @override
  List<Object?> get props => [isLoading, topics, errorMessage];
}

class TopicsCubit extends Cubit<TopicsState> {
  final ITopicsDataSource _dataSource;

  TopicsCubit(this._dataSource) : super(const TopicsState());

  Future<void> loadTopics() async {
    if (state.topics.isNotEmpty) return;
    emit(const TopicsState(isLoading: true));
    try {
      final list = await _dataSource.getTopics();
      if (isClosed) return;
      emit(TopicsState(topics: list));
    } catch (e) {
      if (isClosed) return;
      emit(TopicsState(errorMessage: e.toString()));
    }
  }
}
