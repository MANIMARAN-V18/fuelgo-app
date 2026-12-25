import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class OsmServiceException implements Exception {
  final String message;
  final int? statusCode;
  OsmServiceException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class _CacheEntry {
  final dynamic data;
  final DateTime timestamp;
  _CacheEntry(this.data, this.timestamp);

  bool get isExpired =>
      DateTime.now().difference(timestamp) > const Duration(minutes: 10);
}

class OsmService {
  // ✉️ EDITABLE USER-AGENT FOR OSM / NOMINATIM / OVERPASS USAGE POLICY
  static const String kOsmUserAgent =
      "FuelGoStudentProject/1.0 (https://github.com/MANIMARAN-V18/fuelgo-app)";

  static const Map<String, String> _osmHeaders = {
    "User-Agent": kOsmUserAgent,
    "Accept": "application/json",
  };

  // In-memory cache for fast lookup
  static final Map<String, _CacheEntry> _memoryCache = {};

  // Throttle timer for Nominatim (max 1 request per second)
  static DateTime? _lastNominatimCall;

  // Debounce helper
  static Timer? _debounceTimer;

  static void debounce(VoidCallback action,
      {Duration duration = const Duration(milliseconds: 500)}) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(duration, action);
  }

  static String _roundCoord(double val) => (val * 100).round().toString();

  static String _buildKey(String prefix, double lat, double lon, [String extra = '']) {
    return "osm_${prefix}_${_roundCoord(lat)}_${_roundCoord(lon)}_$extra";
  }

  // Retrieve cached data from memory or shared_preferences
  static Future<dynamic> _getCached(String key) async {
    // 1. Check memory cache
    if (_memoryCache.containsKey(key)) {
      final entry = _memoryCache[key]!;
      if (!entry.isExpired) {
        return entry.data;
      } else {
        _memoryCache.remove(key);
      }
    }

    // 2. Check SharedPreferences
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(key);
      if (raw != null) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        final ts = DateTime.fromMillisecondsSinceEpoch(decoded['timestamp'] as int);
        if (DateTime.now().difference(ts) <= const Duration(minutes: 10)) {
          final data = decoded['data'];
          _memoryCache[key] = _CacheEntry(data, ts);
          return data;
        } else {
          await prefs.remove(key);
        }
      }
    } catch (_) {}

    return null;
  }

  // Store data in memory and shared_preferences
  static Future<void> _setCached(String key, dynamic data) async {
    final now = DateTime.now();
    _memoryCache[key] = _CacheEntry(data, now);

    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode({
        'timestamp': now.millisecondsSinceEpoch,
        'data': data,
      });
      await prefs.setString(key, encoded);
    } catch (_) {}
  }

  // Throttle helper: ensures at least 1000ms between calls
  static Future<void> _throttleNominatim() async {
    if (_lastNominatimCall != null) {
      final elapsed = DateTime.now().difference(_lastNominatimCall!);
      if (elapsed < const Duration(milliseconds: 1050)) {
        final waitMs = 1050 - elapsed.inMilliseconds;
        await Future.delayed(Duration(milliseconds: waitMs));
      }
    }
    _lastNominatimCall = DateTime.now();
  }

  // Fetch Petrol Bunks via Overpass API with caching and error handling
  static Future<List<Map<String, dynamic>>> fetchOverpassPetrolBunks({
    required double lat,
    required double lon,
    required double radiusKm,
  }) async {
    final cacheKey = _buildKey("overpass", lat, lon, radiusKm.toInt().toString());
    final cached = await _getCached(cacheKey);
    if (cached != null && cached is List) {
      return List<Map<String, dynamic>>.from(
        cached.map((e) => Map<String, dynamic>.from(e as Map)),
      );
    }

    final radiusMeters = (radiusKm * 1000).toInt();
    final query = """
[out:json][timeout:15];
(
  node["amenity"="fuel"](around:$radiusMeters,$lat,$lon);
  way["amenity"="fuel"](around:$radiusMeters,$lat,$lon);
);
out center body 50;
""";

    final overpassUrl = Uri.parse(
      "https://overpass-api.de/api/interpreter?data=${Uri.encodeComponent(query)}",
    );

    try {
      final response = await http
          .get(overpassUrl, headers: _osmHeaders)
          .timeout(const Duration(seconds: 14));

      debugPrint("Overpass API response status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List elements = data['elements'] ?? [];
        final List<Map<String, dynamic>> parsedBunks = [];

        for (var el in elements) {
          final bLat = (el['lat'] ?? el['center']?['lat']) as num?;
          final bLon = (el['lon'] ?? el['center']?['lon']) as num?;
          if (bLat == null || bLon == null) continue;

          final tags = (el['tags'] as Map<String, dynamic>?) ?? {};
          final rawName = tags['name'] ?? tags['brand'] ?? tags['operator'] ?? "Fuel Station";
          final brand = tags['brand'] ?? tags['operator'] ?? "";

          parsedBunks.add({
            'name': rawName,
            'brand': brand,
            'lat': bLat.toDouble(),
            'lon': bLon.toDouble(),
            'street': tags['addr:street'] ?? tags['addr:city'] ?? "Nearby partner (OSM)",
            'isOpen24': tags['opening_hours'] == '24/7',
          });
        }

        await _setCached(cacheKey, parsedBunks);
        return parsedBunks;
      } else if (response.statusCode == 429) {
        throw OsmServiceException("Map service is busy (Rate limited). Please try again later.", statusCode: 429);
      } else {
        throw OsmServiceException("Overpass API returned error status: ${response.statusCode}", statusCode: response.statusCode);
      }
    } on TimeoutException {
      throw OsmServiceException("Network timeout loading map stations. Please try again later.");
    } catch (e) {
      if (e is OsmServiceException) rethrow;
      throw OsmServiceException("Unable to load stations. Please check connection and try again later.");
    }
  }

  // Fetch Nominatim Fallback with 1-req/sec throttle and caching
  static Future<List<Map<String, dynamic>>> fetchNominatimFuelFallback({
    required double lat,
    required double lon,
    required double radiusKm,
  }) async {
    final cacheKey = _buildKey("nominatim", lat, lon, radiusKm.toInt().toString());
    final cached = await _getCached(cacheKey);
    if (cached != null && cached is List) {
      return List<Map<String, dynamic>>.from(
        cached.map((e) => Map<String, dynamic>.from(e as Map)),
      );
    }

    await _throttleNominatim();

    final delta = (radiusKm / 111.0);
    final nominatimUrl = Uri.parse(
      "https://nominatim.openstreetmap.org/search"
      "?amenity=fuel"
      "&format=json"
      "&limit=40"
      "&addressdetails=1"
      "&bounded=1"
      "&viewbox="
      "${lon - delta},"
      "${lat + delta},"
      "${lon + delta},"
      "${lat - delta}",
    );

    try {
      final response = await http
          .get(nominatimUrl, headers: _osmHeaders)
          .timeout(const Duration(seconds: 12));

      debugPrint("Nominatim API response status: ${response.statusCode}");

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        final List<Map<String, dynamic>> results = [];

        for (var e in data) {
          final bLat = double.tryParse(e["lat"]?.toString() ?? "");
          final bLon = double.tryParse(e["lon"]?.toString() ?? "");
          if (bLat == null || bLon == null) continue;

          final rawName = e["name"] ?? e["display_name"]?.split(",").first ?? "Petrol Pump";

          results.add({
            "name": rawName,
            "brand": "",
            "lat": bLat,
            "lon": bLon,
            "street": e["address"]?["road"] ?? e["address"]?["suburb"] ?? "Nearby station (OSM)",
            "isOpen24": true,
          });
        }

        await _setCached(cacheKey, results);
        return results;
      } else if (response.statusCode == 429) {
        throw OsmServiceException("Address search is busy (Rate limited). Please try again later.", statusCode: 429);
      } else {
        return [];
      }
    } catch (e) {
      if (e is OsmServiceException) rethrow;
      return [];
    }
  }
}

