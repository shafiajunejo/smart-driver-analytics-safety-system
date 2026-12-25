import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'analytics_screen.dart';
import 'detection_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

List<CameraDescription> cameras = [];

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  cameras = await availableCameras(); // Camera initialization
  runApp(const SmartDriverApp());
}

// Global variables
int liveAlertCount = 0;
bool isTripRunning = false;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isOwner = false;
  int _currentIndex = 0;

  // Real-time Drive Timer Variables
  Stopwatch _stopwatch = Stopwatch();
  Timer? _timer;
  String _formattedTime = "00:00:00";

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Timer start
  void _startTimer() {
    _stopwatch.start();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_stopwatch.isRunning) {
        setState(() {
          _formattedTime = _formatTime(_stopwatch.elapsed);
        });
      }
    });
  }

  String _formatTime(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String hours = twoDigits(duration.inHours);
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$hours:$minutes:$seconds";
  }

  // Owner Login Password Dialog
  void _showOwnerLoginDialog(bool value) {
    if (value) {
      TextEditingController passController = TextEditingController();
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text("Owner Authentication"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Enter Owner Password to access Fleet Management:"),
              const SizedBox(height: 10),
              TextField(
                controller: passController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() { isOwner = false; });
                Navigator.pop(context);
              },
              child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              onPressed: () {
                if (passController.text == "admin123") {
                  setState(() { isOwner = true;
                  _stopwatch.reset();
                  _formattedTime = "00:00:00";
                  liveAlertCount = 0;});
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Owner Mode Unlocked Successfully!")),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Incorrect Password!")),
                  );
                }
              },
              child: const Text("Login", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    } else {
      setState(() { isOwner = false; });
    }
  }

  // 1. HOME TAB (Real-time Drive Time & Live Alerts)
  Widget _buildHomeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 10)],
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Color(0xFFE3E8FA),
                  child: Icon(Icons.person, size: 35, color: Colors.blue),
                ),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Michael Vance", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Text(isOwner ? "Fleet Manager (Owner)" : "Vehicle ID: FREIGHT-TX-804",
                        style: const TextStyle(color: Colors.grey)),
                  ],
                )
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Live Telemetry Status Row
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 10)],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _StatusItem(icon: Icons.timer, title: "Drive Time", value: _formattedTime),
                _StatusItem(icon: Icons.notifications_active, title: "Alerts", value: "$liveAlertCount"),
                const _StatusItem(icon: Icons.signal_cellular_alt, title: "Signal", value: "Good", isGreen: true),
              ],
            ),
          ),
          const SizedBox(height: 40),
          // Start Monitoring Button
          Container(
            width: double.infinity,
            height: 60,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                gradient: const LinearGradient(colors: [Colors.blueAccent, Colors.blue]),
                boxShadow: [BoxShadow(color: Colors.blue.withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 5))]
            ),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              icon: const Icon(Icons.play_arrow, color: Colors.white, size: 28),
              label: const Text("Start Driver Eye Monitoring",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              onPressed: () async {
                // if (cameras.isEmpty) {
                //   cameras = await availableCameras();
                // }
                // if (cameras.isEmpty) return;
                //
                // final camera = cameras.firstWhere(
                //       (c) => c.lensDirection == CameraLensDirection.front,
                //   orElse: () => cameras.first,
                // );
                //
                // setState(() { isTripRunning = true; });
                // _startTimer();
                //
                // await Navigator.push(
                //   context,
                //   MaterialPageRoute(builder: (context) => DetectionScreen(camera: camera)),
                // );
                //
                //
                // setState(() { isTripRunning = false; });
                if (cameras.isEmpty) {
                  cameras = await availableCameras();
                }
                if (cameras.isEmpty) return;

                final camera = cameras.firstWhere(
                      (c) => c.lensDirection == CameraLensDirection.front,
                  orElse: () => cameras.first,
                );

                setState(() { isTripRunning = true; });
                _startTimer();

                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => DetectionScreen(camera: camera)),
                );

                setState(() {
                  isTripRunning = true;
                  liveAlertCount = liveAlertCount;
                });
              },
            ),
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.blue),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              icon: const Icon(Icons.bar_chart, color: Colors.blue),
              label: const Text("View Trip Analytics", style: TextStyle(color: Colors.blue, fontSize: 16)),
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const AnalyticsScreen()));
              },
            ),
          ),
        ],
      ),
    );
  }

  // 2. SAFETY TAB
  Widget _buildSafetyTab() {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        const Text("Smart AI Warnings", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _WarningBadge(title: "Rest Warning", icon: Icons.coffee, color: Colors.orange.shade100, textColor: Colors.orange.shade800),
            _WarningBadge(title: "Lunch Time Alert", icon: Icons.restaurant, color: Colors.blue.shade100, textColor: Colors.blue.shade800),
          ],
        ),
        const SizedBox(height: 30),
        const Text("Live Monitoring Sensors", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        _buildDummySafetyCard("Yawn Detection", "Active", Icons.mood_bad, Colors.purple),
        _buildDummySafetyCard("Lane Departure", "Monitoring", Icons.add_road, Colors.teal),
        _buildDummySafetyCard("Speed Limit Alert", "Normal (65 km/h)", Icons.speed, Colors.green),
      ],
    );
  }

  Widget _buildDummySafetyCard(String title, String subtitle, IconData icon, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: color.withOpacity(0.2), child: Icon(icon, color: color)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.check_circle, color: Colors.green, size: 20),
      ),
    );
  }

