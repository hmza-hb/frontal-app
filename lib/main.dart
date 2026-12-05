import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:frontal/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const FrontalApp());
}
