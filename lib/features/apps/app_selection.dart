import 'package:flutter/material.dart';
import 'package:stop_doom_scrolling/core/widgets/bloom_card.dart';
import 'package:stop_doom_scrolling/features/apps/apps_page.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';

Future<void> chooseApps(
  BuildContext context,
  WellbeingController controller,
) async {
  if (controller.access.platform == 'ios') {
    await runAction(context, () async {
      await controller.platform.openPermission('selection');
      await controller.refresh();
    });
  } else if (controller.access.platform == 'android') {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => AppsPage(controller: controller)),
    );
    await controller.refresh();
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'App selection is available on Android and configured iOS builds.',
        ),
      ),
    );
  }
}
