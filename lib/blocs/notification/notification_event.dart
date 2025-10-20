// lib/blocs/notification/notification_event.dart

import '../../models/notification_model.dart';

abstract class NotificationEvent {}

class LoadNotifications extends NotificationEvent {}

class AddNotification extends NotificationEvent {
  final NotificationModel notification;
  AddNotification(this.notification);
}

class ClearNotifications extends NotificationEvent {}