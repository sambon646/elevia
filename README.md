# ELEVIA

A premium mobile application for coaching and meditation, built with Flutter and Firebase.

## Features

- User authentication (Email/Password and Google Sign-In)
- Onboarding with interest selection
- Dashboard with Coach AI, Live Sessions, Programs, and Calendar
- Programs page with training packs
- Coach AI chat interface
- Meditations with YouTube integration
- User profile with legal documents

## Setup

1. Install Flutter: https://flutter.dev/docs/get-started/install

2. Clone or download the project.

3. Install dependencies:
   ```
   flutter pub get
   ```

4. Firebase Setup:
   - Create a Firebase project at https://console.firebase.google.com/
   - Enable Authentication (Email/Password and Google)
   - Enable Firestore Database
   - Enable Storage
   - For Android: Download google-services.json and place in android/app/
   - For iOS: Download GoogleService-Info.plist and place in ios/Runner/

5. Configure Flutter Native Splash:
   - Add splash image to assets/images/splash.png
   - Run: flutter pub run flutter_native_splash:create

6. Run the app:
   ```
   flutter run
   ```

## Project Structure

- lib/
  - main.dart: App entry point with routing
  - screens/: All screen widgets
  - widgets/: Reusable widgets
  - providers/: Riverpod state providers
  - services/: Firebase and other services
  - models/: Data models

## Dependencies

- Firebase Core, Auth, Firestore, Storage
- Google Sign-In
- Riverpod for state management
- Go Router for navigation
- YouTube Player Flutter
- Flutter Native Splash
