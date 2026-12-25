# FuelGo Customer App (Academic Prototype)

> **ACADEMIC DISCLAIMER**: This application is strictly an **academic prototype / student project**. No real fuel is delivered, and no real monetary transactions or payments are conducted. It is not affiliated with, endorsed by, or connected to any petroleum corporation (e.g., IndianOil, Bharat Petroleum, HPCL, Shell), petrol station, or government authority. Do not rely on this application for roadside assistance or emergency fuel replenishment. In a real emergency, call official emergency services (112 in India) or verified roadside assistance.

---

## 1. Project Purpose
The **FuelGo Customer App** is designed as an architectural case study modeling on-demand hyper-local dispatch systems (similar to Swiggy, Zomato, or Zepto) applied to simulated fuel delivery. The application demonstrates:
- Location-based discovery of nearby petrol stations using open geospatial datasets.
- End-to-end simulated ordering workflow with live state synchronization in Cloud Firestore.
- Real-time order tracking, distance estimation, and OTP delivery verification.
- User authentication, privacy policies, and terms compliance flows.

---

## 2. Key Features
- **OpenStreetMap Discovery:** Queries nearby petrol stations via Overpass API with local caching and request throttling.
- **Simulated Ordering:** Select fuel type (Petrol, Diesel, CNG), fuel quantity in litres, and view estimated bill calculations.
- **Simulated Payment:** Payment selection (UPI, Card, Cash-on-Delivery) clearly tagged as demo simulations—no actual money is charged.
- **Security & OTP Verification:** Generates a 4-digit verification OTP shown to the customer, required by the delivery pilot upon handover.
- **Live Order Tracking:** Monitors Firestore status updates (`pending` -> `station_accepted` -> `driver_accepted` -> `out_for_delivery` -> `delivered` / `cancelled`).
- **Demo Controls & Disclaimer:** Built-in persistent demo banner (`kDemoMode`), first-run disclaimer gate, pre-permission location dialogues, and account deletion functionality.

---

## 3. Tech Stack
- **Framework:** Flutter (Dart 3.x)
- **State Management & Routing:** GetX & Flutter Material Navigation
- **Backend / Cloud Services:** Firebase Authentication, Cloud Firestore
- **Mapping & Geolocation:** `flutter_map` (Leaflet wrapper for Flutter), `latlong2`, `geolocator`
- **Geocoding & POI Data:** OpenStreetMap (Nominatim for reverse geocoding, Overpass API for petrol station nodes)
- **Local Storage:** `shared_preferences`

---

## 4. How to Run

### Prerequisites
1. [Flutter SDK](https://flutter.dev/docs/get-started/install) (version 3.19.0 or higher recommended).
2. Android Studio / VS Code with Flutter and Dart extensions.
3. An Android device or Android Emulator / iOS Simulator.
4. Firebase project setup (for custom setups, see Firebase Configuration below).

### Setup Instructions
1. Navigate to the project directory:
   ```bash
   cd d:\flutter1\next\fuel
   ```
2. Install Dart and Flutter dependencies:
   ```bash
   flutter pub get
   ```
3. Set up Firebase configuration:
   - Provide your own `android/app/google-services.json` and initialize Firebase CLI using `flutterfire configure`.
   - Ensure Cloud Firestore and Firebase Email/Password Auth are enabled.
4. Launch the application on your target device or emulator:
   ```bash
   flutter run
   ```

---

## 5. Data Sources & Attribution
- **Map Tiles:** © [OpenStreetMap](https://www.openstreetmap.org/copyright) contributors, rendered via OSM Tile Server / CartoDB.
- **Petrol Station POI Data:** Retrieved dynamically from the OpenStreetMap dataset using the [Overpass API](https://overpass-api.de/).
- **Reverse Geocoding:** Powered by [Nominatim](https://nominatim.openstreetmap.org/).
- Station names, brands, and coordinates are derived solely from OpenStreetMap community contributions and are shown only to describe physical landmarks found on OSM.

---

## 6. Limitations & Future Work
This prototype is an educational demonstration and cannot be deployed commercially as-is. Commercial deployment in India would require:
1. **Regulatory & Safety Approvals:** Formal certification and licenses from the **PESO (Petroleum and Explosives Safety Organization)**, Ministry of Petroleum and Natural Gas, and local municipal fire safety authorities for mobile dispenser vehicles.
2. **Oil Marketing Company (OMC) Partnerships:** Legal agreements and authorized procurement channels with petroleum companies (IOCL, BPCL, HPCL, etc.).
3. **Payment Gateway Integration:** Integration with production PCI-DSS compliant payment aggregators (e.g., Razorpay, Cashfree, Stripe) and GST-compliant invoicing.
4. **Driver Fleet & Specialized Equipment:** PESO-approved bowsers/jerrycans, ATEX-certified safety gear, spill kits, and trained hazardous material handlers.
5. **Comprehensive Privacy & Security Audit:** End-to-end data protection impact assessment (DPIA) under the Digital Personal Data Protection (DPDP) Act.
