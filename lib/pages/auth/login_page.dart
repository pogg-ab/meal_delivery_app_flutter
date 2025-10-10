import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart'; // ✅ Import Provider
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';

import '../../providers/user_provider.dart'; // ✅ Import your new UserProvider

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final logger = Logger(
    printer: PrettyPrinter(methodCount: 1, printTime: false),
  );
  final _formKey = GlobalKey<FormState>();
  final TextEditingController identifierController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool _isLoading = false;
  bool _rememberMe = false;
  bool _isPasswordObscured = true;

  // ✅ REFACTORED loginUser method
  Future<void> loginUser() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    const String apiUrl = "http://72.60.90.233:8000/auth/login";
    final body = {
      "email": identifierController.text.trim(),
      "password": passwordController.text.trim(),
      "remember": _rememberMe,
    };
    logger.d("Sending Payload: ${jsonEncode(body)}");

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      logger.i("Login Response Code: ${response.statusCode}");
      logger.d("Login Response Body: ${response.body}");

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final accessToken = data['accessToken'];
        final refreshToken = data['refreshToken'];

        if (accessToken != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('accessToken', accessToken);
          await prefs.setString('refreshToken', refreshToken ?? "");

          // ✅ CRITICAL STEP: Call the provider to fetch user data
          final userProvider = Provider.of<UserProvider>(
            context,
            listen: false,
          );
          final success = await userProvider.fetchAndSetUser();

          if (mounted) {
            if (success) {
              Fluttertoast.showToast(
                msg: "Login successful!",
                backgroundColor: Colors.green,
              );
              context.go('/');
            } else {
              Fluttertoast.showToast(
                msg: "Login successful, but failed to fetch profile.",
                backgroundColor: Colors.orange,
              );
              context.go('/'); // Still go to home, but profile might be empty
            }
          }
        } else {
          logger.e("Login failed: Access token is null in the response.");
          Fluttertoast.showToast(
            msg: "Invalid response from server.",
            backgroundColor: Colors.red,
          );
        }
      } else {
        logger.e(
          "Login failed. Server returned status code ${response.statusCode}.",
        );
        Fluttertoast.showToast(
          msg: "Login failed. Check your credentials!",
          backgroundColor: Colors.red,
        );
      }
    } catch (e) {
      logger.e("A network or parsing error occurred during login.", error: e);
      Fluttertoast.showToast(
        msg: "Network error: $e",
        backgroundColor: Colors.orange,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Your build method remains the same as before.
    // ...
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
                    "Login",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFB28C5F),
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: identifierController,
                    decoration: InputDecoration(
                      hintText: "Email",
                      prefixIcon: const Icon(Icons.person),
                      filled: true,
                      fillColor: const Color(0xFFF7F3EE),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (value) =>
                        (value == null || value.isEmpty) ? "Enter email" : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: passwordController,
                    obscureText: _isPasswordObscured,
                    decoration: InputDecoration(
                      hintText: "Password",
                      prefixIcon: const Icon(Icons.lock),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _isPasswordObscured
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () => setState(
                          () => _isPasswordObscured = !_isPasswordObscured,
                        ),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF7F3EE),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (value) => (value == null || value.length < 6)
                        ? "Password too short"
                        : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Checkbox(
                              value: _rememberMe,
                              onChanged: (bool? newValue) => setState(
                                () => _rememberMe = newValue ?? false,
                              ),
                              activeColor: const Color(0xFFB28C5F),
                            ),
                            const Text("Remember Me"),
                          ],
                        ),
                        TextButton(
                          onPressed: () => context.go('/forgot-password'),
                          child: const Text(
                            "Forgot Password?",
                            style: TextStyle(color: Color(0xFFB28C5F)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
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
                      onPressed: _isLoading ? null : loginUser,
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Login",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => context.go('/register'),
                    child: const Text(
                      "Don't have an account? Register",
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
