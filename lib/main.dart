import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'package:chess_timer/app/app.dart';
import 'package:chess_timer/app/di/injection.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();
  await configureDependencies();
  runApp(const ChessTimerApp());
}
