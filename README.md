# Firebase Chat Application

Flutter chat application using Firebase Authentication, Firebase Realtime Database, and Cloud Firestore with Provider state management.

## Overview

- Email/password registration and login
- One‑to‑one real‑time chat
- User profiles and user selection for starting chats
- Modern Material UI with validation and loading states

## Tech Stack

- Flutter (Dart)
- Firebase Authentication
- Firebase Realtime Database (conversations and messages)
- Cloud Firestore (user profiles)
- Provider (state management)

## Project Structure

MVC design**

```text
lib/
├── main.dart
├── firebase_options.dart
├── models/
│   ├── user_model.dart
│   ├── message_model.dart
│   └── conversation_model.dart
├── controllers/
│   ├── auth_provider.dart
│   ├── realtime_db_provider.dart
│   └── firestore_provider.dart
└── views/
    └── screens/
        ├── login_screen.dart
        ├── register_screen.dart
        ├── new_home_screen.dart
        ├── select_user_screen.dart
        ├── chat_screen.dart
        └── profile_screen.dart
```

## Setup

1. Install dependencies:
   ```bash
   flutter pub get
   ```
2. Ensure Firebase is configured (Android `google-services.json`, `lib/firebase_options.dart` already present).
3. Run the app:
   ```bash
   flutter run
   ```

## Basic Usage

1. Register a new account with display name, email, and password.
2. Log in with your credentials to reach the home (conversations) screen.
3. Start a new chat with the + button, choose a user, and exchange messages in real time.
4. Open the menu on the home screen to view your profile or log out.
