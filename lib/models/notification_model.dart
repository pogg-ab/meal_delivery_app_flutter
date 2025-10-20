// lib/models/notification_model.dart

import 'dart:convert';

class NotificationModel {
  final String id;
  final String title;
  final String body;
  final DateTime receivedAt;
  bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.receivedAt,
    this.isRead = false,
  });

  // Factory constructor to create a NotificationModel from a map (e.g., from JSON)
  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? DateTime.now().toIso8601String(),
      title: json['title'] ?? 'No Title',
      body: json['body'] ?? 'No Body',
      receivedAt: DateTime.parse(json['receivedAt']),
      isRead: json['isRead'] ?? false,
    );
  }

  // Method to convert a NotificationModel instance to a map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'receivedAt': receivedAt.toIso8601String(),
      'isRead': isRead,
    };
  }
}