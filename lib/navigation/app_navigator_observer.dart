import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Mencatat perpindahan halaman ke konsol (hanya tampil saat debug).
/// Berguna untuk menelusuri alur navigasi selama pengembangan dan demonstrasi.
class AppNavigatorObserver extends NavigatorObserver {
  String _label(Route<dynamic>? route) =>
      route?.settings.name ?? route?.runtimeType.toString() ?? '-';

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    debugPrint('[Navigasi] push ${_label(route)} (dari ${_label(previousRoute)})');
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    debugPrint('[Navigasi] pop ${_label(route)} (kembali ke ${_label(previousRoute)})');
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    debugPrint('[Navigasi] remove ${_label(route)}');
  }
}
