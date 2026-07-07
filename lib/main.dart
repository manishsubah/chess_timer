import 'package:flutter/material.dart';

import 'package:chess_timer/app/app.dart';
import 'package:chess_timer/app/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const ChessTimerApp());
}
