import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DeliveryTrackingPage extends StatefulWidget {
  const DeliveryTrackingPage({super.key});

  @override
  State<DeliveryTrackingPage> createState() => _DeliveryTrackingPageState();
}

class _DeliveryTrackingPageState extends State<DeliveryTrackingPage> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            // Handle back navigation
            context.go('/looking_for_a_driver');
          },
        ),
        title: const Text("Delivery Tracking"),
        elevation: 0, // Remove app bar shadow to match image
      ),
      body: Column(
        children: [
          // --- Map Area ---
          // This section displays the map with the delivery route and driver's location.
          // You'll need to integrate a map widget here (e.g., google_maps_flutter).
          // For demonstration, a placeholder container is used.
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Placeholder for the actual Map Widget
                Image.asset(
                  "assets/images/map_placeholder.png", // Replace with your map asset/widget
                  fit: BoxFit.cover,
                ),

                // Optional: If you have a real map, you might overlay other elements like:
                // GoogleMap( ... )

                // User's current location marker
                Positioned(
                  top: size.height * 0.45, // Adjust position as needed
                  left: size.width * 0.4, // Adjust position as needed
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.blue, // Blue marker for user's location
                    size: 30,
                  ),
                ),

                // Driver's location marker
                Positioned(
                  top: size.height * 0.30, // Adjust position as needed
                  left: size.width * 0.55, // Adjust position as needed
                  child: const Icon(
                    Icons.drive_eta, // Icon representing the driver's vehicle
                    color: Colors.redAccent, // Color for driver's marker
                    size: 30,
                  ),
                ),

                // A line showing the route (can be drawn on the map or as an overlay)
                // This is a conceptual line. A real map would draw this.
                // CustomPaint for route line (conceptual)
                // Positioned(
                //   top: size.height * 0.35,
                //   left: size.width * 0.35,
                //   child: CustomPaint(
                //     painter: RouteLinePainter(),
                //   ),
                // ),
              ],
            ),
          ),

          // --- Delivery Tracking Info Card ---
          // This card displays the details of the delivery.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: theme.cardColor, // Use theme's card color
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title for the card
                const Text(
                  "Delivery Tracking",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // Delivery Time
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      color: theme.primaryColor, // Use theme's primary color
                      size: 24,
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "Delevery time", // Typo corrected from "Delevery" to "Delivery" if preferred
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Padding(
                  padding: EdgeInsets.only(
                    left: 34.0,
                  ), // Align with text below icon
                  child: Text(
                    "15-20 mins",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 16),

                // Delivery Address
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      color: theme.primaryColor, // Use theme's primary color
                      size: 24,
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "Delivery Address",
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Padding(
                  padding: EdgeInsets.only(
                    left: 34.0,
                  ), // Align with text below icon
                  child: Text(
                    "201 Katlian No.21 Street",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 24),

                // Driver Information
                const Divider(), // Separator line
                const SizedBox(height: 16),
                Row(
                  children: [
                    // Driver's initial/avatar
                    const CircleAvatar(
                      backgroundColor: Colors.orange, // Example avatar color
                      child: Text(
                        "J",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Driver's Name and Role
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "John Cooper",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "Food Delivery",
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                    const Spacer(),
                    // Call button
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Theme.of(context).primaryColor,
                        ), // Border color from theme
                      ),
                      child: IconButton(
                        icon: Icon(
                          Icons.phone,
                          color: Theme.of(
                            context,
                          ).primaryColor, // Icon color from theme
                        ),
                        onPressed: () {
                          // TODO: Implement call functionality
                          print("Call driver button tapped");
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
