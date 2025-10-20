import 'dart:convert';

UserModel userModelFromJson(String str) => UserModel.fromJson(json.decode(str));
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
    // --- THIS IS THE ROBUST FIX ---
    List<String> parsedRoles = [];
    if (json["roles"] is List) {
      final rolesList = json["roles"] as List;
      if (rolesList.isNotEmpty) {
        // Check the type of the first element to determine the format
        final firstElement = rolesList.first;

        if (firstElement is String) {
          // It's a list of strings, e.g., ["customer", "owner"]
          parsedRoles = List<String>.from(rolesList);
        } else if (firstElement is Map) {
          // It's a list of objects, e.g., [{"role_id": "..."}]
          // Safely map and handle potential nulls
          parsedRoles = rolesList
              .map((role) => (role is Map ? role["role_id"]?.toString() : null))
              .where((roleId) => roleId != null) // Filter out any nulls
              .cast<String>()
              .toList();
        }
      }
    }
    // --- END OF FIX ---

    return UserModel(
      userId: json["user_id"] ?? "N/A",
      email: json["email"] ?? "No Email",
      username: json["username"] ?? "User",
      phone: json["phone"] ?? "No Phone",
      loyaltyPoints: json["loyalty_points"] ?? 0,
      isVerified: json["is_verified"] ?? false,
      roles: parsedRoles, // Use the safely parsed list
    );
  }

  Map<String, dynamic> toJson() => {
        "user_id": userId,
        "email": email,
        "username": username,
        "phone": phone,
        "loyalty_points": loyaltyPoints,
        "is_verified": isVerified,
        // Always save roles as a simple list of strings for consistency
        "roles": List<dynamic>.from(roles.map((x) => x)),
      };
}