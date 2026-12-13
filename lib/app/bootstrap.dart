import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:stop_doom_scrolling/app/app.dart';
import 'package:stop_doom_scrolling/core/ads/ads.dart';
import 'package:stop_doom_scrolling/features/wellbeing/data/wellbeing_repository.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';
import 'package:stop_doom_scrolling/platform/screen_time_platform.dart';

enum AppFlavor { dev, prod }

Future<void> bootstrap({AppFlavor flavor = AppFlavor.dev}) async {
  WidgetsFlutterBinding.ensureInitialized();

  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack),
      );
    }
    return true;
  };

  await Hive.initFlutter();
  Box<dynamic> box;
  try {
    box = await Hive.openBox<dynamic>('brainbloom_v1');
  } catch (_) {
    // Recover from a corrupted local box instead of crashing on launch.
    await Hive.deleteBoxFromDisk('brainbloom_v1');
    box = await Hive.openBox<dynamic>('brainbloom_v1');
  }

  final controller = WellbeingController(
    WellbeingRepository(box),
    ScreenTimePlatform(),
  );

  final light = controller.profile.lightTheme;
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: light ? Brightness.dark : Brightness.light,
      statusBarBrightness: light ? Brightness.light : Brightness.dark,
    ),
  );

  runApp(BrainBloomApp(controller: controller));
  unawaited(Ads.init(allowTestAds: flavor == AppFlavor.dev));
  await controller.refresh();
}
