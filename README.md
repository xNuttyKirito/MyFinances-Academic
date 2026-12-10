# MyFinances – Sprint 01

MyFinances is an Android personal finance application built with Flutter and Firebase. It helps users organize financial spaces and view their financial position.

## Sprint 01 features

- Authentication: email/password registration and sign-in, Google sign-in, password recovery.
- Financial spaces and account management: create, select, rename, delete and restore spaces, change appearance, and deactivate or restore an account.
- Financial overview: total balance, current-month income, used money and net wealth change.

New spaces start with zero balances. The overview reads existing records; entering financial records is outside this sprint.

## Running the application

Requirements: Flutter SDK (Dart compatible with the version in pubspec.yaml), Android SDK, an Android emulator or device, Firebase CLI and FlutterFire CLI.

Clone the repository:

```powershell
git clone https://github.com/xNuttyKirito/MyFinances-Academic.git
cd MyFinances-Academic
```

For an independent installation, create a Firebase project, enable Email/Password and Google authentication, and create a Cloud Firestore database. Register Android package `com.myfinances.academic` and add the SHA-1 and SHA-256 fingerprints of your signing certificate.

If Firebase configuration files are not supplied, generate them using your project ID:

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

## PRDs

The three Sprint 01 product requirements documents are in the `docs/` directory.
