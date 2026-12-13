import 'package:flutter/foundation.dart';
import 'package:stop_doom_scrolling/app/bootstrap.dart';

Future<void> main() =>
    bootstrap(flavor: kReleaseMode ? AppFlavor.prod : AppFlavor.dev);
