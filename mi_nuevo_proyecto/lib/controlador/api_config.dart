import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;

String get apiUrl {
  if (kIsWeb) {
    return 'http://localhost:3000/api';
  } else if (Platform.isAndroid) {
    return 'http://10.10.22.171:3000/api';
  } else {
    return 'http://localhost:3000/api'; // Para Windows Desktop, etc.
  }
}
