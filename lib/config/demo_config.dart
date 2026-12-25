import 'package:flutter/foundation.dart';

// Global Demo Configuration for Academic Prototype
const bool _demoModeEnabled = true;
const bool kDemoMode = !kReleaseMode && _demoModeEnabled;
const String kDemoBannerText = "DEMO / ACADEMIC PROJECT - NO REAL FUEL OR PAYMENTS";

// Local Firebase Emulator Toggle (set to false to connect to live Firebase Cloud)
const bool _useEmulatorEnabled = true;
const bool kUseEmulator = !kReleaseMode && _useEmulatorEnabled;

/// Host configuration for Firebase Emulator:
/// - Android Emulator : '10.0.2.2'
/// - Real Physical Phone (Wi-Fi): Use your laptop's local LAN IP (e.g., '192.168.1.5')
/// - Chrome / Web / Windows Desktop: '127.0.0.1' or 'localhost'
const String kEmulatorHost = '10.0.2.2';
