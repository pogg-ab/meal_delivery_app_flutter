// lib/pages/reset_password_page.dart (Fully Updated)

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:logger/logger.dart';

class ResetPasswordPage extends StatefulWidget {
  final String email; // Receive the email from the previous page
  const ResetPasswordPage({super.key, required this.email});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _isPasswordObscured = true;
  bool _isConfirmPasswordObscured = true;
  final _logger = Logger();

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    _logger.i("Attempting to reset password for ${widget.email}");

    try {
      final response = await http.post(
        Uri.parse("http://72.60.90.233:8000/auth/reset-password"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": widget.email,
          "otp": _otpController.text.trim(),
          "newPassword": _passwordController.text.trim(),
        }),
      );

      _logger.d(
        "Reset Password Response - Status: ${response.statusCode}, Body: ${response.body}",
      );

      if (mounted) {
        if (response.statusCode == 201) {
          Fluttertoast.showToast(
            msg: "Password reset successfully! Please log in.",
            backgroundColor: Colors.green,
          );
          context.go('/login'); // Go back to login
        } else {
          final responseData = jsonDecode(response.body);
          final message = responseData['message'] ?? "Invalid or expired OTP.";
          Fluttertoast.showToast(
            msg: "Error: $message",
            backgroundColor: Colors.red,
          );
        }
      }
    } catch (e) {
      _logger.e("Error resetting password", error: e);
      Fluttertoast.showToast(
        msg: "An error occurred. Please try again.",
        backgroundColor: Colors.orange,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ✅ NEW METHOD FOR RESENDING OTP
  Future<void> _resendOtp() async {
    _logger.i("Requesting to resend OTP for ${widget.email}");
    // This is a quick action, so we won't use the main loading spinner.
    // We'll just show toasts for feedback.
    try {
      // NOTE: Using the /auth/resend endpoint
      final response = await http.post(
        Uri.parse("http://72.60.90.233:8000/auth/resend"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": widget.email}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Fluttertoast.showToast(
            msg: "A new OTP has been sent to your email.",
            backgroundColor: Colors.green);
      } else {
        Fluttertoast.showToast(
            msg: "Failed to resend OTP. Please try again later.",
            backgroundColor: Colors.red);
      }
    } catch (e) {
      _logger.e("Error resending OTP", error: e);
      Fluttertoast.showToast(
          msg: "A network error occurred.", backgroundColor: Colors.orange);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reset Password"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  "Create New Password",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFB28C5F),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "Enter the OTP sent to ${widget.email} and create a new password.",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.grey, fontSize: 16),
                ),
                const SizedBox(height: 32),
                TextFormField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  decoration: _inputDecoration("OTP"),
                  validator: (value) => (value == null || value.isEmpty)
                      ? "Please enter the OTP"
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _isPasswordObscured,
                  decoration: _inputDecoration("New Password").copyWith(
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
                  ),
                  validator: (value) {
                    if (value == null || value.length < 6) {
                      return "Password must be at least 6 characters";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _isConfirmPasswordObscured,
                  decoration:
                      _inputDecoration("Confirm New Password").copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isConfirmPasswordObscured
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () => setState(
                        () => _isConfirmPasswordObscured =
                            !_isConfirmPasswordObscured,
                      ),
                    ),
                  ),
                  validator: (value) {
                    if (value != _passwordController.text) {
                      return "Passwords do not match";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isLoading ? null : _resetPassword,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB28C5F),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Reset Password",
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                ),
                const SizedBox(height: 16),
                // ✅ NEW "RESEND OTP" BUTTON
                TextButton(
                  onPressed: _isLoading
                      ? null
                      : _resendOtp, // Disable while main action is loading
                  child: const Text(
                    "Didn't receive the code? Resend OTP",
                    style: TextStyle(color: Color(0xFFB28C5F)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: const Icon(Icons.lock_outline),
      filled: true,
      fillColor: const Color(0xFFF7F3EE),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }
}