// 3. DATABASE TAB
//   Widget _buildDatabaseTab() {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: isOwner
//           ? Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           const Icon(Icons.cloud_sync, size: 80, color: Colors.orange),
//           const SizedBox(height: 20),
//           const Text("Firebase Realtime DB (Owner Access)", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//           const SizedBox(height: 10),
//           const Text("Cloud database connected successfully. Driver logs and telemetry are live.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
//           const SizedBox(height: 30),
//           Container(
//             padding: const EdgeInsets.all(20),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(15),
//               boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 10)],
//             ),
//             child: Column(
//               children: [
//                 const Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text("Database Status:", style: TextStyle(fontWeight: FontWeight.bold)),
//                     Text("Online & Synced", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
//                   ],
//                 ),
//                 const Divider(height: 30),
//                 SizedBox(
//                   width: double.infinity,
//                   child: ElevatedButton.icon(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.red.shade600,
//                       padding: const EdgeInsets.symmetric(vertical: 12),
//                     ),
//                     icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
//                     label: const Text("Generate Final PDF Report (Firebase)", style: TextStyle(color: Colors.white, fontSize: 15)),
//                     onPressed: () {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         const SnackBar(content: Text("Downloading Report from Firebase Cloud...")),
//                       );
//                     },
//                   ),
//                 )
//               ],
//             ),
//           )
//         ],
//       )
//           : ListView( // Driver Mode: Real-time Local Trip & Analytics Logs
//         children: [
//           const SizedBox(height: 10),
//           const Icon(Icons.analytics, size: 50, color: Colors.blue),
//           const SizedBox(height: 10),
//           const Center(
//             child: Text(
//               "Driver Local Analytics & Logs",
//               style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             ),
//           ),
//           const SizedBox(height: 5),
//           const Center(
//             child: Text(
//               "Real-time session data stored on phone storage",
//               style: TextStyle(color: Colors.grey, fontSize: 12),
//             ),
//           ),
//           const SizedBox(height: 20),
//           Card(
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//             elevation: 2,
//             child: Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text("Current Active Trip Telemetry", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//                   const Divider(height: 20),
//                   ListTile(
//                     contentPadding: EdgeInsets.zero,
//                     leading: CircleAvatar(
//                       backgroundColor: Colors.blue.shade50,
//                       child: const Icon(Icons.timer, color: Colors.blue),
//                     ),
//                     title: const Text("Live Drive Status", style: TextStyle(fontWeight: FontWeight.bold)),
//                     subtitle: Text(isTripRunning ? "Trip is currently Running..." : "No active trip right now"),
//                     trailing: Text(
//                       isTripRunning ? "Active" : "Idle",
//                       style: TextStyle(color: isTripRunning ? Colors.green : Colors.grey, fontWeight: FontWeight.bold),
//                     ),
//                   ),
//                   const Divider(),
//                   ListTile(
//                     contentPadding: EdgeInsets.zero,
//                     leading: CircleAvatar(
//                       backgroundColor: Colors.orange.shade50,
//                       child: const Icon(Icons.warning_amber, color: Colors.orange),
//                     ),
//                     title: const Text("Total Drowsiness Alerts", style: TextStyle(fontWeight: FontWeight.bold)),
//                     subtitle: const Text("Recorded in current session"),
//                     trailing: Text(
//                       "$liveAlertCount Alerts",
//                       style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
//                     ),
//                   ),
//                   const Divider(),
//                   ListTile(
//                     contentPadding: EdgeInsets.zero,
//                     leading: CircleAvatar(
//                       backgroundColor: Colors.green.shade50,
//                       child: const Icon(Icons.security, color: Colors.green),
//                     ),
//                     title: const Text("Safety Compliance", style: TextStyle(fontWeight: FontWeight.bold)),
//                     subtitle: const Text("AI Eye Tracking Status"),
//                     trailing: const Text("Normal", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

  // OWNER MODE LIVE REALTIME DATABASE VIEW
  Widget _buildOwnerRealtimeDatabase() {
    final dbRef = FirebaseDatabase.instance.ref('trip_logs');

    return Column(
      children: [
        const Icon(Icons.cloud_done, size: 50, color: Colors.orange),
        const SizedBox(height: 6),
        const Text(
          "Firebase Realtime DB (Live Logs)",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const Text(
          "Live data synced from connected driver phones",
          style: TextStyle(color: Colors.grey, fontSize: 12),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: StreamBuilder<DatabaseEvent>(
            stream: dbRef.onValue,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final rawValue = snapshot.data?.snapshot.value;
              if (rawValue == null || rawValue is! Map) {
                return const Center(child: Text("Abhi koi trip data Realtime DB mein nahi hai."));
              }

              // final logs = >[];
              final logs = [];
              rawValue.forEach((key, value) {
              if (value is Map) {
              logs.add(Map<String, dynamic>.from(value));
              }
              });

              final reversedLogs = logs.reversed.toList();

              return ListView.builder(
              itemCount: reversedLogs.length,
              itemBuilder: (context, index) {
              final item = reversedLogs[index];
              final driver = item['driver'] ?? 'Driver';
              final duration = item['duration'] ?? '';
              final summary = item['tripSummary'] ?? '';
              final alerts = item['alerts'] ?? 0;
              final subtitleText = duration.toString().isNotEmpty
              ? "Duration: $duration"
                  : summary.toString();

              return Card(
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: ListTile(
              leading: const CircleAvatar(
              backgroundColor: Colors.orangeAccent,
              child: Icon(Icons.directions_car, color: Colors.white),
              ),
              title: Text(driver.toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(subtitleText),
              trailing: Text(
              "$alerts Alerts",
              style: TextStyle(
              color: (alerts is int && alerts > 0) ? Colors.red : Colors.green,
              fontWeight: FontWeight.bold,
              fontSize: 15,
              ),
              ),
              ),
              );
              },
              );
            },
          ),
        ),
      ],
    );
  }

  // 3. DATABASE TAB
  Widget _buildDatabaseTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: isOwner
          ? _buildOwnerRealtimeDatabase()
          : ListView(
        children: [
          const SizedBox(height: 10),
          const Icon(Icons.analytics, size: 50, color: Colors.blue),
          const SizedBox(height: 10),
          const Center(
            child: Text(
              "Driver Local Analytics & Logs",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 5),
          const Center(
            child: Text(
              "Real-time session data stored on phone storage",
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Current Active Trip Telemetry", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const Divider(height: 20),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue.shade50,
                      child: const Icon(Icons.timer, color: Colors.blue),
                    ),
                    title: const Text("Live Drive Status", style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(isTripRunning ? "Trip is currently Running..." : "No active trip right now"),
                    trailing: Text(
                      isTripRunning ? "Active" : "Idle",
                      style: TextStyle(color: isTripRunning ? Colors.green : Colors.grey, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: Colors.orange.shade50,
                      child: const Icon(Icons.warning_amber, color: Colors.orange),
                    ),
                    title: const Text("Total Drowsiness Alerts", style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text("Recorded in current session"),
                    trailing: Text(
                      "$liveAlertCount Alerts",
                      style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: Colors.green.shade50,
                      child: const Icon(Icons.security, color: Colors.green),
                    ),
                    title: const Text("Safety Compliance", style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text("AI Eye Tracking Status"),
                    trailing: const Text("Normal", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 4. SETTINGS TAB
  Widget _buildSettingsTab() {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        const Text("General Settings", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 15),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.refresh, color: Colors.blue),
                title: const Text("Restart App Engine"),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Engine Restarted!")));
                },
              ),
              const Divider(height: 0),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.orange),
                title: const Text("Reset All Local Data"),
                onTap: () {
                  setState(() { liveAlertCount = 0; });
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Data Wiped!")));
                },
              ),
              const Divider(height: 0),
              ListTile(
                leading: const Icon(Icons.exit_to_app, color: Colors.red),
                title: const Text("Close Application"),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("App Closed")));
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      _buildHomeTab(),
      _buildSafetyTab(),
      _buildDatabaseTab(),
      _buildSettingsTab(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text("Driver Eye Guard", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        actions: [
          Row(
            children: [
              Text(isOwner ? "Owner Mode" : "Driver Mode",
                  style: TextStyle(color: isOwner ? Colors.blue : Colors.grey, fontWeight: FontWeight.bold)),
              Switch(
                value: isOwner,
                activeColor: Colors.blue,
                onChanged: (value) {
                  _showOwnerLoginDialog(value);
                },
              ),
            ],
          )
        ],
      ),
      body: screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() { _currentIndex = index; });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.shield), label: "Safety"),
          BottomNavigationBarItem(icon: Icon(Icons.storage), label: "Database"),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Settings"),
        ],
      ),
    );
  }
}

class _StatusItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final bool isGreen;

  const _StatusItem({required this.icon, required this.title, required this.value, this.isGreen = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: isGreen ? Colors.green : Colors.grey.shade600, size: 28),
        const SizedBox(height: 5),
        Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isGreen ? Colors.green : Colors.black)),
      ],
    );
  }
}

class _WarningBadge extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Color textColor;

  const _WarningBadge({required this.title, required this.icon, required this.color, required this.textColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: textColor, size: 16),
          const SizedBox(width: 5),
          Text(title, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }
}

class SmartDriverApp extends StatelessWidget {
  const SmartDriverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Driver Eye Guard',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const HomeScreen(),
    );
  }
}


Future<void> pushTripToRealtimeDb({
  required String driverName,
  required String duration,
  required int alerts,
}) async {
  final ref = FirebaseDatabase.instance.ref('trip_logs').push();
  await ref.set({
    'driver': driverName,
    'duration': duration,
    'alerts': alerts,
    'timestamp': ServerValue.timestamp,
  });
}