import 'package:flutter/material.dart';

import 'screens/shell.dart';
import 'state/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = await AppController.load();
  runApp(LustreApp(controller: controller));
}
