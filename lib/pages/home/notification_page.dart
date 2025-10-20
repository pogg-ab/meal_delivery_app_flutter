import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

// --- NEW: Import the BLoC and Model ---
import 'package:meal_ordering_app/blocs/notification/notification_bloc.dart';
import 'package:meal_ordering_app/blocs/notification/notification_event.dart';
import 'package:meal_ordering_app/blocs/notification/notification_state.dart';
import 'package:meal_ordering_app/models/notification_model.dart';
import 'package:meal_ordering_app/widgets/bottom_nav_bar.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  // Navigation index can stay, but preferences state is removed for now
  int _selectedIndex = 4;

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/orders');
        break;
      case 2:
        context.go('/restaurants');
        break;
      case 3:
        context.go('/cart');
        break;
      case 4:
        context.go('/account');
        break;
    }
  }

  @override
  void initState() {
    super.initState();
    // When the page loads, tell the BLoC to fetch notifications from storage
    context.read<NotificationBloc>().add(LoadNotifications());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/account'),
        ),
        actions: [
          // Optional: Add a button to clear all notifications
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Clear All',
            onPressed: () {
              context.read<NotificationBloc>().add(ClearNotifications());
            },
          )
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- We'll keep the preferences section static for now ---
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              "Recent Notifications",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          const SizedBox(height: 12),

          // --- The list of notifications is now built using a BlocBuilder ---
          Expanded(
            child: BlocBuilder<NotificationBloc, NotificationState>(
              builder: (context, state) {
                if (state is NotificationLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is NotificationError) {
                  return Center(child: Text('Error: ${state.message}'));
                }
                if (state is NotificationLoaded) {
                  if (state.notifications.isEmpty) {
                    return const Center(
                      child: Text(
                        "You have no new notifications.",
                        style: TextStyle(color: Colors.grey),
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: state.notifications.length,
                    itemBuilder: (context, index) {
                      final notification = state.notifications[index];
                      return _buildNotificationItem(notification);
                    },
                  );
                }
                return const Center(child: Text("No notifications available."));
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }

  Widget _buildNotificationItem(NotificationModel notification) {
    // Using a more dynamic icon for now
    IconData icon = Icons.notifications;
    if (notification.title.toLowerCase().contains('order')) {
      icon = Icons.shopping_bag;
    } else if (notification.title.toLowerCase().contains('off')) {
      icon = Icons.local_offer;
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).primaryColor),
        title: Text(notification.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          timeago.format(notification.receivedAt), // Use the 'timeago' package for nice formatting
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
      ),
    );
  }
}