# 🎬 Movies App

A Flutter movie discovery app for browsing, searching, and saving movies. Explore titles by genre, open movie details, and keep a personal watch list and viewing history.

---

## 🎥 Demo

<video src="https://raw.githubusercontent.com/Nada-R-E/movies-app/main/assets/demo/demo.mp4" controls width="100%"></video>`r`n`r`n[Open or download the demo](assets/demo/demo.mp4)

---

## ✨ Features

- Browse movies by genre
- Search movies by title
- View movie details, cast, screenshots, and similar titles
- Create an account, sign in, and reset a password with Firebase Authentication
- Save and remove movies from a personal watch list
- Keep a local history of recently viewed movies
- Responsive layouts for different screen sizes

---

## 🖥️ Screens

- Splash and onboarding
- Login, register, and forgot password
- Home, search, and browse tabs
- Movie details
- Profile, watch list, and history
- Update profile

---

## 🧰 Built With

- Flutter and Dart
- Cubit with `flutter_bloc` for screen state
- Clean Architecture layers with repositories and use cases
- Firebase Authentication
- Dio for API requests
- GetIt for dependency injection
- Shared Preferences for local movie history and watch list fallback

---

## 🔌 APIs and Design

Movie data comes from the YTS API. Firebase handles authentication, while the watch list uses the movie API when an API session is available and keeps a local copy on the device. Viewing history is stored locally.

---

## 🚀 Run Locally

1. Install the Flutter SDK and configure Firebase for the project.
2. Get the project dependencies:

   ```bash
   flutter pub get
   ```

3. Run the app on an emulator or connected device:

   ```bash
   flutter run
   ```

For Firebase setup, use the project’s `lib/firebase_options.dart` and verify that the Firebase app configuration matches your Firebase project.

---

## 📂 Project Structure

```text
lib/
├── api/          # API services, request and response models
├── core/         # Networking and error handling
├── data/         # Repository implementations and local movie storage
├── domin/        # Entities, repository contracts, and use cases
├── screens/      # App screens and screen layouts
├── viewmodels/   # Cubits and screen state
└── widgets/      # Shared UI components
```




