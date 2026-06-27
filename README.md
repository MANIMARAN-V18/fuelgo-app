# FuelGo – On-Demand Fuel Delivery App

> "Fuel Delivered Anytime, Anywhere."

## About the Project

FuelGo is a cross-platform emergency fuel delivery mobile application 
built with Flutter and Firebase. When a vehicle runs out of fuel, 
users can open the app, find nearby petrol stations using OpenStreetMap, 
and place a real-time delivery order directly to their location.

## Problem It Solves

Most navigation apps like Google Maps only show petrol stations 
but do not offer fuel delivery. FuelGo fills this gap by providing 
a complete on-demand emergency fuel delivery platform.

## App Screenshots

(Add your screenshots here)

## Key Features

### User Side
- Auto GPS location detection
- Nearby petrol station search using OpenStreetMap
- Real-time fuel order placement
- Live order tracking
- Order history
- Google Sign-In authentication

### Admin Side
- Secure admin login
- Accept or reject orders
- Assign delivery partners
- Analytics dashboard
- Live Firestore database monitoring

## Tech Stack

| Category         | Technology                          |
|-----------------|-------------------------------------|
| Frontend         | Flutter, Dart                       |
| Backend          | Firebase Authentication, Firestore  |
| Maps             | OpenStreetMap, Overpass API         |
| Location         | Geolocator Package                  |
| State Management | GetX                                |
| UI               | Material Design, Google Fonts       |

## App Workflow

1. User logs in with email or Google account
2. GPS detects current location automatically
3. Nearby petrol bunks shown on map
4. User selects petrol bunk and places order
5. Admin receives and accepts the order
6. Delivery partner is assigned
7. Fuel is delivered to user location
8. Order marked as completed

## How to Run This Project

1. Clone this repository
