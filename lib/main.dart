import 'package:flutter/material.dart';
import 'package:snabit_task/app.dart';
import 'package:snabit_task/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const SnabitApp());
}
