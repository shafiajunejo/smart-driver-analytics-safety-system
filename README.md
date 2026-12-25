# Smart Driver Analytics & Safety System (Driver Eye Guard)

An end-to-end Android mobile application built with **Flutter & Dart** that monitors driver eye closure in real time using **Google ML Kit**, triggers instant audio-visual drowsiness alerts, stores offline trip analytics, and syncs live trip logs to **Firebase Realtime Database** for fleet supervision.

---

## App Screenshots
![Home](screenshots/home.jpg)
![Detection](screenshots/detection.jpg)
![Analytics](screenshots/analytics.jpg)
![Owner Mode](screenshots/owner_mode.jpg)

---

## Key Features[google-services.json](android/app/google-services.json)[google-services.json](android/app/google-services.json)
* **Real-Time Eye-Closure Detection:** Uses the front camera and Google ML Kit Face Detection to track eye-open probability on-device.
* **2000 ms Smart Alert Threshold:** Triggers a looping audio alarm (`alarm.mp3`) and high-visibility red warning banner only when both eyes stay closed (`< 0.3`) for **2000 ms**, avoiding false alarms from normal blinking.
* **Dual-Layer Data Storage:** Saves trip history locally via `SharedPreferences` for offline access and pushes completed trips (`driver`, `duration`, `alerts`, `timestamp`) to Firebase Realtime Database (`trip_logs`).
* **Live Owner Mode Dashboard:** Password-protected supervisor view powered by Flutter `StreamBuilder` to monitor incoming trip logs and alert counts across devices in real time.

---

## Tech Stack
* **Framework & Language:** Flutter, Dart
* **Computer Vision:** `google_mlkit_face_detection`
* **Camera & Audio:** `camera`, `audioplayers`
* **Local Persistence:** `shared_preferences`
* **Cloud Backend:** Firebase Core, Firebase Realtime Database

---

## Installation & Setup Guide

### 1. Prerequisites
* Flutter SDK & Dart SDK installed
* Android Studio with Android SDK (API Level 21+)
* Physical Android smartphone with USB Debugging enabled
* A Firebase project with **Realtime Database** enabled

### 2. Clone & Install Dependencies
```bash
git clone [https://github.com/YOUR-USERNAME/smart-driver-analytics-safety-system.git](https://github.com/YOUR-USERNAME/smart-driver-analytics-safety-system.git)
cd smart-driver-analytics-safety-system
flutter pub get
```
