import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'core/database/isar_db.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await IsarDb.init();

  runApp(const ProviderScope(child: BeosztasApp()));
}
