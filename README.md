# AquaPure Water Purifier E-Commerce Platform

A full-stack **Flutter + Dart + Firebase** e-commerce, dealer portal, and service management platform for water purifiers, filters, and commercial RO plants.

## Architecture

- **`aquapure_app/`** — Flutter Android application for **Customers** and **Dealers** (Material 3, Provider, GoRouter, Razorpay, OpenStreetMap `flutter_map`, `geolocator`, FCM + local notifications).
- **`aquapure_admin/`** — Flutter Web Admin Dashboard for **Administrators** (Responsive SaaS layout, `NavigationRail`, `fl_chart`, `PaginatedDataTable`, dark mode, real-time Firestore streams, Vercel-ready).
- **`shared/`** (`aquapure_shared`) — Pure-Dart shared models, constants, and validators used across `aquapure_app`, `aquapure_admin`, `scripts`, and `backend`.
- **`backend/`** (`aquapure_backend`) — Pure-Dart HTTP server (`dart:io`) for operations requiring private credentials: Razorpay order creation, HMAC-SHA256 signature verification, and FCM HTTP v1 push notifications.
- **`firebase/`** — `firestore.rules`, `firestore.indexes.json`, and `firebase.json`.
- **`scripts/`** — Dart database seeding script (`seed_products.dart`) generating **8 categories and 64 realistic products**.

## Real-Time Firebase Synchronization

Both `aquapure_app` and `aquapure_admin` connect to the same Firebase project (`aquapure-ecommerce-san26`) and Cloud Firestore database:

1. **Orders**: Placing an order in `aquapure_app` atomically decrements product stock, writes the order & payment documents, and creates a confirmation notification. `aquapure_admin` displays the new order immediately via Firestore snapshots with the exact same Firestore Order ID. Updating status in `aquapure_admin` immediately updates `aquapure_app` and sends a customer notification.
2. **Dealer Approval**: Dealers register with Business Name & GSTIN (`approvalStatus: pending`). When Admin approves/rejects in `aquapure_admin`, the dealer's Android app unlocks wholesale pricing in real time.
3. **Service Requests**: Installation, AMC, filter replacement, and TDS check tickets sync in real time with technician assignment.
4. **Products & Inventory**: Admin edits and stock adjustments reflect immediately in the Android catalog.

## Getting Started

### 1. Firebase Console Setup (One-Time)
1. Open [Firebase Console](https://console.firebase.google.com/project/aquapure-ecommerce-san26/overview).
2. Enable **Authentication** -> **Email/Password**.
3. Enable **Cloud Firestore** (create `(default)` database, e.g. `asia-south1`).
4. Deploy rules & indexes:
   ```bash
   cd firebase
   firebase deploy --only firestore:rules,firestore:indexes --project aquapure-ecommerce-san26
   ```
5. Create an Admin user in Firebase Auth, then add a document in Firestore `users/{uid}` with `"role": "admin"` and `"isActive": true`.
6. Add your Vercel domain (e.g. `*.vercel.app`) to **Firebase Authentication -> Settings -> Authorized domains**.

### 2. Seed 64 Products (Dart)
```bash
cd scripts
dart pub get
# Dry-run JSON export:
dart run seed_products.dart --dry-run
# Direct Firestore seeding (with OAuth2 token):
export FIRESTORE_ACCESS_TOKEN="<your-oauth-token>"
dart run seed_products.dart
```

### 3. Run Android App (`aquapure_app`)
```bash
cd aquapure_app
flutter pub get
flutter run --dart-define=RAZORPAY_KEY_ID=rzp_test_xxx --dart-define=BACKEND_BASE_URL=https://your-dart-backend
```
Build APK:
```bash
flutter build apk --release
```

### 4. Build & Deploy Flutter Web Admin (`aquapure_admin`)
```bash
cd aquapure_admin
flutter pub get
flutter build web --release
```
`vercel.json` is configured with `outputDirectory: "build/web"` and SPA rewrites so browser refresh works on internal routes (`/orders`, `/dealers`, `/products`, etc.).

### 5. Run Secure Dart Backend (`backend/`)
```bash
cd backend
dart pub get
export RAZORPAY_KEY_ID="rzp_test_xxx"
export RAZORPAY_KEY_SECRET="your_secret"
export FIREBASE_PROJECT_ID="aquapure-ecommerce-san26"
dart run bin/server.dart
```

## External Hosting & Zero-Cost Limitations

- **Firebase Spark (Free) Plan**: Includes Firestore (50K reads / 20K writes / day), Firebase Auth, and FCM. Cloud Functions for Firebase require upgrading to the Blaze (pay-as-you-go) plan, which is why private server-side operations (Razorpay signature verification & FCM v1 sending) are placed in the standalone `backend/` Dart server.
- **Vercel Free (Hobby) Tier**: Hosts `aquapure_admin/build/web` static bundle at zero cost with global CDN and SPA routing via `vercel.json`.
- **Dart Backend Hosting**: `backend/bin/server.dart` can be deployed to any free-tier container host (Render, Fly.io, or Railway) without exposing private keys in Flutter client builds. Free-tier instances may sleep after inactivity (cold-start latency ~15–30s).
- **Razorpay**: Test mode (`rzp_test_*`) works without KYC; live payments require business KYC verification.
