# CareCampus — Mental Wellness Platform

A dedicated cross-platform mental wellness application for higher education students, built with **Flutter**, **Firebase**, and the **Gemini API**.

CareCampus connects students, campus counsellors, and administrators in one privacy-aware ecosystem — offering an AI wellness assistant, clinically grounded self-assessments, confidential counsellor booking, an anonymous peer-support forum, and curated self-help resources.

---

## Key Features

### Student Portal
- **AI Wellness Chatbot** — Conversational support powered by `google_generative_ai` (Gemini) with automated distress & crisis detection, smart counsellor matching, breathing/resource prompts, and an intelligent offline fallback.
- **Self-Assessment Screenings** — Interactive **PHQ-9**, **GAD-7**, and **GHQ-12** questionnaires with automatic scoring, severity classification, and personalized next-step recommendations.
- **Counsellor Booking** — Schedule appointments with campus counsellors with optional anonymous/pseudonymous booking support and real-time status tracking.
- **Anonymous Peer Forum** — Safe, moderated student community space for sharing experiences and encouragement without exposing personal identity.
- **Wellness Resource Hub** — Curated library of mental health videos, audio guides, and PDFs.

### Counsellor Portal
- **Appointment Requests** — Review pending student requests, accept or reject bookings, and schedule session times.
- **Session History** — Manage completed sessions and record session notes.
- **Manage Wellness Resources** — Publish and maintain videos, audio, and PDF resources for students.

### Admin Dashboard
- **User Management** — Register and manage Student and Counsellor accounts.
- **Forum Moderation** — Review and remove inappropriate community posts and issue administrative alerts.
- **Mental Health & Chatbot Analytics** — View aggregated PHQ-9 / GAD-7 / GHQ-12 trends, counselling logs, and AI chatbot risk-pattern reports.

---

## Tech Stack

- **Frontend:** Flutter (Dart SDK `>=3.0.0 <4.0.0`), Material Design, Google Fonts, Provider
- **Backend & Auth:** Firebase Core, Firebase Auth, Cloud Firestore (`firestore.rules` & `firestore.indexes.json`)
- **AI Integration:** Google Generative AI (`google_generative_ai`)
- **Local & Offline Mode:** Built-in mock/local mode (`AppConfig.useFirebase = false`) backed by `SharedPreferences`
- **Target Platforms:** Android, Web, Windows

---

## Project Structure

```text
lib/
├── config.dart                  # Firebase toggle & Gemini --dart-define config
├── firebase_options.dart        # FlutterFire configuration (Android & Web)
├── main.dart                    # App entry point & role-based routing
├── seed_firebase.dart           # Firebase seeding utility
├── models/                      # User, Appointment, Assessment, Post, Resource, ChatbotSession
├── screens/
│   ├── auth/                    # Login screen
│   ├── student/                 # Dashboard, AI Chatbot, Assessments, Booking, Forum, Resources
│   ├── counsellor/              # Dashboard, Requests, Session History, Manage Resources
│   └── admin/                   # Dashboard, Users, Forum Moderation, Analytics, Reports
├── services/                    # Auth, Database (Firebase & Mock), Gemini AI service
├── utils/                       # Theme (Light/Dark), Security, Validators, Alerts, URL helper
└── widgets/                     # Shared dialogs (Profile, Logout confirmation)
```

---

## Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart `>=3.0.0 <4.0.0`)
- A Firebase project (optional if running in offline mock mode)
- A Gemini API key (optional — can also be entered in-app or omitted for local fallback)

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Run the App

**Using `--dart-define` directly:**
```bash
flutter run --dart-define=GEMINI_API_KEY=your_gemini_api_key --dart-define=GEMINI_MODEL=gemini-3.5-flash-lite
```

**Or using the included build scripts with a `.env` file:**
Create a `.env` file in the project root:
```env
GEMINI_API_KEY=your_gemini_api_key
GEMINI_MODEL=gemini-3.5-flash-lite
```
Then run:
- **Windows (PowerShell):**
  ```powershell
  .\build.ps1 run
  ```
- **Linux / macOS:**
  ```bash
  ./build.sh run
  ```

### 3. Firebase vs. Offline Mode
In `lib/config.dart`, set `AppConfig.useFirebase`:
- `true` — Connects to Firebase Auth & Cloud Firestore (`firebase_options.dart`). You can seed demo accounts in Firebase using `seed_users.ps1`.
- `false` — Runs completely offline with in-memory & `SharedPreferences` storage and pre-seeded demo users.

### 4. Run Tests
```bash
flutter test
```
