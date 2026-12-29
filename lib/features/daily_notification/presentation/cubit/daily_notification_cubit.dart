import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/packages/local_storage/local_storage.dart';
import '../../../../core/utils/resources/app_storage_keys.dart';
import '../../data/daily_notification_service.dart';

class DailyNotificationState extends Equatable {
  final bool enabled;
  final int hour;
  final int minute;

  const DailyNotificationState({
    this.enabled = false,
    this.hour = 8,
    this.minute = 0,
  });

  TimeOfDay get time => TimeOfDay(hour: hour, minute: minute);

  String formattedTime(bool isArabic) {
    final isPm = hour >= 12;
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    final mm = minute.toString().padLeft(2, '0');
    final suffix = isArabic ? (isPm ? 'م' : 'ص') : (isPm ? 'PM' : 'AM');
    return '$h12:$mm $suffix';
  }

  DailyNotificationState copyWith({
    bool? enabled,
    int? hour,
    int? minute,
  }) {
    return DailyNotificationState(
      enabled: enabled ?? this.enabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
    );
  }

  @override
  List<Object?> get props => [enabled, hour, minute];
}

class DailyNotificationCubit extends Cubit<DailyNotificationState> {
  final ILocalStorage _storage;
  final IDailyNotificationService _service;

  DailyNotificationCubit(this._storage, this._service) : super(const DailyNotificationState());

  Future<void> loadAndRefresh({required bool isArabic}) async {
    final enabled = _storage.read<bool>(AppStorageKeys.dailyNotificationEnabled) ?? false;
    final hour = _storage.read<int>(AppStorageKeys.dailyNotificationHour) ?? 8;
    final minute = _storage.read<int>(AppStorageKeys.dailyNotificationMinute) ?? 0;
    emit(DailyNotificationState(enabled: enabled, hour: hour, minute: minute));

    if (enabled) {
      await _service.scheduleUpcomingDailyHadiths(
        hour: hour,
        minute: minute,
        isArabic: isArabic,
      );
    }
  }

  /// Returns `false` if notification permission was denied by the OS.
  Future<bool> setEnabled(bool enabled, {required bool isArabic}) async {
    if (enabled) {
      final granted = await _service.requestPermission();
      if (!granted) {
        emit(state.copyWith(enabled: false));
        await _storage.write(AppStorageKeys.dailyNotificationEnabled, false);
        return false;
      }
      emit(state.copyWith(enabled: true));
      await _storage.write(AppStorageKeys.dailyNotificationEnabled, true);
      await _service.scheduleUpcomingDailyHadiths(
        hour: state.hour,
        minute: state.minute,
        isArabic: isArabic,
      );
      return true;
    } else {
      emit(state.copyWith(enabled: false));
      await _storage.write(AppStorageKeys.dailyNotificationEnabled, false);
      await _service.cancelAllDailyHadiths();
      return true;
    }
  }

  Future<void> setTime(TimeOfDay time, {required bool isArabic}) async {
    emit(state.copyWith(hour: time.hour, minute: time.minute));
    await _storage.write(AppStorageKeys.dailyNotificationHour, time.hour);
    await _storage.write(AppStorageKeys.dailyNotificationMinute, time.minute);
    if (state.enabled) {
      await _service.scheduleUpcomingDailyHadiths(
        hour: time.hour,
        minute: time.minute,
        isArabic: isArabic,
      );
    }
  }
}
