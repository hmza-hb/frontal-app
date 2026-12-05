class ChatKv {
  static final Map<String, String> _data = <String, String>{};

  static String? read(String key) => _data[key];

  static void write(String key, String value) {
    _data[key] = value;
  }

  static void remove(String key) {
    _data.remove(key);
  }
}
