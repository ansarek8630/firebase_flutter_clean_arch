# Stack Wave SMS

Stack Wave SMS is a Flutter sales-management app for maintaining item and customer records, preparing invoices, and reviewing sales and gross-profit performance. It uses Firebase Authentication and Cloud Firestore, and displays monetary values in AED.

## What the app does

- Lets users create an account or sign in with email and password.
- Maintains a profile with a name, mobile number, email, and optional photo.
- Stores item and customer master records.
- Creates, finds, edits, and deletes sales invoices.
- Calculates configurable VAT on invoices and quotations (new documents default to 5%).
- Records partial and full invoice payments and shows outstanding balances.
- Tracks optional item stock and blocks sales that would take tracked stock below zero.
- Shares and prints invoice PDFs.
- Caches invoice summaries and opened invoices locally with Hive for offline viewing.
- Shows month-to-date sales, gross profit, growth, top items, and trends on the dashboard.
- Groups sales reports by customer, category, or brand, with date-period and item search filters.

## Technology

- Flutter and Dart
- Firebase Core, Firebase Authentication, and Cloud Firestore
- Riverpod for state management
- Hive for local invoice caching
- GoRouter for navigation
- PDF generation and system print/share
- fpdart and Equatable
- FL Chart, Image Picker, and Google Fonts

## Project layout

```text
lib/
  core/                         # Shared routing, theme, errors, utilities, widgets
  features/
    auth/                       # Registration, login, and sign-out
    dashboard/                  # Sales summary and charts
    invoice/                    # Invoice entry and invoice navigation
    masters/                    # Customer and item records
    profile/                    # Account details and profile editing
    report/                     # Grouped sales reports
    sales/                      # Sales data source, repository, and entities
    shell/                      # Main navigation shell
    splash/                     # App startup and auth check
```

Features use clean architecture boundaries:

- `domain/` holds business entities, repository contracts, and use cases.
- `data/` holds Firebase data sources, models, and repository implementations.
- `presentation/` holds pages, widgets, providers, and controllers.
- `core/` holds code shared across features; feature-specific code stays with its feature.

## Requirements

- Flutter SDK and the Dart version specified in `pubspec.yaml`
- A Firebase project configured for the platforms you want to run
- Android Studio, Xcode, or another platform toolchain as required by your target

## Set up Firebase

1. Create a Firebase project (or use a development project).
2. In Firebase Authentication, enable the **Email/Password** sign-in provider.
3. Create a Cloud Firestore database.
4. Register your app's Android, iOS, web, or other target platforms in Firebase.
5. From the project root, install the FlutterFire CLI if it is not already installed:

   ```bash
   dart pub global activate flutterfire_cli
   ```

6. Generate platform configuration:

   ```bash
   flutterfire configure
   ```

7. Review the generated `lib/firebase_options.dart` and platform-specific Firebase configuration files. Do not replace project configuration with another project's files by accident.
8. Configure Firestore security rules for your intended access model before sharing or deploying the app. Firebase client configuration is not a substitute for database security rules.

The app reads and writes these Firestore collections:

| Collection | Used for |
| --- | --- |
| `users` | User profile fields and registration details |
| `item-master` | Item codes, descriptions, units, costs, prices, brands, suppliers, and optional photos |
| `customer-master` | Customer details and categories |
| `sales_headers` | Invoice headers |
| `sales_details` | Invoice lines |
| `sales_payments` | Payment records linked to invoices |
| `counters` | Invoice number sequencing |

Collection names and document fields are used by the app's data sources. If you change them, update and test those data sources too.

## Install and run

Run these commands from the repository root:

```bash
flutter pub get
flutter devices
flutter run
```

To select a particular device:

```bash
flutter run -d <device_id>
```

For web development, if web is configured in your Firebase project:

```bash
flutter run -d chrome
```

## First run: create your own account

There is **no shared demo account or default password** in the project. Anyone who can access the registration page can create an account when Email/Password is enabled in the connected Firebase project.

