## Author

Mohamad Yazbak

# MyFinances – Sprint 01

MyFinances is an Android personal finance application built with Flutter and Firebase. It helps users organize financial spaces and view their financial position.

## Sprint 01 Features

### PRD 01 – Authentication
- Email and password sign-in.
- Google sign-in.
- Account registration.
- Password recovery.

### PRD 02 – Financial Space Management
- Create and select financial spaces.
- Rename financial spaces.
- Delete financial spaces.
- Restore deleted spaces within 30 days.

### PRD 03 – Themes and Appearance
- Light, Dark, Warm and Lavender themes.
- Application-wide theme switching.
- Persistent appearance preferences.

### PRD 04 – Account Management
- Account settings.
- Identity verification.
- Sign out.
- Account deactivation and restoration within 30 days.

### PRD 05 – Financial Overview
- Total Balance.
- Monthly Income.
- Used Money.
- Net Wealth Change.

New financial spaces start with zero balances. The financial overview reads existing financial records.

## Running the Application

### Requirements

- Flutter SDK and Dart.
- Android SDK.
- Android emulator or Android device.
- Firebase CLI.
- FlutterFire CLI.

### Installation

Clone the repository:

```powershell
git clone https://github.com/xNuttyKirito/MyFinances-Academic.git
cd MyFinances-Academic
```

For an independent installation, create a Firebase project, enable Email/Password and Google authentication, and create a Cloud Firestore database.

Register the Android package `com.myfinances.academic` and add the SHA-1 and SHA-256 fingerprints of your signing certificate.

If the Firebase configuration files are not supplied, generate them using your Firebase project ID:

```powershell
dart pub global activate flutterfire_cli
dart pub global run flutterfire_cli:flutterfire configure --project=YOUR_PROJECT_ID --platforms=android --android-package-name=com.myfinances.academic --yes
firebase.cmd deploy --only firestore:rules --project YOUR_PROJECT_ID
```

Start the Android emulator and run:

```powershell
flutter pub get
flutter run
```

## Product Requirements Documents

All five Sprint 01 PRDs are available in the `docs/` directory.
