import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart'; // Assuming you use go_router
// You'll need to add a map package, e.g.:
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// Or: import 'package:flutter_map/flutter_map.dart';

class SelectLocationPage extends StatefulWidget {
  const SelectLocationPage({super.key});

  @override
  State<SelectLocationPage> createState() => _SelectLocationPageState();
}

class _SelectLocationPageState extends State<SelectLocationPage> {
  String _currentLocation = "201 Katlian No.21 Street";
  String _selectedLocationType = "Home";

  // Controllers and states for the new location input/map selection
  final TextEditingController _newLocationController = TextEditingController();
  // You might need state variables for map-related things, e.g.:
  // LatLng? _selectedMapLocation;
  // String? _selectedMapAddress;

  // Function to show the dialog for adding a new location
  void _showAddLocationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text("Add New Location"),
          content: SingleChildScrollView(
            // Allows content to scroll if it gets large
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Text field for manual address input
                TextField(
                  controller: _newLocationController,
                  decoration: const InputDecoration(
                    hintText: "Enter new address",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                const Divider(), // Separator
                const SizedBox(height: 16),
                // Map view for selecting location by pin
                // --- MAP PLACEHOLDER ---
                // Replace this Container with your actual map widget.
                // This map will allow users to tap to select a location.
                Container(
                  height: 150, // Fixed height for the map preview in dialog
                  color: Colors.grey[300],
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.map_outlined, size: 40),
                        const SizedBox(height: 8),
                        Text("Map View Placeholder"),
                        TextButton(
                          onPressed: () {
                            // TODO: Implement opening a full-screen map or selecting a point
                            print("Tapped to open map selection");
                            // For now, let's simulate selecting a location
                            // If you had a full map, you'd get coordinates and reverse geocode.
                            // Example:
                            // setState(() { _currentLocation = "New Location from Map"; _selectedLocationType = "Other"; });
                            // Navigator.of(dialogContext).pop();
                          },
                          child: const Text("Select on Map"),
                        ),
                      ],
                    ),
                  ),
                ),
                // --- END MAP PLACEHOLDER ---
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text("Cancel"),
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Close the dialog
                _newLocationController.clear(); // Clear the controller
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
              ),
              child: const Text("Add"),
              onPressed: () {
                // Logic for adding location from text field OR map
                if (_newLocationController.text.isNotEmpty) {
                  setState(() {
                    _currentLocation = _newLocationController.text;
                    _selectedLocationType = "Other";
                  });
                  Navigator.of(dialogContext).pop();
                  _newLocationController.clear();
                } else {
                  // Handle case where map was selected but no confirmation, or text field is empty
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "Please enter an address or select from map.",
                      ),
                    ),
                  );
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _newLocationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Location"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            context.push(
              '/dining_experience',
            ); // Navigate back to the previous page
          },
        ),
      ),
      body: Column(
        children: [
          // --- Reduced Map Area (Placeholder) ---
          SizedBox(
            height: size.height * 0.3,
            width: double.infinity,
            child: Image.asset(
              "assets/images/map_placeholder.png", // Replace with your actual Map Widget
              fit: BoxFit.cover,
            ),
          ),

          // --- End Reduced Map Area ---
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                color: theme.cardColor,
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
                  Row(
                    children: [
                      const Text(
                        "Select Location",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () {
                          // TODO: Implement logic to edit the current location
                          // For now, it could open a similar dialog to add location
                          print("Edit current location tapped");
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Text(
                    _currentLocation,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  TextButton.icon(
                    onPressed:
                        _showAddLocationDialog, // Call the dialog function
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text("Add New Location"),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Home
                      Row(
                        children: [
                          Radio<String>(
                            value: "Home",
                            groupValue: _selectedLocationType,
                            onChanged: (value) {
                              setState(() => _selectedLocationType = value!);
                            },
                          ),
                          const Text("Home"),
                        ],
                      ),
                      // Work
                      Row(
                        children: [
                          Radio<String>(
                            value: "Work",
                            groupValue: _selectedLocationType,
                            onChanged: (value) {
                              setState(() => _selectedLocationType = value!);
                            },
                          ),
                          const Text("Work"),
                        ],
                      ),
                      // Other
                      Row(
                        children: [
                          Radio<String>(
                            value: "Other",
                            groupValue: _selectedLocationType,
                            onChanged: (value) {
                              setState(() => _selectedLocationType = value!);
                            },
                          ),
                          const Text("Other"),
                        ],
                      ),
                    ],
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor: Theme.of(context).primaryColor,
                      ),
                      onPressed: () {
                        // TODO: Handle confirmation action
                        context.go('/looking_for_a_driver');
                        print(
                          "Location confirmed: $_currentLocation, Type: $_selectedLocationType",
                        );
                        // Example navigation: context.pop();
                      },
                      child: const Text(
                        "Confirm",
                        style: TextStyle(fontSize: 18, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
