import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  List<String> tripLogs = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Phone ki memory se purane trips ka data nikalna
  void _loadData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      tripLogs = prefs.getStringList('trip_logs') ?? [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Trip Analytics"),
        backgroundColor: Colors.blue,
      ),
      body: tripLogs.isEmpty
          ? const Center(
        child: Text(
          "Koi data nahi mila. Pehle ek trip lagayen!",
          style: TextStyle(fontSize: 18),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: tripLogs.length,
        itemBuilder: (context, index) {
          // Data ko alag alag karna (Date aur Alerts mein)
          String log = tripLogs[index];
          List<String> parts = log.split(" | Alerts: ");
          String date = parts[0];
          int alerts = int.tryParse(parts.length > 1 ? parts[1] : "0") ?? 0;

          // Agar alert 0 hain toh Green, warna Red
          Color statusColor = alerts == 0 ? Colors.green : Colors.red;

          return Card(
            elevation: 4,
            margin: const EdgeInsets.only(bottom: 15),
            child: ListTile(
              contentPadding: const EdgeInsets.all(15),
              leading: CircleAvatar(
                backgroundColor: statusColor.withOpacity(0.2),
                child: Icon(
                  alerts == 0 ? Icons.check_circle : Icons.warning,
                  color: statusColor,
                ),
              ),
              title: Text(date, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                "Total Drowsiness Alerts: $alerts",
                style: const TextStyle(fontSize: 16, color: Colors.black87),
              ),
              trailing: Text(
                alerts > 2 ? "DANGER" : (alerts > 0 ? "WARNING" : "SAFE"),
                style: TextStyle(color: statusColor, fontWeight: FontWeight.bold),
              ),
            ),
          );
        },
      ),
    );
  }
}