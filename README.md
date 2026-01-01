# module

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

---

## Real-time Location Tracker

This sample app demonstrates real-time location tracking on Google Maps.

### Features
- Requests location permission at runtime
- Shows a moving user marker updated in real-time
- Draws a polyline that follows the user's path
- Start/Stop tracking controls
- Camera auto-follows the user

### Setup
1. Add a Google Maps API key for Android:
   - Edit `android/app/src/main/AndroidManifest.xml` and replace `YOUR_API_KEY_HERE` with your API key in the `com.google.android.geo.API_KEY` meta-data.
2. For iOS, either add the API key programmatically in `ios/Runner/AppDelegate.swift` (uncomment and set `GMSServices.provideAPIKey("YOUR_API_KEY_HERE")`) or follow Google Maps iOS setup docs.
3. Ensure `NSLocationWhenInUseUsageDescription` is present in `ios/Runner/Info.plist` (already added).

### Run
- flutter pub get
- flutter run

### Notes
- If the user denies permission, the app shows a prompt and stops tracking.
- If GPS is disabled, the app shows an alert requesting the user to enable location services.

Enjoy testing the real-time location tracker!

