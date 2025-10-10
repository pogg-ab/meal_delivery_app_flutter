import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:fluttertoast/fluttertoast.dart';

class OtpVerificationPage extends StatefulWidget {
  final String email;
  const OtpVerificationPage({super.key, required this.email});

  @override
  State<OtpVerificationPage> createState() => _OtpVerificationPageState();
}

class _OtpVerificationPageState extends State<OtpVerificationPage> {
  final TextEditingController otpController = TextEditingController();
  bool _isLoading = false;
  int _retryCount = 0;
  static const int _maxRetries = 2;

  // Email validation regex
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  Future<void> verifyOtp({bool isRetry = false}) async {
    if (!isRetry) {
      _retryCount = 0;
    }

    final String trimmedOtp = otpController.text.trim();
    final String trimmedEmail = widget.email.trim();

    // Validate email format first
    if (!_isValidEmail(trimmedEmail)) {
      // NEW CODE - Simple Fluttertoast
      Fluttertoast.showToast(
        msg: "Please enter a valid email address",

        // Standard toast parameters
        toastLength: Toast
            .LENGTH_SHORT, // Short duration is good for a simple validation message
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.grey[800], // Default dark background
        textColor: Colors.white,
        fontSize: 16.0,
      );
      return;
    }

    if (trimmedOtp.isEmpty) {
      // NEW CODE - Simple Fluttertoast prompt
      Fluttertoast.showToast(
        msg: "Please enter OTP",

        // Standard toast parameters
        toastLength: Toast
            .LENGTH_SHORT, // Short duration is appropriate for a quick prompt
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.grey[800], // Neutral background color
        textColor: Colors.white,
        fontSize: 16.0,
      );
      return;
    }

    // Client-side validation for exactly 6 digits
    if (trimmedOtp.length != 6 || !RegExp(r'^\d{6}$').hasMatch(trimmedOtp)) {
     // NEW CODE - Simple Fluttertoast validation error
      Fluttertoast.showToast(
        msg: "OTP must be exactly 6 digits",

        // Standard toast parameters
        toastLength: Toast.LENGTH_SHORT, // Short duration
        gravity: ToastGravity.BOTTOM,
        backgroundColor:
            Colors.grey[800], // Neutral/dark color for general error/info
        textColor: Colors.white,
        fontSize: 16.0,
      );
      return;
    }

    setState(() => _isLoading = true);

    const String apiUrl = "http://72.60.90.233:8000/auth/verify";

    // Create request body with proper data types
    final Map<String, dynamic> body = {
      "email": trimmedEmail,
      "otp": trimmedOtp,
    };

    try {
      debugPrint('Sending request to: $apiUrl');
      debugPrint('Request body: ${jsonEncode(body)}');

      final response = await http
          .post(
            Uri.parse(apiUrl),
            headers: {
              "Content-Type": "application/json",
              "Accept": "application/json",
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('Response Status: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');
      debugPrint('Response Headers: ${response.headers}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        _handleSuccess();
      } else if (response.statusCode == 500) {
        await _handleServerError(isRetry);
      } else {
        _handleErrorResponse(response);
      }
    } on http.ClientException catch (e) {
      _handleNetworkError('Client exception: ${e.message}');
    } on TimeoutException catch (e) {
      _handleNetworkError('Request timeout after 30 seconds');
    } catch (e) {
      _handleNetworkError('Unexpected error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _handleSuccess() {
    Fluttertoast.showToast(
      msg: "OTP verified successfully",

      // Custom styling for success
      backgroundColor: Colors.green, // Mapping the green background
      // Standard toast parameters
      toastLength: Toast.LENGTH_SHORT, // Short duration
      gravity: ToastGravity.BOTTOM,
      textColor: Colors.white,
      fontSize: 16.0,
    );
    context.go('/login');
  }

  Future<void> _handleServerError(bool isRetry) async {
    // Retry logic for server errors
    if (_retryCount < _maxRetries) {
      _retryCount++;
      debugPrint('Retrying request... Attempt $_retryCount/$_maxRetries');

      Fluttertoast.showToast(
        // 1. Message with dynamic variables goes into 'msg'
        msg: 'Server error. Retrying... ($_retryCount/$_maxRetries)',

        // 2. Background color is moved to 'backgroundColor'
        backgroundColor: Colors.orange,

        // Standard toast parameters:
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        textColor: Colors.white, // Setting text color for contrast
        fontSize: 14.0,
      );

      await Future.delayed(const Duration(seconds: 2));
      await verifyOtp(isRetry: true);
      return;
    }

    // NEW CODE - Fluttertoast with multi-line content and custom styling
    Fluttertoast.showToast(
      // 1. Multi-line message goes into 'msg'
      msg:
          "Server is temporarily unavailable.\n"
          "Please try again in a few minutes or contact support.",

      // 2. Background color is directly mapped
      backgroundColor: Colors.red,

      // 3. Set to LONG to approximate the 5-second duration
      toastLength: Toast.LENGTH_LONG,

      // Standard toast parameters for positioning and text style
      gravity: ToastGravity.BOTTOM,
      textColor: Colors.white,
      fontSize: 14.0,
    );
  }

  void _handleErrorResponse(http.Response response) {
    try {
      final errorResponse = jsonDecode(response.body);
      String errorMessage = "Verification failed (${response.statusCode})";

      if (errorResponse['message'] is String) {
        errorMessage = errorResponse['message'];
      } else if (errorResponse['message'] is List) {
        errorMessage = (errorResponse['message'] as List).join(', ');
      } else if (errorResponse['error'] is String) {
        errorMessage = errorResponse['error'];
      }

      Fluttertoast.showToast(
        msg: "Error!",
        backgroundColor: Colors.red,
        textColor: Colors.white,
        toastLength: Toast.LENGTH_LONG,
      );
    } catch (e) {
      // If JSON parsing fails, show raw response
      Fluttertoast.showToast(
        msg: "Error!",
        backgroundColor: Colors.red,
        textColor: Colors.white,
        toastLength: Toast.LENGTH_LONG,
      );
    }
  }

  void _handleNetworkError(String error) {
    debugPrint('Network Error: $error');
    // NEW CODE - Network Error Fluttertoast
    Fluttertoast.showToast(
      msg: "Network error", // The message with the dynamic variable $e
      toastLength: Toast.LENGTH_LONG, // Recommended long duration for errors
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.orange, // Use a warning color for network issues
      textColor: Colors.white,
      fontSize: 14.0,
    );
  }

  // Method to test the API independently
  void _testApiConnection() async {
    debugPrint('Testing API connection...');
    try {
      final response = await http
          .get(Uri.parse('http://72.60.90.233:8000/'))
          .timeout(const Duration(seconds: 10));

      debugPrint('API Test Response: ${response.statusCode}');
    } catch (e) {
      debugPrint('API Test Failed: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    // Test connection when page loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _testApiConnection();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("OTP Verification"),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : () => verifyOtp(),
            tooltip: 'Retry Verification',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Email display
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Verification code sent to:",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.email,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // OTP Input
            TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _isLoading ? null : verifyOtp(),
              decoration: const InputDecoration(
                labelText: "OTP (6 digits)",
                hintText: "Enter 6-digit code",
                prefixIcon: Icon(Icons.lock_outline),
                border: OutlineInputBorder(),
                counterText: "",
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Enter the 6-digit code sent to your email",
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 24),

            // Verify Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : () => verifyOtp(),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        "Verify OTP",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),

            // Loading indicator
            if (_isLoading)
              Column(
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    "Verifying...",
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (_retryCount > 0)
                    Text(
                      "Retry attempt $_retryCount/$_maxRetries",
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                ],
              ),

            // Debug info (visible in debug mode)
            if (_isLoading && _retryCount > 0)
              Card(
                color: Colors.orange.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    "Server error detected - Auto-retrying...",
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.orange),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
