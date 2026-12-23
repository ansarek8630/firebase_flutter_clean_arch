# VISUAL ACE SMS

VISUAL ACE SMS is a cross-platform sales management application built with Flutter and Firebase. It helps a small sales team record invoices, maintain customer and item data, view a live dashboard, and generate sales reports in **AED**.

The app uses clean architecture and a feature-first folder structure, so business rules, data access, and presentation code stay separate and easier to maintain.

## Features

- Email and password authentication
- Splash, login, registration, and profile screens
- Dashboard with month-to-date sales, gross profit, growth, top items, and trends
- Sales invoices with customer, item, quantity, pricing, and date selection
- Customer and item master management
- Sales reports grouped by customer, category, or brand
- Month, previous month, quarter, and year-to-date reporting periods
- AED currency formatting throughout the application
- Responsive layouts for mobile and desktop-sized screens

## Tech Stack

- Flutter
- Firebase Core, Authentication, and Cloud Firestore
- Riverpod
- GoRouter
- fpdart
- Equatable
- FL Chart
- Image Picker
- Google Fonts

## Project Structure

The code is organized around features:

```text
lib/
  core/
    router/
    theme/
    utils/
    widgets/
  features/
    auth/
    dashboard/
    invoice/
    masters/
    profile/
    report/
    sales/
    shell/
    splash/
```

Each feature is divided into:

- `domain`: entities, repositories, and use cases
- `data`: Firebase data sources, models, and repository implementations
- `presentation`: screens, widgets, controllers, and providers

Shared UI components and application configuration live in `lib/core`.

## Requirements

- Flutter SDK with Dart 3.12 or later
- A Firebase project
- Android, iOS, web, Windows, macOS, or Linux support configured as needed

## Firebase Setup

The repository includes Firebase configuration files for the platforms that have already been configured. To connect the app to your own Firebase project:

1. Create or open a Firebase project.
2. Enable Email/Password authentication.
3. Create a Cloud Firestore database.
4. Add each target platform to the Firebase project.
5. Install the FlutterFire CLI:

   ```bash
   dart pub global activate flutterfire_cli
   ```

6. Generate a new configuration for the app:

   ```bash
   flutterfire configure
   ```

7. Apply appropriate Firestore security rules before publishing the app.

## Getting Started

From the project root:

```bash
flutter pub get
flutter run
```

To choose a specific device:

```bash
flutter devices
flutter run -d <device_id>
```

## Testing

Run the complete test suite:

```bash
flutter test
```

Run static analysis:

```bash
flutter analyze
```

## Build

Examples:

```bash
flutter build apk
flutter build web
```

Use additional platform-specific signing and configuration before creating production builds for iOS or app stores.

## Currency

All monetary values are presented in UAE dirhams using the `AED` currency code.

## Development Notes

- Keep feature-specific code inside the corresponding feature folder.
- Add shared UI or utilities to `lib/core` only when more than one feature uses them.
- Use Riverpod providers for reactive presentation state.
- Keep Firestore access behind repository interfaces.
- Apply and test Firestore rules so users can access only authorized records.
