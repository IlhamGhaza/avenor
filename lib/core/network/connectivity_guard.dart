import 'package:connectivity_plus/connectivity_plus.dart';

/// Online-only guard for handover approvals and signature capture (`A-09`, `BR-HND-04`).
class OnlineStatusChecker {
  OnlineStatusChecker({this.overrideCheck});

  final Future<bool> Function()? overrideCheck;

  Future<bool> isOnline() async {
    final override = overrideCheck;
    if (override != null) return override();
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      // Fallback to true on unsupported desktop/test channels; server still enforces.
      return true;
    }
  }
}
