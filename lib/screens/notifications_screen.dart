import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  // 🔹 Sample water flow notifications
  List<Map<String, dynamic>> get _notifications => [
    {
      "title": "Water Flowing",
      "message": "Water started flowing at your pipeline.",
      "timestamp": DateTime.now().subtract(const Duration(minutes: 3)),
    },
    {
      "title": "Water Flowing",
      "message": "Continuous water flow detected.",
      "timestamp": DateTime.now().subtract(const Duration(hours: 1, minutes: 15)),
    },
    {
      "title": "Water Flowing",
      "message": "Water supply resumed successfully.",
      "timestamp": DateTime.now().subtract(const Duration(days: 1, hours: 2)),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.blue.shade400,
        title: const Text(
          "Notifications",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ListView.builder(
        itemCount: _notifications.length,
        padding: const EdgeInsets.all(12),
        itemBuilder: (context, index) {
          final item = _notifications[index];
          final message = item["message"];
          final timestamp = item["timestamp"] as DateTime;

          // Format date and time nicely
          final formattedDate =
          DateFormat("dd MMM yyyy, hh:mm a").format(timestamp.toLocal());

          return Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 4,
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
              leading: CircleAvatar(
                radius: 26,
                backgroundColor: Colors.blue.shade100,
                child: const Icon(Icons.water_drop, color: Colors.blue, size: 28),
              ),
              title: const Text(
                "Water Flowing Alert 🚰",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message,
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formattedDate,
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
              trailing: const Icon(Icons.check_circle, color: Colors.green, size: 20),
            ),
          );
        },
      ),
    );
  }
}
