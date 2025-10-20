// lib/blocs/notification/notification_bloc.dart

import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/notification_model.dart';
import 'notification_event.dart';
import 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  static const _storageKey = 'notifications_list';

  NotificationBloc() : super(NotificationInitial()) {
    on<LoadNotifications>(_onLoadNotifications);
    on<AddNotification>(_onAddNotification);
    on<ClearNotifications>(_onClearNotifications);
  }

  Future<void> _onLoadNotifications(
    LoadNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    emit(NotificationLoading());
    try {
      final prefs = await SharedPreferences.getInstance();
      final List<String> notificationJsonList =
          prefs.getStringList(_storageKey) ?? [];
      final notifications = notificationJsonList
          .map((jsonString) =>
              NotificationModel.fromJson(jsonDecode(jsonString)))
          .toList();
      notifications.sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
      emit(NotificationLoaded(notifications));
    } catch (e) {
      emit(NotificationError(e.toString()));
    }
  }

  Future<void> _onAddNotification(
    AddNotification event,
    Emitter<NotificationState> emit,
  ) async {
    final currentState = state;
    if (currentState is NotificationLoaded) {
      final updatedList = [event.notification, ...currentState.notifications];
      await _saveNotifications(updatedList);
      emit(NotificationLoaded(updatedList));
    } else {
      // If not loaded yet, just save the new one and emit it as the only one
      await _saveNotifications([event.notification]);
      emit(NotificationLoaded([event.notification]));
    }
  }

  Future<void> _onClearNotifications(
    ClearNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    await _saveNotifications([]);
    emit(NotificationLoaded([]));
  }

  Future<void> _saveNotifications(List<NotificationModel> notifications) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> notificationJsonList =
        notifications.map((n) => jsonEncode(n.toJson())).toList();
    await prefs.setStringList(_storageKey, notificationJsonList);
  }
}