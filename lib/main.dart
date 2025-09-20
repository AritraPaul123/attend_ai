import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'app.dart';
import 'core/di.dart';
import 'demo/seed.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Initialize dependency injection
  await setupDI();

  // Initialize seed data on first launch
  await SeedData.initialize();

  runApp(const ProviderScope(child: AttendAIApp()));
}
