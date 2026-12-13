import 'package:flutter/material.dart';
import 'package:stop_doom_scrolling/core/widgets/bloom_card.dart';
import 'package:stop_doom_scrolling/features/wellbeing/presentation/wellbeing_controller.dart';

class PermissionsCard extends StatelessWidget {
  const PermissionsCard({super.key, required this.controller});
  final WellbeingController controller;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => BloomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.shield_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Private by design',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            controller.access.platform == 'android'
                ? 'Usage access powers your insights. Accessibility shows a pause when a chosen app opens. We never read screen text, messages or passwords. Nothing leaves your phone.'
                : controller.access.platform == 'ios'
                ? 'Apple Screen Time authorization is required to shield your chosen apps. App identities stay private.'
                : 'Focus and schedules work here. Device app blocking is available on supported mobile builds.',
          ),
          const SizedBox(height: 16),
          if (controller.access.platform == 'android') ...[
            _row(context, 'Usage insights', controller.access.usage, 'usage'),
            const SizedBox(height: 8),
            _row(
              context,
              'Mindful app blocking',
              controller.access.blocking,
              'blocking',
            ),
          ],
          if (controller.access.platform == 'ios')
            _row(
              context,
              'Screen Time',
              controller.access.blocking,
              'blocking',
            ),
          const SizedBox(height: 8),
          const Text(
            'Optional. You can revoke access in system settings at any time.',
          ),
        ],
      ),
    ),
  );
  Widget _row(
    BuildContext context,
    String label,
    bool granted,
    String permission,
  ) => Row(
    children: [
      Icon(
        granted ? Icons.check_circle_outline : Icons.radio_button_unchecked,
        semanticLabel: granted ? 'Enabled' : 'Not enabled',
        color: granted
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      const SizedBox(width: 12),
      Expanded(child: Text(label)),
      TextButton(
        onPressed: () async {
          if (permission == 'blocking' && !granted) {
            final consent = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Enable mindful blocking?'),
                content: const SingleChildScrollView(
                  child: Text(
                    'Unscroll uses an accessibility service to detect the package name of the app you open and display a mindful pause over apps you select.\n\nIt does not read screen contents, passwords, messages, gestures or keystrokes. This information is processed only on your device.\n\nYou can disable the service in Accessibility settings whenever you want. Phone, launcher and system settings are excluded.',
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Not now'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Agree & open settings'),
                  ),
                ],
              ),
            );
            if (consent != true || !context.mounted) return;
          }
          await runAction(
            context,
            () => controller.platform.openPermission(permission),
          );
        },
        child: Text(granted ? 'Manage' : 'Enable'),
      ),
    ],
  );
}
