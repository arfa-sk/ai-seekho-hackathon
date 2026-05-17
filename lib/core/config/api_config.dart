import 'package:flutter/foundation.dart' show kIsWeb;

class ApiConfig {
  // MASTER IP ADDRESS: Change this once, and the whole app updates!
  static const String _serverIp = '10.187.46.226';
  static const String _port = '8000';

  // Google Web Client ID for Authentication
  static const String webClientId =
      '169165339541-i3djkqlirlbnn9cv5lu3i8efg9bcm40s.apps.googleusercontent.com';

  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:$_port';
    // For physical Android devices on the same WiFi
    return 'http://$_serverIp:$_port';
  }
}
