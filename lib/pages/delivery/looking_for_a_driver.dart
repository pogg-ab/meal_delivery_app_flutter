import 'dart:async'; // Import Timer
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LookingForaDriver extends StatefulWidget {
  const LookingForaDriver({super.key});

  @override
  State<LookingForaDriver> createState() => _LookingForaDriverState();
}

class _LookingForaDriverState extends State<LookingForaDriver> {
  Timer? _transitionTimer;
  bool _mounted = true; // Flag to check if the widget is still mounted

  @override
  void initState() {
    super.initState();
    print("LookingForaDriver initState: Starting timer.");
    _startTransitionTimer();
  }

  @override
  void dispose() {
    print("LookingForaDriver dispose: Cancelling timer.");
    _transitionTimer?.cancel(); // Cancel the timer
    _mounted = false; // Set mounted to false
    super.dispose();
  }

  void _startTransitionTimer() {
    // Ensure the widget is mounted before starting the timer
    if (!_mounted) return;

    print("Setting timer for 5 seconds.");
    _transitionTimer = Timer(const Duration(seconds: 5), () {
      // --- Critical Check: Ensure the widget is still mounted ---
      if (_mounted) {
        print("Timer fired. Attempting to navigate to /delivery_tracking.");
        try {
          // --- CORRECTED NAVIGATION FOR go_router ---
          // Use context.replace() to mimic pushReplacementNamed behavior
          context.replace('/delivery_tracking');
          print("Navigation successful.");
        } catch (e) {
          print("Navigation failed: $e");
          // Handle potential errors, e.g., if route is not found (though GoRouter handles this differently)
          // For GoRouter, you'd typically check your router configuration first.
          // If the route is correctly defined, this catch block might not be necessary for "route not found" errors.
        }
      } else {
        print(
          "Timer fired, but widget is no longer mounted. Navigation skipped.",
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);

    print("LookingForaDriver build called.");

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            print("Back button pressed. Popping route.");
            context.go('/select_location');
          },
        ),
        title: const Text("Order Tracking"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- Top Section: Order Confirmed, Looking for Driver ---
            Column(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: Colors.green,
                  size: 40,
                ),
                const SizedBox(height: 16),
                Text(
                  "Order confirmed",
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Looking for driver",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),
              ],
            ),

            // --- Magnifying Glass Animation (Placeholder) ---
            Icon(
              Icons.search, // Placeholder icon
              size: size.width * 0.3,
              color: const Color(0xFF8B4513), // SaddleBrown color
            ),
            const SizedBox(height: 32),

            // --- Progress Indicator ---
            Container(
              width: double.infinity,
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Step 1: Confirm Order (Completed)
                  Column(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B4513),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Confirm\norder",
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF8B4513),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                  // Progress Line
                  Container(
                    height: 2,
                    width: size.width * 0.15,
                    color: const Color(0xFF8B4513),
                  ),
                  // Step 2: Look for driver (Active)
                  Column(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B4513),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Look for\ndriver",
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF8B4513),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                  // Progress Line segments (unfilled)
                  Container(
                    height: 2,
                    width: size.width * 0.15,
                    color: Colors.grey.withOpacity(0.4),
                  ),
                  Container(
                    height: 2,
                    width: size.width * 0.15,
                    color: Colors.grey.withOpacity(0.4),
                  ),

                  // Step 3: Prepare food (Future)
                  Column(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.4),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Prepare\nfood",
                        style: TextStyle(fontSize: 10, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                  // Step 4: Deliver (Future)
                  Column(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.4),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Deliver",
                        style: TextStyle(fontSize: 10, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                  // Step 5: Arrived (Future)
                  Column(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.4),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Arrived",
                        style: TextStyle(fontSize: 10, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // --- Action Buttons ---
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Need help button
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () {
                        /* TODO: Handle "Need help?" action */
                        print("Need help button tapped");
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF8B4513),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: Color(0xFF8B4513)),
                        ),
                      ),
                      child: const Text(
                        "Need help?",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Cancel button
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () {
                        /* TODO: Handle "Cancel" action */
                        print("Cancel button tapped");
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.grey,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.grey.withOpacity(0.5)),
                        ),
                      ),
                      child: const Text(
                        "Cancel",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
