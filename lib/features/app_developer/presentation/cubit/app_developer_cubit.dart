import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../app_developer.dart';

part 'app_developer_state.dart';

class AppDeveloperCubit extends Cubit<AppDeveloperState> {
  final AppDeveloperSaveMessageToDbUseCase _appDeveloperSaveMessageToDbUseCase;

  AppDeveloperCubit(this._appDeveloperSaveMessageToDbUseCase) : super(AppDeveloperInitialState());

  final TextEditingController messageTxtCtr = TextEditingController();
  final TextEditingController nameTxtCtr = TextEditingController();
  String selectedTopic = '';

  void setTopic(String topic) {
    selectedTopic = topic;
  }

  @override
  Future<void> close() {
    messageTxtCtr.dispose();
    nameTxtCtr.dispose();
    return super.close();
  }

  Future<void> sendMessageToDb({String? topic}) async {
    final activeTopic = (topic != null && topic.trim().isNotEmpty) ? topic.trim() : selectedTopic;
    final composedMessage = activeTopic.isNotEmpty
        ? '[$activeTopic]\n\n${messageTxtCtr.text.trim()}'
        : messageTxtCtr.text.trim();

    emit(AppDeveloperLoadingState());
    final response = await _appDeveloperSaveMessageToDbUseCase.call(
      AddNewUserMessageParams(
        name: nameTxtCtr.text.trim(),
        message: composedMessage,
      ),
    );

    if (isClosed) return;
    response.fold(
      (l) => emit(AppDeveloperErrorMessage(l.message)),
      (r) {
        messageTxtCtr.clear();
        emit(AppDeveloperSuccesState());
      },
    );
  }
}
