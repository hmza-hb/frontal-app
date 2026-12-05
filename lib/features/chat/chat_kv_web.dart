import 'package:web/web.dart';

class ChatKv {
  static String? read(String key) {
    try {
      return window.localStorage.getItem(key);
    } catch (_) {
      return null;
    }
  }

  static void write(String key, String value) {
    try {
      window.localStorage.setItem(key, value);
    } catch (_) {}
  }

  static void remove(String key) {
    try {
      window.localStorage.removeItem(key);
    } catch (_) {}
  }
}
