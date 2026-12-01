import 'package:flutter/services.dart';

import '../../domain/entities/evidence_models.dart';

/// Captures optional device-reported GPS coordinates (`FR-EVD-02`, `M2-05`, `SEC-18`).
abstract interface class LocationCaptureService {
  Future<GpsReading?> captureCurrentLocation();
}

/// Platform channel location service; gracefully returns null when permission
/// is denied or location hardware is unavailable (app works without GPS).
class PlatformLocationCaptureService implements LocationCaptureService {
  PlatformLocationCaptureService({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('id.avenor/location');

  final MethodChannel _channel;

  @override
  Future<GpsReading?> captureCurrentLocation() async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'getCurrentPosition',
      );
      if (raw == null) return null;
      final lat = (raw['lat'] as num?)?.toDouble();
      final lng = (raw['lng'] as num?)?.toDouble();
      if (lat == null || lng == null) return null;
      return GpsReading(
        lat: lat,
        lng: lng,
        accuracyMeters: (raw['accuracy_meters'] as num?)?.toDouble(),
      );
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