1. Start the app and choose **Register** on the sign-in page.
2. Enter your name, mobile number, email address, and a password of at least six characters.
3. Submit the form. The account is created in Firebase Authentication and the user details are saved to the `users` collection.
4. The app opens the dashboard after successful registration. For later sessions, use the same email and password on the sign-in page.
5. Use the profile icon to review or edit your name, mobile number, and profile photo.

Use your own local or Firebase Emulator credentials while developing. Keep this blank template for your own notes; do not put real passwords in this repository, screenshots, issue reports, or commits:

```text
Local development account
Email:    __________________________________
Password: __________________________________
```

> **Access-control warning:** Public registration means account creation is open to people who can reach the app. Authentication establishes who signed in; it does not by itself restrict access to sales data. Configure and test Firestore security rules for all collections, including `sales_payments` and stock updates to `item-master`, plus any required staff approval or role-based access before using real business data.

## Typical app workflow

### Prepare master records

1. Open **Masters**.
2. Under **Item Master**, add an item code, description, unit, cost, sales price, and any relevant brand, supplier, or photo.
   Enable **Track inventory** and set the opening quantity and low-stock threshold for items you want the app to track.
3. Under **Customer Master**, add a customer code, name, category, and contact details.
4. Save the records. The invoice screen uses the live master data.

### Create and manage invoices

1. Open **Invoice** and choose **Add**.
2. Select the invoice date and customer.
3. Add item lines, enter quantities and prices, and check the totals.
4. Set the VAT rate for this document (new documents default to 5%).
5. Save the invoice. The app assigns a number using the invoice counter.
6. Use invoice navigation, search, or list actions to find saved invoices.
7. Tap the round actions button at the bottom right of a saved invoice, then choose the payment, share, or print icon.
8. Record a partial or full payment. Paid invoices cannot be deleted, preserving payment history.
9. Choose **Edit** to update an invoice, **Cancel** to discard edits, or **Delete** to remove it.

Tracked inventory is adjusted in the same Firestore transaction as invoice saves and deletions. Quotations do not affect stock. Items without inventory tracking keep the existing behavior.

Invoice summaries and previously opened invoice details are cached on-device with Hive. Firestore remains the authoritative data store; the Hive cache supports offline viewing and does not provide offline invoice creation or synchronization.

### Review performance

- Open **Dashboard** for current month sales, gross profit, margin, growth, top item, and sales trends.
- Open **Report** to group results by customer, category, or brand. Select a period and optionally search by item code or description.
- Report amounts use AED. Gross profit is sales amount minus total cost.

### Sign out

Open **Profile** and choose **Log Out**. The app returns to the sign-in flow.

## Development workflow

1. **Get the code and dependencies**

   ```bash
   flutter pub get
   ```

2. **Configure a development Firebase project.** Enable Email/Password, create Firestore, configure platform files, and use test data rather than production records.
3. **Run the app** on an emulator or device:

   ```bash
   flutter run
   ```

4. **Make changes in the right layer.** Keep UI and state in the feature's `presentation/`, business rules in `domain/`, and Firebase implementation in `data/`. Place genuinely reusable components in `core/`.
5. **Validate changes before sharing:**

   ```bash
   dart format lib test
   flutter analyze
   flutter test
   ```

6. **Build for a target platform** after its signing and release configuration is complete:

   ```bash
   flutter build apk
   flutter build web
   ```

   iOS and store releases also require platform-specific signing, identifiers, and release setup.

## Troubleshooting

- **Firebase initialization errors:** Check that `flutterfire configure` has been run for the target platform and that its Firebase app matches the project you intend to use.
- **Registration or sign-in fails:** Confirm Email/Password is enabled and check the error shown by Firebase.
- **Firestore permission errors:** Review Firestore rules for the signed-in user and the collections listed above. Do not solve permission problems by deploying unrestricted production rules.
- **No invoices appear in reports:** Reports read `sales_headers` and `sales_details`; verify that invoice data exists and is readable under your rules.
- **Profile has no mobile number:** Newer profile edits store `mobileNumber`; registration records may use `mobile`. The app accepts either field when loading a profile.

## Tests and analysis

```bash
flutter analyze
flutter test
```

## Currency

Monetary values are displayed in UAE dirhams with the `AED` currency code.
