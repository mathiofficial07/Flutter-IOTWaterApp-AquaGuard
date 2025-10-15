import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late DatabaseReference waterFlowRef;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  double lastFlow = -1; // Track last flow
  String lastStatus = ""; // Track last status

  @override
  void initState() {
    super.initState();

    // 1️⃣ Load last written values from Firestore
    firestore.collection("Settings").doc("lastWrittenFlow").get().then((doc) {
      if (doc.exists) {
        final data = doc.data()!;
        lastFlow = (data['flowRate'] ?? -1).toDouble();
        lastStatus = (data['status'] ?? "").toString();
        print("Loaded last written: status=$lastStatus, flow=$lastFlow");
      }
    }).catchError((e) {
      print("Error loading lastWrittenFlow: $e");
    });

    final FirebaseDatabase database = FirebaseDatabase.instanceFor(
      app: FirebaseDatabase.instance.app,
      databaseURL:
      "https://water-bb121-default-rtdb.asia-southeast1.firebasedatabase.app",
    );

    waterFlowRef = database.ref("WaterFlow");

    // 2️⃣ Listen to RTDB changes
    waterFlowRef.onValue.listen((DatabaseEvent event) async {
      final snapshot = event.snapshot;
      if (snapshot.exists && snapshot.value != null) {
        final data = Map<dynamic, dynamic>.from(snapshot.value as Map);
        final status =
        (data['Status'] ?? data['status'] ?? "OFF").toString().toUpperCase();
        final flow = double.tryParse(data['FlowRate']?.toString() ?? '0') ?? 0.0;
        final total = double.tryParse(data['TotalLiters']?.toString() ?? '0') ?? 0.0;

        // ✅ Only write if status or flow changed
        if ((status != lastStatus || flow != lastFlow) && status == "ON") {
          lastStatus = status;
          lastFlow = flow;

          final now = DateTime.now();
          final formattedDate = DateFormat('yyyy-MM-dd').format(now);
          final formattedTime = DateFormat('hh:mm:ss a').format(now);

          try {
            // Add new history entry
            await firestore.collection("History").add({
              "date": formattedDate,
              "time": formattedTime,
              "flowRate": flow,
              "totalLiters": total,
              "timestamp": FieldValue.serverTimestamp(),
            });

            // Update lastWrittenFlow document
            await firestore.collection("Settings").doc("lastWrittenFlow").set({
              "flowRate": flow,
              "status": status,
            });

            // Keep only latest 10 entries
            final query = await firestore
                .collection("History")
                .orderBy("timestamp", descending: true)
                .get();

            if (query.docs.length > 10) {
              for (int i = 10; i < query.docs.length; i++) {
                await firestore.collection("History").doc(query.docs[i].id).delete();
              }
            }

            print("Firestore updated: flow=$flow, total=$total");
          } catch (e) {
            print("Firestore write error: $e");
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      appBar: AppBar(
        backgroundColor: const Color(0xFF00B4DB),
        centerTitle: true,
        title: const Text(
          "Flow History (Firestore)",
          style: TextStyle(
              fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: firestore
            .collection("History")
            .orderBy("timestamp", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("No recent flow history yet"),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final date = doc['date'] ?? '';
              final time = doc['time'] ?? '';
              final flow = doc['flowRate'] ?? 0.0;
              final total = doc['totalLiters'] ?? 0.0;

              return Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  leading:
                  const Icon(Icons.access_time, color: Color(0xFF0083B0)),
                  title: Text("$date • $time"),
                  subtitle: Text(
                    "Flow: $flow L/min  |  Total: $total L",
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
