import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool _isLoading = false;

  Future<void> registerUser() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    const String apiUrl = "http://72.60.90.233:8000/auth/register";

    final body = {
      "username": usernameController.text.trim(),
      "email": emailController.text.trim(),
      "password": passwordController.text.trim(),
      "phone": phoneController.text.trim(),
    };

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // ✅ Registration successful
        // NEW CODE - Fluttertoast registration successful message
        Fluttertoast.showToast(
          msg: "Registration successful",

          // Custom styling for success
          backgroundColor: Colors.green, // Use green for success messages
          // Standard toast parameters
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          textColor: Colors.white,
          fontSize: 16.0,
        );

        // Navigate to OTP verification with phone number
        context.go('/otp-verification', extra: emailController.text.trim());
      } else {
        // ❌ Registration failed
        Fluttertoast.showToast(
          msg: "Error: ${response.body}",
          backgroundColor: Colors.red,
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }
    } catch (e) {
      // NEW CODE - Fluttertoast for Network Error
      Fluttertoast.showToast(
        msg: "Network error: $e", // Includes the dynamic error variable
        // Custom styling for error/warning
        backgroundColor:
            Colors.orange, // Recommended warning color for network issues
        // Standard toast parameters
        toastLength: Toast.LENGTH_LONG, // Longer duration for critical errors
        gravity: ToastGravity.BOTTOM,
        textColor: Colors.white,
        fontSize: 14.0,
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: size.width * 0.9,
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 3,
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Register",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFB28C5F),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Username field
                  TextFormField(
                    controller: usernameController,
                    decoration: InputDecoration(
                      hintText: "Username",
                      prefixIcon: const Icon(Icons.person),
                      filled: true,
                      fillColor: const Color(0xFFF7F3EE),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (value) => (value == null || value.isEmpty)
                        ? "Enter username"
                        : null,
                  ),
                  const SizedBox(height: 16),
                  // Email field
                  TextFormField(
                    controller: emailController,
                    decoration: InputDecoration(
                      hintText: "Email",
                      prefixIcon: const Icon(Icons.email),
                      filled: true,
                      fillColor: const Color(0xFFF7F3EE),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (value) =>
                        (value == null || !value.contains("@"))
                        ? "Enter valid email"
                        : null,
                  ),
                  const SizedBox(height: 16),
                  // Phone field
                  TextFormField(
                    controller: phoneController,
                    decoration: InputDecoration(
                      hintText: "Phone",
                      prefixIcon: const Icon(Icons.phone),
                      filled: true,
                      fillColor: const Color(0xFFF7F3EE),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: (value) => (value == null || value.length < 9)
                        ? "Enter valid phone"
                        : null,
                  ),
                  const SizedBox(height: 16),
                  // Password field
                  TextFormField(
                    controller: passwordController,
                    decoration: InputDecoration(
                      hintText: "Password",
                      prefixIcon: const Icon(Icons.lock),
                      filled: true,
                      fillColor: const Color(0xFFF7F3EE),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    obscureText: true,
                    validator: (value) => (value == null || value.length < 6)
                        ? "Password too short"
                        : null,
                  ),
                  const SizedBox(height: 24),
                  // Register button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB28C5F),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isLoading ? null : registerUser,
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Register",
                              style: TextStyle(fontSize: 16),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => context.go('/login'),
                    child: const Text(
                      "Already have an account? Login",
                      style: TextStyle(color: Color(0xFFB28C5F)),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      final email = emailController.text.trim();
                      if (email.isEmpty) {
                        Fluttertoast.showToast(
                          msg: "Enter your email to verify OTP",

                          // Standard toast parameters
                          toastLength:
                              Toast.LENGTH_SHORT, // Short duration for a prompt
                          gravity: ToastGravity.BOTTOM,
                          backgroundColor:
                              Colors.grey[800], // Neutral/dark color
                          textColor: Colors.white,
                          fontSize: 16.0,
                        );
                        return;
                      }
                      // Navigate to OTP verification page
                      context.go('/otp-verification', extra: email);
                    },
                    child: const Text(
                      "Already registered? Verify OTP",
                      style: TextStyle(color: Color(0xFFB28C5F)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
