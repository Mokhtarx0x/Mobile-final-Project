# Smart Campus App

A production-ready Flutter & Firebase mobile application built with a clean service-layered architecture, Material 3 Light & Dark themes, accessible font-scaling layouts, and full offline class schedule persistence.

---

## Features & Architecture

1. **Flutter UI & Navigation (6 Screens)**
   - `LoginScreen` & `RegisterScreen` with inline validation, button loading states, and accessible error banners.
   - `MainShell` using a persistent Material 3 `NavigationBar` and `IndexedStack` hosting:
     - `HomeScreen` (Live Campus Announcements)
     - `ScheduleScreen` (100% Offline Class Schedule)
     - `CampusInfoScreen` (Live Campus Weather & Campus Directory)
     - `ProfileScreen` (User Profile, Avatar Fallback & Dark Mode Toggle)
   - High-contrast Light & Dark Material 3 themes (`lib/theme/app_theme.dart`) without fixed-height text containers so enlarged system fonts never clip or trigger `RenderFlex` overflow.

2. **Firebase Authentication (`lib/services/auth_service.dart`)**
   - Email/password sign-in, registration, and sign-out.
   - Automatic session persistence across app restarts via `FirebaseAuth.instance.authStateChanges()` inside `_AuthGate`.
   - User-friendly error mapping for `wrong-password`, `invalid-credential`, `email-already-in-use`, `weak-password`, `invalid-email`, `network-request-failed`, and more.

3. **Cloud Firestore — User Profile (`lib/services/firestore_service.dart`)**
   - Registration creates `users/{uid}` with `name`, `email`, `photoUrl`, and `createdAt` (`FieldValue.serverTimestamp()`).
   - `UserAvatar` renders `Image.network` from `photoUrl` (no Firebase Storage uploads) with an automatic styled initials `CircleAvatar` fallback when `photoUrl` is empty or fails to load.
   - `ProfileScreen` streams live profile updates and allows editing `name` and `photoUrl`.

4. **Firebase Realtime Database — Live Announcements (`lib/services/realtime_db_service.dart`)**
   - Stores announcements (`title`, `body`, `timestamp`) under `/announcements`.
   - Live `onValue` + `StreamBuilder` updates the UI instantaneously when announcements are added, edited, or deleted from the app or the Firebase Console.

5. **Offline Class Schedule & Settings (`lib/services/schedule_service.dart`, `lib/services/preferences_service.dart`)**
   - Stores class schedule items (`courseName`, `day`, `time`, `room`) locally in a typed Hive box using a manual `ScheduleItemAdapter` (zero `build_runner` step required).
   - Full Add, Edit, and Delete CRUD works 100% offline in Airplane Mode.
   - Persists Dark Mode via `SharedPreferences` and restores it on restart.

6. **External REST API — Live Campus Weather (`lib/services/weather_service.dart`)**
   - Fetches live weather for campus coordinates from the public [Open-Meteo API](https://open-meteo.com/) using `http`.
   - Parses JSON into strongly typed `CampusWeather` with loading spinner and offline/failure retry view.

---

## Project Structure

```text
lib/
├── main.dart
├── firebase_options.dart          # Replace with `flutterfire configure`
├── models/
│   ├── announcement.dart
│   ├── campus_weather.dart
│   ├── schedule_item.dart         # Includes manual Hive TypeAdapter
│   └── user_profile.dart
├── services/
│   ├── auth_service.dart
│   ├── firestore_service.dart
│   ├── preferences_service.dart
│   ├── realtime_db_service.dart
│   ├── schedule_service.dart
│   └── weather_service.dart
├── theme/
│   └── app_theme.dart
├── widgets/
│   ├── error_banner.dart
│   └── user_avatar.dart
└── screens/
    ├── login_screen.dart
    ├── register_screen.dart
    ├── main_shell.dart
    ├── home_screen.dart
    ├── schedule_screen.dart
    ├── campus_info_screen.dart
    └── profile_screen.dart
```

---

## Setup Instructions

1. **Ensure platform folders exist** (if cloning source-only, generate `android/` & `ios/`):
   ```bash
   flutter create . --project-name smart_campus_app
   flutter pub get
   ```

2. **Configure Firebase (`firebase_options.dart`)**:
   - Create a Firebase project in the Firebase Console.
   - Enable **Email/Password** under **Authentication → Sign-in method**.
   - Create a **Cloud Firestore** database and a **Realtime Database**.
   - Run the FlutterFire CLI to overwrite the placeholder `lib/firebase_options.dart`:
     ```bash
     dart pub global activate flutterfire_cli
     flutterfire configure
     ```

3. **Recommended Firebase Security Rules (Development / Demo)**:
   - **Cloud Firestore**:
     ```javascript
     rules_version = '2';
     service cloud.firestore {
       match /databases/{database}/documents {
         match /users/{userId} {
           allow read, write: if request.auth != null && request.auth.uid == userId;
         }
       }
     }
     ```
   - **Realtime Database**:
     ```json
     {
       "rules": {
         "announcements": {
           ".read": "auth != null",
           ".write": "auth != null"
         }
       }
     }
     ```

4. **Run the app & tests**:
   ```bash
   flutter test
   flutter run
   ```
