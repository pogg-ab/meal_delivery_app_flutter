// lib/models/user_model.dart (New File)

import 'dart:convert';

// Helper function to decode from JSON string to a UserModel
UserModel userModelFromJson(String str) => UserModel.fromJson(json.decode(str));
// Helper function to encode from a UserModel to a JSON string
String userModelToJson(UserModel data) => json.encode(data.toJson());

class UserModel {
  final String userId;
  final String email;
  final String username;
  final String phone;
  final int loyaltyPoints;
  final bool isVerified;
  final List<String> roles;

  UserModel({
    required this.userId,
    required this.email,
    required this.username,
    required this.phone,
    required this.loyaltyPoints,
    required this.isVerified,
    required this.roles,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Safely parse the list of roles
    List<String> parsedRoles = [];
    if (json["roles"] is List) {
      // Assuming the roles list contains objects with a 'name' field
      // If it's a list of strings, you can just use List<String>.from(json["roles"])
      // Adjust this logic if the 'roles' structure is different
      parsedRoles = List<String>.from(
        json["roles"].map((role) => role["role_id"].toString()),
      );
    }

    return UserModel(
      userId: json["user_id"] ?? "N/A",
      email: json["email"] ?? "No Email",
      username: json["username"] ?? "User",
      phone: json["phone"] ?? "No Phone",
      loyaltyPoints: json["loyalty_points"] ?? 0,
      isVerified: json["is_verified"] ?? false,
      roles: parsedRoles,
    );
  }

  Map<String, dynamic> toJson() => {
    "user_id": userId,
    "email": email,
    "username": username,
    "phone": phone,
    "loyalty_points": loyaltyPoints,
    "is_verified": isVerified,
    "roles": List<dynamic>.from(roles.map((x) => x)),
  };
}
