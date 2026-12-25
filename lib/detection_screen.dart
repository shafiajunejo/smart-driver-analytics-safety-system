import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart';
import 'package:firebase_database/firebase_database.dart';

class DetectionScreen extends StatefulWidget {
  final CameraDescription camera;
  const DetectionScreen({super.key, required this.camera});

  @override
  State<DetectionScreen> createState() => _DetectionScreenState();
}

class _DetectionScreenState extends State<DetectionScreen> {
  late CameraController _controller;


  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableClassification: true,
      enableTracking: true,
    ),
  );

  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isDetecting = false;
  bool _isAlarmPlaying = false;
  int _alertCount = 0;
  DateTime? _eyesClosedStartTime;

  @override
  void initState() {
    super.initState();
    _startCamera();
  }

  void _startCamera() async {
    _controller = CameraController(
      widget.camera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid ? ImageFormatGroup.nv21 : ImageFormatGroup.bgra8888,
    );

    await _controller.initialize();


    _controller.startImageStream((CameraImage image) async {
      if (_isDetecting) return;
      _isDetecting = true;
      await _processImage(image);
      _isDetecting = false;
    });
    setState(() {});
  }

  Future<void> _processImage(CameraImage image) async {

    final WriteBuffer allBytes = WriteBuffer();
    for (final Plane plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    final inputImage = InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: InputImageRotation.rotation270deg,
        format: Platform.isAndroid ? InputImageFormat.nv21 : InputImageFormat.bgra8888,
        bytesPerRow: image.planes[0].bytesPerRow,
      ),
    );


    try {
      final faces = await _faceDetector.processImage(inputImage);
      bool areEyesClosed = false;

      for (Face face in faces) {

        if (face.leftEyeOpenProbability != null && face.rightEyeOpenProbability != null) {
          if (face.leftEyeOpenProbability! < 0.3 && face.rightEyeOpenProbability! < 0.3) {
            areEyesClosed = true;
          }
        }
      }


      if (areEyesClosed) {
        _eyesClosedStartTime ??= DateTime.now();


        // if (DateTime.now().difference(_eyesClosedStartTime!).inSeconds >= 2)
         final elapsedMs = DateTime.now().difference(_eyesClosedStartTime!).inMilliseconds;
          if (elapsedMs >= 2000)
        {
          if (!_isAlarmPlaying) {
            _audioPlayer.setReleaseMode(ReleaseMode.loop);
            _audioPlayer.play(AssetSource('alarm.mp3'));
            setState(() { _isAlarmPlaying = true; });
          }
        }
      } else {

        if (_isAlarmPlaying) {
          _audioPlayer.stop();
          setState(() { _isAlarmPlaying = false; });
          _alertCount++;
          liveAlertCount = _alertCount;
        }
        _eyesClosedStartTime = null;
      }
    } catch (e) {
      print("AI Error: $e");
    }
  }

  // Future<void> _stopTrip() async {
  //
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   List<String> logs = prefs.getStringList('trip_logs') ?? [];
  //   logs.add("Trip Date: ${DateTime.now().toString().substring(0,16)} | Alerts: $_alertCount");
  //   await prefs.setStringList('trip_logs', logs);
  //
  //
  //   _audioPlayer.stop();
  //   _controller.stopImageStream();
  //   _faceDetector.close();
  //   _controller.dispose();
  //   if (mounted) Navigator.pop(context);
  // }

  Future<void> _stopTrip() async {
    // 1. Local SharedPreferences mein save (pehle wala)
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> logs = prefs.getStringList('trip_logs') ?? [];
    String tripSummary = "Trip Date: ${DateTime.now().toString().substring(0, 16)} | Alerts: $_alertCount";
    logs.add(tripSummary);
    await prefs.setStringList('trip_logs', logs);

    // 2. Firebase Realtime Database mein live push karna
    try {
      await FirebaseDatabase.instance.ref('trip_logs').push().set({
        'driver': 'Driver Device', // Dusre phone ke liye 'Driver Device 2' kar dein
        'tripSummary': tripSummary,
        'alerts': _alertCount,
        'timestamp': ServerValue.timestamp,
      });
    } catch (e) {
      print("Firebase push error: $e");
    }

    _audioPlayer.stop();
    await _controller.stopImageStream();
    await _faceDetector.close();
    await _controller.dispose();
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) return const Center(child: CircularProgressIndicator());
    return Scaffold(
      body: Stack(
        children: [

          SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: CameraPreview(_controller),
          ),


          if (_isAlarmPlaying)
            Positioned(
              top: 80,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(10)),
                child: const Text(
                    "DROWSINESS ALERT! WAKE UP!",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)
                ),
              ),
            ),

          // Stop Button
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, padding: const EdgeInsets.all(20)),
              onPressed: _stopTrip,
              child: const Text("Stop Trip", style: TextStyle(fontSize: 20, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}