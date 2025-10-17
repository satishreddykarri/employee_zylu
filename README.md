# Employee Zylu

Flutter app to manage employees with Firebase Cloud Firestore. Flags active employees with tenure > 5 years in green.

## Prerequisites
- Flutter 3.29+
- Enable Windows Developer Mode (for plugins):
  - Press Win+R and run: `start ms-settings:developers`
  - Turn on "Developer Mode"
- Firebase project (Firestore enabled)

## Setup
1. Install deps:
   - `flutter pub get`
2. Web support (optional):
   - `flutter config --enable-web`
3. Firebase config options:
   - EITHER run: `dart pub global activate flutterfire_cli` then `flutterfire configure`
   - OR provide values to `lib/firebase_options.dart` (apiKey, appId, projectId, etc.) and add platform-specific files if desired.
4. Firestore security rules: allow read/write for authenticated users or as per your policy.

## Data Model
Collection: `employees`
- `name`: string
- `dateOfJoining`: number (millisecondsSinceEpoch UTC)
- `isActive`: bool
- `role` (optional): string
- `department` (optional): string

## Run
- Android/iOS: `flutter run`
- Web: `flutter run -d chrome`
- Windows/macOS/Linux: `flutter run -d windows|macos|linux`

## Notes
- Green highlight = `isActive == true` AND `dateOfJoining` more than 5 years ago.
- Add/edit/delete supported via UI; swipe to delete on list rows.
