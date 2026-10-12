import 'package:flutter/material.dart';
import 'package:hive_flutter/adapters.dart';
import 'app/app.dart';
import 'app/di.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await initAppModule();
  runApp(const MyApp());
}