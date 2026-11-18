import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:stop_doom_scrolling/app/app.dart';
import 'package:stop_doom_scrolling/core/ads/ads.dart';
import 'package:stop_doom_scrolling/features/wellbeing/data/wellbeing_repository.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';
import 'package:stop_doom_scrolling/platform/screen_time_platform.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final box = await Hive.openBox<dynamic>('brainbloom_v1');
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  final controller = WellbeingController(
    WellbeingRepository(box),
    ScreenTimePlatform(),
  );
  runApp(BrainBloomApp(controller: controller));
  unawaited(Ads.init());
  await controller.refresh();
}
