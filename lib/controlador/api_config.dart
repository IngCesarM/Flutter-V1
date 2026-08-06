import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;

String get apiUrl {
  if (kIsWeb) {
    return 'http://localhost:3000/api';
  } else if (Platform.isAndroid || Platform.isIOS) {
    return 'https://earthly-wish-precise.ngrok-free.dev/api';
  } else {
    return 'http://localhost:3000/api'; // Para Windows Desktop, etc.
  }
}
